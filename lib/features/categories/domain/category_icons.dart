import 'package:flutter/material.dart';

/// Ikon yang bisa dipilih user. DB menyimpan NAMA (string), bukan codepoint.
class CategoryIcons {
  CategoryIcons._();

  static const Map<String, IconData> _map = {
    'restaurant': Icons.restaurant,
    'local_cafe': Icons.local_cafe,
    'shopping_bag': Icons.shopping_bag,
    'shopping_cart': Icons.shopping_cart,
    'directions_car': Icons.directions_car,
    'directions_bus': Icons.directions_bus,
    'local_gas_station': Icons.local_gas_station,
    'flight': Icons.flight,
    'home': Icons.home,
    'receipt_long': Icons.receipt_long,
    'movie': Icons.movie,
    'sports_esports': Icons.sports_esports,
    'fitness_center': Icons.fitness_center,
    'local_hospital': Icons.local_hospital,
    'school': Icons.school,
    'book': Icons.book,
    'pets': Icons.pets,
    'child_care': Icons.child_care,
    'payments': Icons.payments,
    'redeem': Icons.redeem,
    'trending_up': Icons.trending_up,
    'card_giftcard': Icons.card_giftcard,
    'work': Icons.work,
    'savings': Icons.savings,
    'more_horiz': Icons.more_horiz,
  };

  static const String defaultName = 'more_horiz';

  static List<String> get names => _map.keys.toList();

  static IconData fromName(String? name) =>
      _map[name] ?? Icons.category_outlined;
}
