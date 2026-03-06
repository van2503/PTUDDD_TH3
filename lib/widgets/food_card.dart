import 'package:flutter/material.dart';
import '../models/food.dart';

class FoodCard extends StatelessWidget {
  final Food food;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const FoodCard({super.key, required this.food, this.onDelete, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.network(
            food.image,
            height: 80,
            width: 80,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Icon(Icons.fastfood, color: colorScheme.primary);
            },
          ),
        ),

        title: Text(food.name),

        subtitle: Text("${food.category} - ${food.area}"),

        trailing: onDelete == null
            ? null
            : IconButton(
                onPressed: onDelete,
                icon: Icon(Icons.delete, color: colorScheme.error),
              ),
      ),
    );
  }
}
