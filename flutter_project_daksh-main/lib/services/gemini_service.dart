import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  // Read backend URL from environment variables
  static String get baseUrl =>
      dotenv.env['BACKEND_BASE_URL'] ??
      'https://flutter-project-daksh-backend-z98j.onrender.com';

  /// Calculates BMI from weight (kg) and height (cm)
  String _calculateBMI(String weight, String height) {
    try {
      final weightKg = double.parse(weight);
      final heightCm = double.parse(height);
      final heightM = heightCm / 100;
      final bmi = weightKg / (heightM * heightM);
      return bmi.toStringAsFixed(1);
    } catch (e) {
      return 'N/A';
    }
  }

  /// Gets health data for the current user
  Future<Map<String, dynamic>?> _getHealthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('saved_email');

      if (email == null) return null;

      final age = prefs.getString('health_age_$email');
      final gender = prefs.getString('health_gender_$email');
      final weight = prefs.getString('health_weight_$email');
      final height = prefs.getString('health_height_$email');

      if (age == null || gender == null || weight == null || height == null) {
        return null;
      }

      // Load additional health info
      final smoking = prefs.getBool('health_smoking_$email') ?? false;
      final drinking = prefs.getBool('health_drinking_$email') ?? false;
      final allergiesStr = prefs.getString('health_allergies_$email') ?? '';
      final diseasesStr = prefs.getString('health_diseases_$email') ?? '';

      return {
        'age': age,
        'gender': gender,
        'weight': weight,
        'height': height,
        'smoking': smoking,
        'drinking': drinking,
        'allergies': allergiesStr,
        'diseases': diseasesStr,
      };
    } catch (e) {
      return null;
    }
  }

  /// Sends a prompt to the Gemini AI backend and returns the response
  /// Automatically includes health data if available
  Future<GeminiResponse> sendPrompt({
    required String prompt,
    int maxTokens = 512,
    bool includeHealthData = true,
  }) async {
    try {
      // Build the final prompt with health data if available
      String finalPrompt = prompt;

      if (includeHealthData) {
        final healthData = await _getHealthData();
        if (healthData != null) {
          // Build bad habits section
          final badHabits = <String>[];
          if (healthData['smoking'] == true) badHabits.add('Smoking');
          if (healthData['drinking'] == true) {
            badHabits.add('Alcohol consumption');
          }
          final badHabitsStr = badHabits.isEmpty
              ? 'None reported'
              : badHabits.join(', ');

          // Get allergies and diseases
          final allergies = healthData['allergies'] as String;
          final allergiesStr = allergies.isEmpty ? 'None reported' : allergies;

          final diseases = healthData['diseases'] as String;
          final diseasesStr = diseases.isEmpty ? 'None reported' : diseases;

          // Prepend health context to the user's prompt
          final healthContext =
              '''[Patient Health Profile]
Age: ${healthData['age']} years
Gender: ${healthData['gender']}
Weight: ${healthData['weight']} kg
Height: ${healthData['height']} cm
BMI: ${_calculateBMI(healthData['weight']!, healthData['height']!)}

Bad Habits: $badHabitsStr
Allergies: $allergiesStr
Chronic Diseases: $diseasesStr

Please consider this comprehensive health information when providing your response.

''';
          finalPrompt = healthContext + prompt;
        }
      }

      final response = await http.post(
        Uri.parse('$baseUrl/api/v1/ai/reply'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'prompt': finalPrompt, 'max_tokens': maxTokens}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return GeminiResponse.fromJson(data);
      } else {
        // Try to parse error details
        String errorMessage;
        try {
          final errorData = jsonDecode(response.body);
          errorMessage = errorData['detail'] ?? 'Unknown error occurred';
        } catch (e) {
          errorMessage = 'HTTP ${response.statusCode}: ${response.body}';
        }

        throw GeminiException(
          message: errorMessage,
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      if (e is GeminiException) rethrow;
      throw GeminiException(
        message: 'Failed to connect to backend: $e',
        statusCode: 0,
      );
    }
  }

  /// Check backend health
  Future<Map<String, dynamic>> checkHealth() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/health'));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      throw Exception('Health check failed');
    } catch (e) {
      throw Exception('Backend not reachable: $e');
    }
  }
}

class GeminiResponse {
  final String id;
  final String reply;
  final String model;
  final UsageInfo? usage;

  GeminiResponse({
    required this.id,
    required this.reply,
    required this.model,
    this.usage,
  });

  factory GeminiResponse.fromJson(Map<String, dynamic> json) {
    return GeminiResponse(
      id: json['id'] as String,
      reply: json['reply'] as String,
      model: json['model'] as String,
      usage: json['usage'] != null ? UsageInfo.fromJson(json['usage']) : null,
    );
  }
}

class UsageInfo {
  final int? promptTokens;
  final int? completionTokens;

  UsageInfo({this.promptTokens, this.completionTokens});

  factory UsageInfo.fromJson(Map<String, dynamic> json) {
    return UsageInfo(
      promptTokens: json['prompt_tokens'] as int?,
      completionTokens: json['completion_tokens'] as int?,
    );
  }
}

class GeminiException implements Exception {
  final String message;
  final int statusCode;

  GeminiException({required this.message, required this.statusCode});

  @override
  String toString() => message;
}
