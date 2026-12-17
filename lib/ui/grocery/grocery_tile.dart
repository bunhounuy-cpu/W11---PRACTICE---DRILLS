import 'package:flutter/material.dart';

import '../../models/grocery.dart';

class GroceryTile extends StatelessWidget {
  const GroceryTile({
    super.key,
    required this.grocery,
    this.isSelected = false,
    this.onTap,
    this.onLongPress,
  });

  final Grocery grocery;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      selected: isSelected,
      selectedTileColor: Theme.of(context).colorScheme.primaryContainer
          .withValues(alpha: 0.35),
      leading: isSelected
          ? const Icon(Icons.check_circle, color: Colors.blue)
          : Container(width: 20, height: 20, color: grocery.category.color),
      title: Text(grocery.name),
      trailing: Text(grocery.quantity.toString()),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}
