import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/food_provider.dart';
import '../models/food.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({Key? key}) : super(key: key);

  Map<String, double> _groupByCategory(List<Food> foods) {
    final map = <String, double>{};
    for (final f in foods) {
      map[f.category] = (map[f.category] ?? 0) + f.calories;
    }
    return map;
  }

  Color _getCategoryColor(int index) {
    final colors = [
      Colors.blue,
      Colors.orange,
      Colors.green,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.pink,
      Colors.amber,
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FoodProvider>(context);
    final grouped = _groupByCategory(provider.foods);
    final entries = grouped.entries.toList();

    final totalCalories =
        provider.foods.fold<double>(0.0, (p, e) => p + e.calories);
    final totalProtein =
        provider.foods.fold<double>(0.0, (p, e) => p + e.protein);
    final totalCarbs = provider.foods.fold<double>(0.0, (p, e) => p + e.carbs);
    final totalFat = provider.foods.fold<double>(0.0, (p, e) => p + e.fat);
    final avgRating = provider.foods.isEmpty
        ? 0.0
        : provider.foods.fold<double>(0.0, (p, e) => p + e.rating) /
            provider.foods.length;
    final chartMax = entries.isEmpty
        ? 10.0
        : (entries
                .map((e) => e.value)
                .fold<double>(0.0, (a, b) => a > b ? a : b)) *
            1.2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        elevation: 1,
        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.95),
        foregroundColor: Colors.white,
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSummaryCards(
                totalEntries: provider.foods.length,
                totalCalories: totalCalories,
                avgRating: avgRating,
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.bar_chart, color: Colors.blue),
                          SizedBox(width: 8),
                          Text(
                            'Calories per Category',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (entries.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              children: [
                                Icon(Icons.inbox_outlined,
                                    size: 64, color: Colors.grey[400]),
                                const SizedBox(height: 8),
                                const Text(
                                  'No data yet',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        SizedBox(
                          height: 300,
                          child: BarChart(
                            BarChartData(
                              alignment: BarChartAlignment.spaceAround,
                              maxY: chartMax,
                              barGroups: entries.asMap().entries.map((e) {
                                final idx = e.key;
                                final kv = e.value;
                                return BarChartGroupData(
                                  x: idx,
                                  barRods: [
                                    BarChartRodData(
                                      toY: kv.value,
                                      width: 22,
                                      color: _getCategoryColor(idx),
                                    ),
                                  ],
                                );
                              }).toList(),
                              titlesData: FlTitlesData(
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 44,
                                    interval: chartMax / 5,
                                    getTitlesWidget: (val, meta) {
                                      // show integer ticks
                                      final text = val.toInt().toString();
                                      return Padding(
                                        padding:
                                            const EdgeInsets.only(right: 8.0),
                                        child: Text(text,
                                            style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 12)),
                                      );
                                    },
                                  ),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (val, meta) {
                                      final idx = val.toInt();
                                      if (idx < 0 || idx >= entries.length) {
                                        return const SizedBox.shrink();
                                      }
                                      final label = entries[idx].key;
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: SizedBox(
                                          width: 60,
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              label,
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                color: _getCategoryColor(idx),
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              gridData: FlGridData(
                                show: true,
                                drawVerticalLine: false,
                                getDrawingHorizontalLine: (value) => FlLine(
                                  color: Colors.grey.shade300,
                                  strokeWidth: 1,
                                  dashArray: [5, 5],
                                ),
                              ),
                              borderData: FlBorderData(show: false),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.dining, color: Colors.green),
                          SizedBox(width: 8),
                          Text(
                            'Total Nutrition',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildNutritionRow(
                        icon: Icons.local_fire_department,
                        label: 'Protein',
                        value: '${totalProtein.toStringAsFixed(1)}g',
                        color: Colors.red,
                      ),
                      const SizedBox(height: 12),
                      _buildNutritionRow(
                        icon: Icons.grass,
                        label: 'Carbs',
                        value: '${totalCarbs.toStringAsFixed(1)}g',
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 12),
                      _buildNutritionRow(
                        icon: Icons.opacity,
                        label: 'Fat',
                        value: '${totalFat.toStringAsFixed(1)}g',
                        color: Colors.orange,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards({
    required int totalEntries,
    required double totalCalories,
    required double avgRating,
  }) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            icon: Icons.restaurant,
            label: 'Total Entries',
            value: totalEntries.toString(),
            color: Colors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.local_fire_department,
            label: 'Total Calories',
            value: '${totalCalories.toStringAsFixed(0)}',
            color: Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            icon: Icons.star,
            label: 'Avg Rating',
            value: avgRating.toStringAsFixed(1),
            color: Colors.amber,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
