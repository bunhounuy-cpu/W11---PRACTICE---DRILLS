import 'package:flutter/material.dart';

import '../../models/grocery.dart';

class GroceryTile extends StatelessWidget {
  const GroceryTile({super.key, required this.grocery});

  final Grocery grocery;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ListTile(
        leading: Container(
          width: 20,
          height: 20,
          color: grocery.category.color,
        ),
        title: Text(grocery.name),
        trailing: Text(grocery.quantity.toString()),
      ),
    );
  }
}
