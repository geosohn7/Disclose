import 'package:flutter/material.dart';

class ReportPage extends StatelessWidget {
  final Map<String, dynamic> pageData;
  final Function(String, String) onCorrect;

  const ReportPage({
    super.key,
    required this.pageData,
    required this.onCorrect,
  });

  @override
  Widget build(BuildContext context) {
    final String content = pageData['content'] ?? '';

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: SelectableText(
        content,
        style: const TextStyle(
          fontSize: 18.0,
          fontFamily: 'Georgia', // Serif font for book feel
          height: 1.5,
        ),
        contextMenuBuilder: (context, editableTextState) {
          return AdaptiveTextSelectionToolbar(
            anchors: editableTextState.contextMenuAnchors,
            children: [
              TextSelectionToolbarTextButton(
                padding: const EdgeInsets.all(8.0),
                onPressed: () {
                  final selected = editableTextState
                      .currentTextEditingValue
                      .text
                      .substring(
                        editableTextState
                            .currentTextEditingValue
                            .selection
                            .start,
                        editableTextState.currentTextEditingValue.selection.end,
                      );
                  _showCorrectionDialog(context, selected);
                  editableTextState.hideToolbar();
                },
                child: const Text('Correct'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showCorrectionDialog(BuildContext context, String selectedText) {
    final TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Make a Correction'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Selected: "$selectedText"',
                style: const TextStyle(fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Truth',
                  hintText: 'What really happened?',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                onCorrect(selectedText, controller.text);
                Navigator.pop(context);
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
  }
}
