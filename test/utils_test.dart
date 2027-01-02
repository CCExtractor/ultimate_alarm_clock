import 'package:flutter_test/flutter_test.dart';
import 'package:ultimate_alarm_clock/app/utils/utils.dart';

void main() {
  group('Utils.getInitials', () {
    test('returns empty string for empty or spaces-only username', () {
      expect(Utils.getInitials(''), '');
      expect(Utils.getInitials('   '), '');
    });

    test('handles a one-letter username', () {
      expect(Utils.getInitials('V'), 'V');
    });

    test('keeps normal names unchanged', () {
      expect(Utils.getInitials('Vasiliy Kim'), 'VK');
      expect(Utils.getInitials('Vasiliy'), 'Va');
      expect(Utils.getInitials('vasiliy kim'), 'vk');
      expect(Utils.getInitials('Vasiliy Gennadyevich Kim'), 'VG');
    });

    test('handles repeated and Unicode whitespace', () {
      expect(Utils.getInitials('Vasiliy  Kim'), 'VK');
      expect(Utils.getInitials(' Vasiliy Kim '), 'VK');
      expect(Utils.getInitials('Vasiliy\tKim'), 'VK');
      expect(Utils.getInitials('Vasiliy\u00A0Kim'), 'VK');
      expect(Utils.getInitials('Vasiliy\u0085Kim'), 'VK');
    });

    test('handles Cyrillic and Korean names', () {
      expect(Utils.getInitials('Василий Ким'), 'ВК');
      expect(Utils.getInitials('김바실리'), '김바');
    });

    test('keeps grapheme clusters whole', () {
      expect(Utils.getInitials('😀 Kim'), '😀K');
      expect(Utils.getInitials('🇰🇷 Kim'), '🇰🇷K');
      expect(Utils.getInitials('👋🏽 Kim'), '👋🏽K');
      expect(Utils.getInitials('👩‍💻 Kim'), '👩‍💻K');
      expect(Utils.getInitials('\u0045\u0301mile Zola'), '\u0045\u0301Z');
    });
  });
}
