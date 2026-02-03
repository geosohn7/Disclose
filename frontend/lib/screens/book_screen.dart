import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/report_page.dart';

class BookScreen extends StatefulWidget {
  const BookScreen({super.key});

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  final ApiService _apiService = ApiService();
  late Future<Map<String, dynamic>> _episodeData;
  final PageController _pageController = PageController();
  int _currentPage = 0;
  final Set<String> _clearedPages = {}; // Track solved pages

  @override
  void initState() {
    super.initState();
    _episodeData = _apiService.fetchEpisode('ep1');
  }

  void _handleCorrection(
    String pageId,
    String selected,
    String correction,
  ) async {
    try {
      final result = await _apiService.checkCorrection(
        'ep1',
        pageId,
        selected,
        correction,
      );

      if (!mounted) return;

      if (result['valid'] == true) {
        setState(() {
          _clearedPages.add(pageId);
        });
        _showResultDialog("Correct!", result['message'], true);
      } else {
        _showResultDialog("Incorrect", result['message'], false);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  void _showResultDialog(String title, String message, bool success) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          title,
          style: TextStyle(color: success ? Colors.green : Colors.red),
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _nextPage(List pages) {
    if (_currentPage < pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5DC),
      appBar: AppBar(
        title: const Text('The Disclose Reports'),
        backgroundColor: Colors.brown[800],
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _episodeData,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;
          final List pages = data['pages'] ?? [];

          if (pages.isEmpty) return const Center(child: Text("No pages."));

          final currentPageData = pages[_currentPage];
          final String pageId = currentPageData['page_id'];
          final List contradictions = currentPageData['contradictions'] ?? [];
          final bool isLocked =
              contradictions.isNotEmpty && !_clearedPages.contains(pageId);

          return Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  physics:
                      const NeverScrollableScrollPhysics(), // Disable Swipe
                  itemCount: pages.length,
                  onPageChanged: (idx) => setState(() => _currentPage = idx),
                  itemBuilder: (context, index) {
                    final page = pages[index];
                    return Container(
                      margin: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ReportPage(
                        pageData: page,
                        onCorrect: (selected, correction) => _handleCorrection(
                          page['page_id'],
                          selected,
                          correction,
                        ),
                      ),
                    );
                  },
                ),
              ),
              // Navigation Controls
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: _currentPage > 0 ? _prevPage : null,
                    ),
                    Text("Page ${_currentPage + 1} of ${pages.length}"),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_forward),
                          onPressed:
                              !isLocked && _currentPage < pages.length - 1
                              ? () => _nextPage(pages)
                              : null,
                        ),
                        if (isLocked)
                          const Positioned(
                            right: 8,
                            top: 8,
                            child: Icon(
                              Icons.lock,
                              size: 12,
                              color: Colors.red,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
