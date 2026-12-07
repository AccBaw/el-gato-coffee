final _digitGroups = RegExp(r'\B(?=(\d{3})+(?!\d))');

/// Display whole tenge consistently throughout the shop.
String formatKzt(num amount) {
  final value = amount.round().toString();
  return "${value.replaceAllMapped(_digitGroups, (_) => ' ')} ₸";
}
