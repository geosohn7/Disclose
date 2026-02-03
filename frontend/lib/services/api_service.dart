import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl =
      'http://127.0.0.1:8000'; // Android emulator needs 10.0.2.2, for web/windows localhost is fine.

  Future<Map<String, dynamic>> fetchEpisode(String episodeId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/game/episode/$episodeId'),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load episode');
    }
  }

  Future<Map<String, dynamic>> checkCorrection(
    String episodeId,
    String pageId,
    String selectedText,
    String correctionText,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/game/check_correction'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'episode_id': episodeId,
        'page_id': pageId,
        'selected_text': selectedText,
        'correction_text': correctionText,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to check correction');
    }
  }
}
