import 'dart:convert';
import 'package:http/http.dart' as http;

import 'news_data_source.dart';
import '../models/news_item.dart';

class GeminiNewsRemoteDataSource implements NewsDataSource {
  final http.Client client;

  GeminiNewsRemoteDataSource({http.Client? client}) : client = client ?? http.Client();

  static const _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';

  Uri get _endpoint {
    if (_apiKey.isEmpty) {
      throw StateError(
        'GEMINI_API_KEY is missing. Build the app with --dart-define=GEMINI_API_KEY=your_key',
      );
    }

    return Uri.parse(_baseUrl).replace(queryParameters: {'key': _apiKey});
  }

  @override
  Future<List<NewsItem>> fetchNews() async {
    final body = jsonEncode({
      "systemInstruction": {
        "parts": [
          {
            "text": "You are an expert news reporter who curates content and provides a brief to the point response in Pakistani Korangi slang Roman Urdu. You do not give long paragraphs but just some bullet points with the summary."
          }
        ]
      },
      "contents": [
        {
          "role": "user",
          "parts": [
            {
              "text": "Latest tech news summary in last 24 hours."
            }
          ]
        }
      ],
      "generationConfig": {
        "thinkingConfig": {
          "thinkingBudget": -1
        }
      },
      "tools": [
        {
          "googleSearch": {}
        }
      ]
    });

    final response = await client.post(
      _endpoint,
      headers: {'Content-Type': 'application/json'},
      body: body,
    );

    if (response.statusCode == 200) {
      final jsonResponse = jsonDecode(response.body);
      final text = jsonResponse['candidates'][0]['content']['parts'][0]['text'];
      return _parseNews(text);
    } else {
      throw Exception('Failed to load news (${response.statusCode})');
    }
  }

  List<NewsItem> _parseNews(String rawText) {
    final List<NewsItem> news = [];

    // Remove the introductory line
    final lines = rawText.split('\n').where((line) => line.trim().isNotEmpty).toList();
    if (lines.isNotEmpty && lines[0].startsWith('Yaar,')) {
      lines.removeAt(0);
    }

    for (final line in lines) {
      if (line.contains('**')) {
        final regex = RegExp(r'\*\*(.+?)\*\*');
        final match = regex.firstMatch(line);

        if (match != null) {
          final headline = match.group(1) ?? '';
          final body = line.replaceAll(regex, '').trim().replaceAll('*', '').trim();

          news.add(
            NewsItem(
              headline: headline,
              body: body.isEmpty ? 'Read more about this tech trend.' : body,
            ),
          );
        }
      }
    }

    return news;
  }
}