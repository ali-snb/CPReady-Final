import 'package:shared_preferences/shared_preferences.dart';

class VoicePreferences {
  static const _instructions = 'voice_instructions_enabled';
  static const _feedback = 'voice_feedback_enabled';

  static Future<bool> loadInstructions() async =>
      (await SharedPreferences.getInstance()).getBool(_instructions) ?? true;
  static Future<bool> loadFeedback() async =>
      (await SharedPreferences.getInstance()).getBool(_feedback) ?? true;
  static Future<void> saveInstructions(bool value) async {
    if (!await (await SharedPreferences.getInstance()).setBool(_instructions, value)) {
      throw StateError('Could not save voice instructions preference');
    }
  }
  static Future<void> saveFeedback(bool value) async {
    if (!await (await SharedPreferences.getInstance()).setBool(_feedback, value)) {
      throw StateError('Could not save voice feedback preference');
    }
  }
}
