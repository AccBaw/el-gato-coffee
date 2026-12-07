String? validateCustomerName(String? value) =>
    (value?.trim().length ?? 0) < 2 ? 'Enter your full name' : null;
String? validatePhone(String? value) {
  final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
  return digits.length < 10 || digits.length > 15
      ? 'Enter a valid phone number'
      : null;
}

String? validateAddress(String? value) =>
    (value?.trim().length ?? 0) < 5 ? 'Enter your delivery address' : null;
