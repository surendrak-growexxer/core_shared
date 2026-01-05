import 'dart:io';
import 'package:flutter/services.dart';

enum Environment { dev, stage, prod }

class EnvironmentLoader {
  static EnvironmentLoader? _instance;
  static EnvironmentLoader get instance => _instance ??= EnvironmentLoader._();
  
  EnvironmentLoader._();

  Environment _currentEnvironment = Environment.dev;
  Map<String, String> _config = {};
  bool _isLoaded = false;

  Environment get currentEnvironment => _currentEnvironment;
  bool get isLoaded => _isLoaded;

  /// Initialize environment loader with specific environment
  Future<void> initialize({Environment? environment}) async {
    _currentEnvironment = environment ?? _detectEnvironment();
    await _loadConfig();
  }

  /// Get configuration value by key
  String? getString(String key) {
    if (!_isLoaded) return null;
    return _config[key];
  }

  /// Get configuration value with fallback
  String getStringOrDefault(String key, String defaultValue) {
    return getString(key) ?? defaultValue;
  }

  /// Get boolean configuration value
  bool getBool(String key, {bool defaultValue = false}) {
    final value = getString(key);
    if (value == null) return defaultValue;
    return value.toLowerCase() == 'true';
  }

  /// Get integer configuration value
  int getInt(String key, {int defaultValue = 0}) {
    final value = getString(key);
    if (value == null) return defaultValue;
    return int.tryParse(value) ?? defaultValue;
  }

  /// Get double configuration value
  double getDouble(String key, {double defaultValue = 0.0}) {
    final value = getString(key);
    if (value == null) return defaultValue;
    return double.tryParse(value) ?? defaultValue;
  }

  /// Check if configuration key exists
  bool hasKey(String key) {
    return _config.containsKey(key);
  }

  /// Get all configuration keys (read-only)
  List<String> get keys => List.unmodifiable(_config.keys);

  Environment _detectEnvironment() {
    const env = String.fromEnvironment('ENVIRONMENT', defaultValue: 'dev');
    switch (env.toLowerCase()) {
      case 'prod':
      case 'production':
        return Environment.prod;
      case 'stage':
      case 'staging':
        return Environment.stage;
      default:
        return Environment.dev;
    }
  }

  Future<void> _loadConfig() async {
    try {
      final envFileName = _getEnvFileName();
      final content = await rootBundle.loadString('assets/env/$envFileName');
      _parseEnvContent(content);
      _isLoaded = true;
    } catch (e) {
      // Fail safely - log error but don't crash
      _config = {};
      _isLoaded = false;
      print('Warning: Failed to load environment config: $e');
    }
  }

  String _getEnvFileName() {
    switch (_currentEnvironment) {
      case Environment.dev:
        return '.env.dev';
      case Environment.stage:
        return '.env.stage';
      case Environment.prod:
        return '.env.prod';
    }
  }

  void _parseEnvContent(String content) {
    _config.clear();
    final lines = content.split('\n');
    
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      
      final parts = trimmed.split('=');
      if (parts.length >= 2) {
        final key = parts[0].trim();
        final value = parts.sublist(1).join('=').trim();
        _config[key] = _removeQuotes(value);
      }
    }
  }

  String _removeQuotes(String value) {
    if ((value.startsWith('"') && value.endsWith('"')) ||
        (value.startsWith("'") && value.endsWith("'"))) {
      return value.substring(1, value.length - 1);
    }
    return value;
  }
}