import 'package:flutter/material.dart';

class CategoryData {
  final String name;
  final IconData icon;
  final Color color;

  const CategoryData({
    required this.name,
    required this.icon,
    required this.color,
  });
}

const List<CategoryData> appCategories = [
  CategoryData(name: 'Job', icon: Icons.work_rounded, color: Colors.blueAccent),
  CategoryData(name: 'Cooking', icon: Icons.restaurant_rounded, color: Colors.orangeAccent),
  CategoryData(name: 'Television', icon: Icons.tv_rounded, color: Colors.redAccent),
  CategoryData(name: 'Study', icon: Icons.menu_book_rounded, color: Colors.greenAccent),
  CategoryData(name: 'Exercise', icon: Icons.directions_run_rounded, color: Colors.cyanAccent),
  CategoryData(name: 'General', icon: Icons.category_rounded, color: Colors.grey),
];

CategoryData getCategoryData(String name) {
  return appCategories.firstWhere(
    (c) => c.name.toLowerCase() == name.toLowerCase(),
    orElse: () => appCategories.last, // General
  );
}
