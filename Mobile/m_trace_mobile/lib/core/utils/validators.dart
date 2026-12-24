class Validators {
  const Validators._();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _trackingPattern = RegExp(r'^MW-[A-Z0-9]{4,12}$');
  static final RegExp _malawiPhonePattern = RegExp(r'^(\+265|0)(88|99|98|21)\d{7}$');

  static String? requiredField(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    return null;
  }

  static String? email(String? value) {
    final requiredError = requiredField(value, label: 'Email address');
    if (requiredError != null) {
      return requiredError;
    }
    if (!_emailPattern.hasMatch(value!.trim())) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? malawiPhone(String? value) {
    final requiredError = requiredField(value, label: 'Phone number');
    if (requiredError != null) {
      return requiredError;
    }
    final compact = value!.replaceAll(RegExp(r'[\s-]'), '');
    if (!_malawiPhonePattern.hasMatch(compact)) {
      return 'Enter a valid Malawi phone number.';
    }
    return null;
  }

  static String? trackingCode(String? value) {
    final requiredError = requiredField(value, label: 'Tracking code');
    if (requiredError != null) {
      return requiredError;
    }
    if (!_trackingPattern.hasMatch(value!.trim().toUpperCase())) {
      return 'Use the format MW-XXXXXXXX.';
    }
    return null;
  }

  static String? positiveWeight(String? value) {
    final requiredError = requiredField(value, label: 'Weight');
    if (requiredError != null) {
      return requiredError;
    }
    final parsed = double.tryParse(value!.trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a valid weight greater than 0.';
    }
    if (parsed > 500) {
      return 'Maximum single parcel weight is 500 kg.';
    }
    return null;
  }

  static String? minLength(
    String? value, {
    required int length,
    String label = 'This field',
  }) {
    final requiredError = requiredField(value, label: label);
    if (requiredError != null) {
      return requiredError;
    }
    if (value!.trim().length < length) {
      return '$label must be at least $length characters.';
    }
    return null;
  }
}
