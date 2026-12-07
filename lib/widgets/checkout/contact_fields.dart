import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../utils/contact_validation.dart';
import 'checkout_payment_option.dart';
import 'order_summary_widgets.dart';

class ContactFields extends StatelessWidget {
  final TextEditingController name, phone, address;
  final bool enabled;
  const ContactFields({
    super.key,
    required this.name,
    required this.phone,
    required this.address,
    this.enabled = true,
  });
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const OrderSectionTitle('Contact information', Icons.person_outline),
      const SizedBox(height: 16),
      TextFormField(
        controller: name,
        enabled: enabled,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          labelText: 'Full name',
          prefixIcon: Icon(Icons.person_outline),
        ),
        validator: validateCustomerName,
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: phone,
        enabled: enabled,
        keyboardType: TextInputType.phone,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9+() -]')),
        ],
        decoration: const InputDecoration(
          labelText: 'Phone number',
          hintText: '+7 700 000 0000',
          prefixIcon: Icon(Icons.phone_outlined),
        ),
        validator: validatePhone,
      ),
      const SizedBox(height: 24),
      const OrderSectionTitle(
        'Delivery address',
        Icons.local_shipping_outlined,
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: address,
        enabled: enabled,
        maxLines: 3,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Full address',
          hintText: 'City, street, building, apartment',
          alignLabelWithHint: true,
          prefixIcon: Icon(Icons.location_on_outlined),
        ),
        validator: validateAddress,
      ),
    ],
  );
}

class PaymentSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String>? onChanged;
  const PaymentSelector({super.key, required this.selected, this.onChanged});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      const OrderSectionTitle('Payment method', Icons.payments_outlined),
      const SizedBox(height: 12),
      for (final option in ['Card on delivery', 'Cash on delivery']) ...[
        CheckoutPaymentOption(
          title: option,
          selected: selected == option,
          onTap: onChanged == null ? null : () => onChanged!(option),
          subtitle: option == 'Card on delivery'
              ? 'Pay by card when your order arrives'
              : 'Pay in cash when your order arrives',
          icon: option == 'Card on delivery'
              ? Icons.credit_card
              : Icons.payments_outlined,
        ),
        if (option == 'Card on delivery') const SizedBox(height: 10),
      ],
    ],
  );
}
