import 'package:google_generative_ai/google_generative_ai.dart';

final model = GenerativeModel(
  model: 'gemini-1.5-flash',
  apiKey: 'AIzaSyCUmRlwlfxSyFs2087YR_HNR0Uh38-c4WU', 
);

Future<Map<String, dynamic>> analyzeQuery(String query) async {
  final prompt = """
You are an AI search assistant for a grocery e-commerce app.
User query: "$query"

Extract:
1. category (one simple word)
2. keywords (array)

Return ONLY this JSON:
{
  "category": "",
  "keywords": []
}
""";

  try {
    final response = await model.generateContent([Content.text(prompt)]);
    final text = response.text ?? '';

    final category = RegExp(r'"category":\s*"([^"]*)"')
            .firstMatch(text)
            ?.group(1) ??
        "";

    final keywordString = RegExp(r'"keywords":\s*\[(.*?)\]')
            .firstMatch(text)
            ?.group(1) ??
        "";

    final keywords = keywordString
        .split(',')
        .map((e) => e.replaceAll('"', '').trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return {
      "category": category,
      "keywords": keywords,
    };
  } catch (e) {
    // Fallback: naive split if AI fails
    final fallbackKeywords = query
        .toLowerCase()
        .split(RegExp(r'[\s,]+'))
        .where((s) => s.length > 1)
        .toList();
    final fallbackCategory = fallbackKeywords.isNotEmpty ? fallbackKeywords.first : '';
    return {"category": fallbackCategory, "keywords": fallbackKeywords};
  }
}