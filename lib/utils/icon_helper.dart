import 'package:flutter/material.dart';

IconData getCategoryIcon(String category) {
  switch (category.toLowerCase()) {
    case 'cake':
      return Icons.cake;
    case 'drink':
      return Icons.local_cafe;
    case 'ice cream':
      return Icons.icecream;
    case 'pastry':
      return Icons.breakfast_dining;
    case 'dessert':
      return Icons.cookie;
    default:
      return Icons.restaurant_menu;
  }
}

IconData getStatusIcon(String status) {
  switch (status) {
    case 'Pending':
      return Icons.hourglass_bottom;
    case 'Preparing':
      return Icons.restaurant;
    case 'Served':
      return Icons.room_service;
    case 'Paid':
      return Icons.payments;
    default:
      return Icons.receipt_long;
  }
}