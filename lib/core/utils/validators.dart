class Validators {
  Validators._();

  /// Egyptian mobile: 010/011/012/015 + 8 digits (11) or without leading 0 (10).
  static bool egyptianPhone(String input) {
    final d = input.replaceAll(RegExp(r'\s|-'), '');
    return RegExp(r'^0?1[0125]\d{8}$').hasMatch(d);
  }

  static String normalizePhone(String input) {
    final d = input.replaceAll(RegExp(r'\s|-'), '');
    return d.startsWith('0') ? d.substring(1) : d;
  }

  static bool otp(String code, {int length = 6}) =>
      RegExp('^\\d{$length}\$').hasMatch(code);

  /// Vodafone Cash / InstaPay reference: 8-16 alphanumerics.
  static bool paymentReference(String ref) =>
      RegExp(r'^[A-Za-z0-9]{8,16}$').hasMatch(ref.trim());

  static bool plateLetters(String v) =>
      RegExp(r'^[\u0621-\u064A](\s?[\u0621-\u064A]){1,2}$').hasMatch(v.trim());

  static bool plateNumbers(String v) => RegExp(r'^\d{3,4}$').hasMatch(v.trim());
}
