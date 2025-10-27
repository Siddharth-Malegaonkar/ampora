import 'package:google_generative_ai/google_generative_ai.dart';

class GeminiService {
  final String apiKey = 'REMOVED_GOOGLE_API_KEY';
  late final GenerativeModel _model;

  GeminiService() {
    _model = GenerativeModel(
      model: 'gemini-2.5-flash-lite',
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7, // balanced creativity
        topP: 0.9,
      ),
    );
  }

  Future<String> sendMessage(String userPrompt) async {
    try {
      // --- Ampora Context (system instruction) ---
      const amporaContext = '''
You are Ampora Assistant — the official chatbot inside the Ampora EV Charging App.
Your purpose is to help users:
- Find and book EV charging stations ⚡
- Understand booking status (pending / confirmed)
- Explain how to scan QR codes and confirm bookings
- Guide users through battery swap options 🔋
- Answer general EV-related queries in a helpful and friendly tone

Keep responses short, clear, and on-topic with Ampora.
Never talk about unrelated topics.
Use a friendly, modern tone that matches an EV tech app.
      ''';

      final content = [Content.text(amporaContext), Content.text(userPrompt)];

      final response = await _model.generateContent(content);
      return response.text ?? 'No response received.';
    } catch (e) {
      return "Error: $e";
    }
  }
}
