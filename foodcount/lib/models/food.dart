class Food {
  int? id;
  String name;
  String category;
  String note;
  String imagePath; // local path
  int rating; // 1..5
  DateTime date;
  double calories;
  double carbs;
  double protein;
  double fat;

  Food({
    this.id,
    required this.name,
    required this.category,
    required this.note,
    required this.imagePath,
    required this.rating,
    required this.date,
    required this.calories,
    required this.carbs,
    required this.protein,
    required this.fat,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'note': note,
      'imagePath': imagePath,
      'rating': rating,
      'date': date.toIso8601String(),
      'calories': calories,
      'carbs': carbs,
      'protein': protein,
      'fat': fat,
    };
  }

  static Food fromMap(Map<String, dynamic> m) {
    return Food(
      id: m['id'],
      name: m['name'],
      category: m['category'],
      note: m['note'] ?? '',
      imagePath: m['imagePath'] ?? '',
      rating: m['rating'] ?? 0,
      date: DateTime.parse(m['date']),
      calories: (m['calories'] as num).toDouble(),
      carbs: (m['carbs'] as num).toDouble(),
      protein: (m['protein'] as num).toDouble(),
      fat: (m['fat'] as num).toDouble(),
    );
  }
}
