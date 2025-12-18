import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food.dart';
import '../providers/food_provider.dart';
import 'add_food_screen.dart';
import '../utils/helpers.dart';
import '../utils/platform_file.dart';

class DetailScreen extends StatelessWidget {
  final Food food;
  const DetailScreen({required this.food, Key? key}) : super(key: key);

  Widget _buildImageWidget() {
    if (food.imagePath.isNotEmpty) {
      if (food.imagePath.startsWith('data:')) {
        try {
          final comma = food.imagePath.indexOf(',');
          final b64 = food.imagePath.substring(comma + 1);
          final bytes = base64Decode(b64);
          return Image.memory(
            bytes,
            fit: BoxFit.contain,
          );
        } catch (e) {
          // fallthrough to placeholder
        }
      }
      if (!kIsWeb) {
        final f = makeFile(food.imagePath);
        if (f != null && (f as dynamic).existsSync()) {
          return Image.file(
            f as dynamic,
            fit: BoxFit.contain,
          );
        }
      }
    }
    return Center(
      child: Icon(Icons.image, size: 80, color: Colors.grey[400]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FoodProvider>(context, listen: false);
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobile = screenWidth < 800;

    return Scaffold(
      appBar: AppBar(
        title: Text(food.name),
        elevation: 1,
        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.95),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => AddFoodScreen(editing: food)));
            },
          ),
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text('Delete?'),
                  content: Text('Delete this entry?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text('Cancel')),
                    TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text('Delete')),
                  ],
                ),
              );
              if (ok == true) {
                await provider.deleteFood(food.id!);
                Navigator.pop(context);
              }
            },
          )
        ],
      ),
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A4174), Color(0xFF49769F), Color(0xFF4E8EA2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: isMobile
                  ? _buildMobileLayout(context)
                  : _buildDesktopLayout(context, screenHeight),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            height: 240,
            color: Colors.grey[200],
            child: _buildImageWidget(),
          ),
          _buildInfoSection(context),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(BuildContext context, double screenHeight) {
    final imageHeight = screenHeight - 120;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info di kiri
          Expanded(
            flex: 1,
            child: _buildInfoSection(context),
          ),
          const SizedBox(width: 24),
          // Gambar di kanan
          Expanded(
            flex: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                height: imageHeight > 400 ? imageHeight : 400,
                color: Colors.grey[200],
                child: _buildImageWidget(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(food.name,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildInfoRow(Icons.category, 'Category', food.category),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.calendar_today, 'Date', formatDate(food.date)),
          const SizedBox(height: 8),
          _buildInfoRow(Icons.star, 'Rating', '${food.rating} / 5'),
          const SizedBox(height: 20),
          Text('Nutrition Information',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildNutritionChip(
                  '${food.calories.toStringAsFixed(0)} kcal', Colors.orange),
              _buildNutritionChip('Protein ${food.protein}g', Colors.red),
              _buildNutritionChip('Carbs ${food.carbs}g', Colors.blue),
              _buildNutritionChip('Fat ${food.fat}g', Colors.green),
            ],
          ),
          const SizedBox(height: 20),
          Text('Note:',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(food.note.isNotEmpty ? food.note : 'No notes',
              style:
                  theme.textTheme.bodyLarge?.copyWith(color: Colors.grey[700])),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text('$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        Text(value,
            style: const TextStyle(fontSize: 16, color: Colors.black87)),
      ],
    );
  }

  Widget _buildNutritionChip(String label, Color color) {
    return Chip(
      label: Text(label,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w600)),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }
}
