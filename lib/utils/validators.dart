class Validators {
  static const int maxNameLength = 50;
  static const int maxEmailLength = 100;
  static const int maxPhoneLength = 10;
  static const int maxPasswordLength = 20;

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    if (value.length > maxEmailLength) {
      return 'Email must be at most $maxEmailLength characters';
    }

    final emailRegex = RegExp(r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+');

    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    if (value.length > maxPasswordLength) {
      return 'Password must be at most $maxPasswordLength characters';
    }

    return null;
  }

  static String? validatePasswordStrict(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    if (value.length > maxPasswordLength) {
      return 'Password must be at most $maxPasswordLength characters';
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }

    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }

    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }

    if (value.length > maxPasswordLength) {
      return 'Password must be at most $maxPasswordLength characters';
    }

    if (value != password) {
      return 'Passwords do not match';
    }

    return null;
  }

  static String? validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Full name is required';
    }

    if (value.length < 3) {
      return 'Name must be at least 3 characters';
    }

    if (value.length > maxNameLength) {
      return 'Name must be at most $maxNameLength characters';
    }

    final nameRegex = RegExp(r"^[a-zA-Z\s\-']+$");
    if (!nameRegex.hasMatch(value)) {
      return 'Name can only contain letters, spaces, hyphens, and apostrophes';
    }

    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    if (value.length > maxPhoneLength) {
      return 'Phone number must be at most $maxPhoneLength characters';
    }

    final phoneRegex = RegExp(r'^[\d\s\-\(\)\+]+$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Phone number can only contain digits';
    }

    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');

    if (digitsOnly.length < 10) {
      return 'Please enter a valid phone number';
    }

    return null;
  }

  static String? validateCheckbox(bool? value, String message) {
    if (value == null || !value) {
      return message;
    }

    return null;
  }

  static int getPasswordStrength(String password) {
    int strength = 0;

    if (password.length >= 6) strength++;
    if (password.length <= 20) strength++;
    if (password.contains(RegExp(r'[A-Z]'))) strength++;
    if (password.contains(RegExp(r'[0-9]'))) strength++;

    return strength;
  }

  static bool isPasswordStrong(String password) {
    return password.length >= 6 &&
        password.length <= maxPasswordLength &&
        password.contains(RegExp(r'[A-Z]')) &&
        password.contains(RegExp(r'[0-9]'));
  }
}
