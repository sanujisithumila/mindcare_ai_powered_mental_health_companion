class Validators {
  // Maximum character limits
  static const int maxNameLength = 50;
  static const int maxEmailLength = 100;
  static const int maxPhoneLength = 10;
  static const int maxPasswordLength = 20;

  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    // Check max length
    if (value.length > maxEmailLength) {
      return 'Email must be at most $maxEmailLength characters';
    }

    // Email regex pattern
    final emailRegex = RegExp(r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+');

    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }

    return null;
  }

  // Password validation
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

    // Check for at least one uppercase letter
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }

    // Check for at least one digit
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }

    return null;
  }

  // Confirm password validation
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

  // Full name validation - allow only letters and spaces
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

    // Check if name contains only letters, spaces, hyphens, and apostrophes
    final nameRegex = RegExp(r"^[a-zA-Z\s\-']+$");
    if (!nameRegex.hasMatch(value)) {
      return 'Name can only contain letters, spaces, hyphens, and apostrophes';
    }

    return null;
  }

  // Phone number validation - allow only numbers and specific symbols
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }

    if (value.length > maxPhoneLength) {
      return 'Phone number must be at most $maxPhoneLength characters';
    }

    // Allow only digits, spaces, hyphens, parentheses, and plus sign for country code
    final phoneRegex = RegExp(r'^[\d\s\-\(\)\+]+$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Phone number can only contain digits';
    }

    // Remove any non-digit characters to check the actual number length
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');

    if (digitsOnly.length < 10) {
      return 'Please enter a valid phone number';
    }

    return null;
  }

  // General required field validation with max length
  // static String? validateRequired(
  //   String? value,
  //   String fieldName, {
  //   int? maxLength,
  // }) {
  //   if (value == null || value.isEmpty) {
  //     return '$fieldName is required';
  //   }

  //   if (maxLength != null && value.length > maxLength) {
  //     return '$fieldName must be at most $maxLength characters';
  //   }

  //   return null;
  // }

  // Validate if checkbox is checked
  static String? validateCheckbox(bool? value, String message) {
    if (value == null || !value) {
      return message;
    }

    return null;
  }
}
