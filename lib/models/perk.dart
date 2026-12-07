class RewardOffer {
  final String code;
  final String label;
  const RewardOffer(this.code, this.label);
  static const offers = [
    RewardOffer('passport5', '5% coffee discount'),
    RewardOffer('passport_drip', 'Free drip coffee box'),
    RewardOffer('passport_merch', 'Exclusive EL GATO merchandise'),
    RewardOffer('birthday_drip', 'Birthday drip coffee box'),
  ];
  static String labelFor(String code) => offers
      .firstWhere(
        (r) => r.code == code,
        orElse: () => RewardOffer(code, 'Reward'),
      )
      .label;
}

class PerkStatus {
  final int stamps;
  final bool birthday;
  final Set<String> redeemed;
  const PerkStatus(this.stamps, this.birthday, this.redeemed);
  factory PerkStatus.fromJson(Map<String, dynamic> j) => PerkStatus(
    (j['stamps'] as num).toInt(),
    j['birthday'] == true,
    Set<String>.from(j['redeemed'] as List),
  );
  List<RewardOffer> get available => RewardOffer.offers
      .where(
        (r) =>
            !redeemed.contains(r.code) &&
            (switch (r.code) {
              'passport5' => stamps >= 3,
              'passport_drip' => stamps >= 5,
              'passport_merch' => stamps >= 10,
              'birthday_drip' => birthday,
              _ => false,
            }),
      )
      .toList();
}

class RefillDetails {
  final String customerName, phone, address, paymentMethod;
  const RefillDetails(
    this.customerName,
    this.phone,
    this.address,
    this.paymentMethod,
  );

  Map<String, dynamic> toRpc() => {
    'p_customer_name': customerName,
    'p_phone': phone,
    'p_delivery_address': address,
    'p_payment_method': paymentMethod,
  };
}

class RefillSubscription {
  final String id, grind, status;
  final int productId, quantity, intervalWeeks;
  final DateTime nextDelivery;
  final RefillDetails? details;
  const RefillSubscription({
    required this.id,
    required this.grind,
    required this.status,
    required this.productId,
    required this.quantity,
    required this.intervalWeeks,
    required this.nextDelivery,
    this.details,
  });
  factory RefillSubscription.fromJson(Map<String, dynamic> j) =>
      RefillSubscription(
        id: j['id'] as String,
        grind: j['grind'] as String,
        status: j['status'] as String,
        productId: (j['product_id'] as num).toInt(),
        quantity: (j['quantity'] as num).toInt(),
        intervalWeeks: (j['interval_weeks'] as num).toInt(),
        nextDelivery: DateTime.parse(j['next_delivery'] as String),
        details:
            [
              'customer_name',
              'phone',
              'delivery_address',
              'payment_method',
            ].every(
              (key) => j[key] is String && (j[key] as String).trim().isNotEmpty,
            )
            ? RefillDetails(
                j['customer_name'] as String,
                j['phone'] as String,
                j['delivery_address'] as String,
                j['payment_method'] as String,
              )
            : null,
      );
}
