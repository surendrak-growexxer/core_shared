import 'dart:convert';
import '../foundation/app_logger.dart';

typedef Json = Map<String, dynamic>;

class JsonUtils {
  static Json? safeParse(String script) {
    try {
      return jsonDecode(script) as Json;
    } catch (e) {
      AppLogger.e('JsonUtils: Error parsing JSON', e);
      return null;
    }
  }

  static String? safeEncode(Json? json) {
    try {
      if (json == null) return null;
      return jsonEncode(json);
    } catch (e) {
      AppLogger.e('JsonUtils: Error encoding JSON', e);
      return null;
    }
  }
}
