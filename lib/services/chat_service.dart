import 'package:google_generative_ai/google_generative_ai.dart';

class ChatService {
  static const String _apiKey = "AIzaSyDlsZyn9JaxiCts1kCw6cGJcFwJF1wNH7s";
  late final GenerativeModel _model;
  late final ChatSession _chat;

  ChatService() {
    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _apiKey,
      systemInstruction: Content.system(
        "You are MindCare AI. Support mental wellness. Be empathetic and concise.",
      ),
    );
    _chat = _model.startChat();
  }

  Future<String> sendMessage(String message) async {
    try {
      final response = await _chat.sendMessage(Content.text(message));
      return response.text ??
          "I couldn't generate a response. Please try again.";
    } on GenerativeAIException catch (e) {
      return "AI Error: ${e.message}";
    } catch (e) {
      return "Connection error. Please check your internet.";
    }
  }
}
