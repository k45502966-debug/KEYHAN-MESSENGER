class Validators {
  Validators._();

  static final RegExp _usernameRegExp = RegExp(r'^[a-z0-9_]{3,32}$');
  static final RegExp _phoneDigitsRegExp = RegExp(r'^[0-9]{6,15}$');

  static String normalizePhone(String countryCode, String rawPhone) {
    var digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return '$countryCode$digits';
  }

  static bool isValidLocalPhone(String rawPhone) {
    var digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return _phoneDigitsRegExp.hasMatch(digits);
  }

  static bool isValidUsername(String username) {
    return _usernameRegExp.hasMatch(username.trim().toLowerCase());
  }
}
