import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../utils/platform_file.dart';
import '../models/food.dart';
import '../utils/helpers.dart';

class FoodCard extends StatelessWidget {
  final Food food;
  final VoidCallback onTap;
  const FoodCard({required this.food, required this.onTap, Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 110,
              height: 88,
              margin: const EdgeInsets.all(8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: (() {
                  if (food.imagePath.isNotEmpty) {
                    if (food.imagePath.startsWith('data:')) {
                      try {
                        final comma = food.imagePath.indexOf(',');
                        final b64 = food.imagePath.substring(comma + 1);
                        final bytes = base64Decode(b64);
                        return Image.memory(bytes,
                            fit: BoxFit.cover,
                            width: double.infinity,
                            height: double.infinity);
                      } catch (e) {
                        // fallthrough to avatar
                      }
                    }
                    if (!kIsWeb &&
                        makeFile(food.imagePath) != null &&
                        (makeFile(food.imagePath) as dynamic).existsSync()) {
                      return Image.file(makeFile(food.imagePath) as dynamic,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity);
                    }
                  }
                  return Container(
                    color: theme.colorScheme.primary.withOpacity(0.08),
                    child: Center(
                      child: Text(
                        (food.name.isNotEmpty ? food.name[0] : '?')
                            .toUpperCase(),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  );
                })(),
              ),
            ),
            SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(food.name,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(food.category, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 4),
                    Text(formatDate(food.date),
                        style: theme.textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Text(
                        '${food.calories.toStringAsFixed(0)} kcal • Rating: ${food.rating}',
                        style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
