import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/perks_provider.dart';
import '../../screens/auth_screen.dart';
import 'refill_details_dialog.dart';
import '../../providers/order_provider.dart';
import '../../utils/currency_format.dart';

Future<void> openRefillDialog(
  BuildContext context,
  Product product,
  String grind,
  int quantity,
) async {
  final auth = context.read<AuthProvider>();
  if (!auth.isAuthenticated) {
    auth.clearMessages();
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const AuthScreen()));
    if (!context.mounted || !auth.isAuthenticated) return;
  }
  if (!context.mounted) return;
  final perks = context.read<PerksProvider>();
  final orders = context.read<OrderProvider>();
  final subtotal = product.price * quantity;
  final fee = orders.calculateDelivery(subtotal);
  final setup = await showRefillSetupDialog(
    context,
    name: auth.fullName,
    summary:
        '${product.name} · $grind · $quantity bag(s)\n\nCoffee: ${formatKzt(subtotal)}\nDelivery: ${fee == 0 ? 'Free' : formatKzt(fee)}\nEstimated total: ${formatKzt(subtotal + fee)}',
  );
  if (setup == null || !context.mounted) return;
  try {
    await perks.create(
      product.id,
      grind,
      quantity,
      setup.interval,
      setup.details,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Refill created. Manage it in Profile.')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
}
