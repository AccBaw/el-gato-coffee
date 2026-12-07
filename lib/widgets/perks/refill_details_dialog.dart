import 'package:flutter/material.dart';
import '../../models/perk.dart';
import '../checkout/contact_fields.dart';

class RefillSetup {
  final int interval;
  final RefillDetails details;
  const RefillSetup(this.interval, this.details);
}

Future<RefillDetails?> showRefillDetailsDialog(
  BuildContext context, {
  required String name,
  RefillDetails? initial,
}) async {
  final result = await showDialog<RefillSetup>(
    context: context,
    builder: (_) => _RefillDetailsDialog(name: name, initial: initial),
  );
  return result?.details;
}

Future<RefillSetup?> showRefillSetupDialog(
  BuildContext context, {
  required String name,
  required String summary,
}) => showDialog<RefillSetup>(
  context: context,
  builder: (_) => _RefillDetailsDialog(name: name, summary: summary),
);

class _RefillDetailsDialog extends StatefulWidget {
  final String name;
  final RefillDetails? initial;
  final String? summary;
  const _RefillDetailsDialog({required this.name, this.initial, this.summary});
  @override
  State<_RefillDetailsDialog> createState() => _RefillDetailsDialogState();
}

class _RefillDetailsDialogState extends State<_RefillDetailsDialog> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name, _phone, _address;
  late String _payment;
  late bool _showDetails;
  int _interval = 4;
  @override
  void initState() {
    super.initState();
    _showDetails = widget.summary == null;
    _name = TextEditingController(
      text: widget.initial?.customerName ?? widget.name,
    );
    _phone = TextEditingController(text: widget.initial?.phone ?? '');
    _address = TextEditingController(text: widget.initial?.address ?? '');
    _payment = widget.initial?.paymentMethod == 'Cash on delivery'
        ? 'Cash on delivery'
        : 'Card on delivery';
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.summary == null
          ? 'Refill delivery & payment'
          : _showDetails
          ? '2 of 2 · Delivery & payment'
          : '1 of 2 · Automatic refill',
    ),
    content: SizedBox(
      width: 440,
      child: SingleChildScrollView(
        child: _showDetails
            ? Form(
                key: _form,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ContactFields(
                      name: _name,
                      phone: _phone,
                      address: _address,
                    ),
                    const SizedBox(height: 24),
                    PaymentSelector(
                      selected: _payment,
                      onChanged: (value) => setState(() => _payment = value),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Demo only. These details are saved for this subscription. No real payment.',
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.summary!),
                  const SizedBox(height: 18),
                  DropdownButtonFormField<int>(
                    initialValue: _interval,
                    decoration: const InputDecoration(labelText: 'Frequency'),
                    items: [
                      for (final n in [2, 4, 8])
                        DropdownMenuItem(
                          value: n,
                          child: Text('Every $n weeks'),
                        ),
                    ],
                    onChanged: (v) => setState(() => _interval = v!),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Demo scheduling only. Current coffee price applies at delivery.',
                  ),
                ],
              ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () {
          if (_showDetails && widget.summary != null) {
            FocusScope.of(context).unfocus();
            setState(() => _showDetails = false);
          } else {
            Navigator.pop(context);
          }
        },
        child: Text(_showDetails && widget.summary != null ? 'Back' : 'Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_showDetails) {
            setState(() => _showDetails = true);
            return;
          }
          if (_form.currentState!.validate()) {
            Navigator.pop(
              context,
              RefillSetup(
                _interval,
                RefillDetails(
                  _name.text.trim(),
                  _phone.text.trim(),
                  _address.text.trim(),
                  _payment,
                ),
              ),
            );
          }
        },
        child: Text(_showDetails ? 'Confirm details' : 'Continue'),
      ),
    ],
  );
}
