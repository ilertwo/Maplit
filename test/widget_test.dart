import 'package:flutter_test/flutter_test.dart';
import 'package:maplit/config/app_config.dart';

void main() {
  group('AppConfig environment tests', () {
    test('Default environment is dev with logging enabled', () {
      expect(AppConfig.env, 'dev');
      expect(AppConfig.isDev, isTrue);
      expect(AppConfig.enableLogging, isTrue);
      expect(AppConfig.apiBaseUrl, isNotEmpty);
    });
  });
}