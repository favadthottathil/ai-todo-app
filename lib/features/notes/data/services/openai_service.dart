import 'package:firebase_ai/firebase_ai.dart';
import 'package:injectable/injectable.dart';

@singleton
class GeminiService {
  late final GenerativeModel _model;

  GeminiService() {
    // Initialize the Gemini Developer API backend service
    // Create a `GenerativeModel` instance with a model that supports your use case
    _model = FirebaseAI.googleAI().generativeModel(model: 'gemini-2.5-flash');
  }

  Future<String> generateSummary(String content) async {
    try {
      final prompt = 'Summarize this concisely: $content';
      final response = await _model.generateContent([Content.text(prompt)]);

      if (response.text != null) {
        return response.text!;
      }
      throw Exception('Failed to generate summary');
    } catch (e) {
      if (e.toString().contains('429')) {
        throw Exception('Rate limit exceeded. Please try again later.');
      }
      throw Exception('Error generating summary: ${e.toString()}');
    }
  }

  Future<String> generateTitle(String content) async {
    try {
      final prompt =
          'Generate a short, descriptive title (max 5 words) for this: $content';
      final response = await _model.generateContent([Content.text(prompt)]);

      if (response.text != null) {
        return response.text!;
      }
      throw Exception('Failed to generate title');
    } catch (e) {
      throw Exception('Error generating title: ${e.toString()}');
    }
  }

  Future<List<String>> suggestTags(String content) async {
    try {
      final prompt =
          'Suggest 3-5 relevant tags for this text. Return only the tags separated by commas: $content';
      final response = await _model.generateContent([Content.text(prompt)]);

      if (response.text != null) {
        final tagString = response.text!;
        return tagString
            .split(',')
            .map((tag) => tag.trim())
            .where((tag) => tag.isNotEmpty)
            .toList();
      }
      throw Exception('Failed to generate tags');
    } catch (e) {
      throw Exception('Error generating tags: ${e.toString()}');
    }
  }
}
