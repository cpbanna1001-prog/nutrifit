class Validators {
  Validators._();

  static const int minPasswordLength = 6;

  static String? requiredField(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? gmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Gmail address is required';
    final v = value.trim().toLowerCase();
    if (v == 'admin@nutrifit.com') {
      return null;
    }
    final gmailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@gmail\.com$');
    if (gmailRegex.hasMatch(v)) {
      return null;
    }
    if (!v.contains('@')) {
      return 'Enter a valid email address';
    }
    if (!v.endsWith('@gmail.com')) {
      return 'Only @gmail.com email addresses are allowed';
    }
    return 'Enter a valid Gmail address (e.g. user@gmail.com)';
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != original) return 'Passwords do not match';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Mobile number is required';
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      return 'Mobile number must be exactly 10 digits';
    }
    return null;
  }

  static String? mobileNumber(String? value) {
    if (value == null || value.trim().isEmpty) return 'Mobile number is required';
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      return 'Mobile number must be exactly 10 digits';
    }
    return null;
  }

  static String? emailOrPhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Gmail or Mobile Number is required';
    }
    final v = value.trim();
    // Check if 10-digit phone number
    final digits = v.replaceAll(RegExp(r'\D'), '');
    final isPureDigits = v.replaceAll(RegExp(r'[\s\-]'), '') == digits;
    if (digits.length == 10 && isPureDigits) {
      return null;
    }

    final lower = v.toLowerCase();
    // Allow admin email
    if (lower == 'admin@nutrifit.com') {
      return null;
    }

    // Check if valid gmail address
    final gmailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@gmail\.com$');
    if (gmailRegex.hasMatch(lower)) {
      return null;
    }

    if (v.contains('@')) {
      if (!lower.endsWith('@gmail.com')) {
        return 'Only @gmail.com email addresses are allowed';
      }
      return 'Enter a valid Gmail address (e.g. user@gmail.com)';
    }

    return 'Enter a valid Gmail address (@gmail.com) or 10-digit mobile number';
  }

  static String? address(String? value) {
    if (value == null || value.trim().isEmpty) return 'Address is required';
    if (value.trim().length < 10) return 'Please enter your full address';
    return null;
  }

  static String? number(
    String? value, {
    required String field,
    bool allowZero = false,
    bool integer = false,
  }) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    final n = num.tryParse(value.trim());
    if (n == null) return 'Enter a valid number';
    if (integer && n is! int) return '$field must be a whole number';
    if (n < 0 || (!allowZero && n == 0)) {
      return '$field must be ${allowZero ? '0 or more' : 'greater than 0'}';
    }
    return null;
  }
}
