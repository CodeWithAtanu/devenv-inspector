import 'dart:convert';
import 'package:http/http.dart' as http;

class AIService {
  final String _apiKey = "AIzaSyBpava7aSwovz3AY0S667RGvZNzwVJvlig";

  Future<String> explainIssue(String tool, String issue) async {
    try {
      final url = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent?key=$_apiKey",
      );

      final response = await http
          .post(
        url,
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "contents": [
            {
              "parts": [
                {
                  "text": """
You are a senior Windows software engineer helping beginner developers.

Tool: $tool
Issue: $issue

IMPORTANT INSTRUCTIONS:
- DO NOT include images
- DO NOT include image links
- DO NOT reference screenshots
- DO NOT use Markdown image syntax
- Use plain text only
- Use numbered steps
- Use simple, beginner-friendly language

Explain:
1. Why this issue happens
2. How to check the problem
3. Step-by-step solution
4. Common mistakes to avoid
"""
                }
              ]
            }
          ]
        }),
      )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 429) {
        return """
AI rate limit reached.

Possible reasons:
• Too many AI requests in short time
• Free-tier quota exceeded

Suggested actions:
1. Wait for quota reset
2. Use a new API key
3. Upgrade API plan (if needed)

This is not a system error.
""";
      }

      if (response.statusCode != 200) {
        return "AI service error: ${response.statusCode}";
      }

      final decoded = jsonDecode(response.body);

      return decoded["candidates"][0]["content"]["parts"][0]["text"];
    } catch (e) {
      return "Failed to get AI response.\nReason: $e";
    }
  }
}