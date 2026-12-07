import 'package:flutter/material.dart';

import 'app_colors.dart';

Color orderStatusColor(String status) => switch (status) {
  'Delivered' => Colors.green,
  'Cancelled' => Colors.red,
  'Preparing' => Colors.orange,
  'Shipped' => Colors.blue,
  _ => AppColors.lavender,
};
