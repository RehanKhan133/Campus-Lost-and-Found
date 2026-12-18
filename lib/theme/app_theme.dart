import 'package:flutter/material.dart';

const Color kCardGrey = Color(0xFFF1F5F9);
const Color kBorderGrey = Color(0xFFE2E8F0);
const Color kMaroon = Color(0xFF881337);
const Color kNavy = Color(0xFF0F172A);
const Color kNavyMid = Color(0xFF1E3A8A);
const String kAvatarImg =
    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200&q=80';
const String kFallbackImg =
    'https://images.unsplash.com/photo-1586769852044-692d40e983d5?w=400&q=80';

InputDecoration deco(
  String label, {
  String? hint,
  Widget? prefix,
  Widget? suffix,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: prefix,
    suffixIcon: suffix,
    filled: true,
    fillColor: kCardGrey,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
    ),
  );
}

String fmtDate(DateTime d) {
  return '${d.day}/${d.month}/${d.year}';
}

const List<String> kCampusZones = [
  'S Block • Admin Floor',
  'S Block • Student Floor 1',
  'S Block • Student Floor 2',
  'S Block • Student Floor 3',
  'S Block • Front Lawn & Garden',
  'S Block • Backside Masjid',
  'C Block • Admin Floor',
  'C Block • Classes & Labs Floor 1',
  'C Block • Classes & Labs Floor 2',
  'C Block • Classes & Labs Floor 3',
  'C Block • Cafe (Right by Road)',
  'C Block • Left Sitting Area',
  'Floor Washroom • Male Side',
  'Floor Washroom • Female Side',
];

const List<String> kCategories = [
  'Electronics',
  'Documents',
  'Accessories',
  'Bags',
  'Bottle',
  'Other',
];

final ThemeData appTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: Colors.white,
  colorScheme: ColorScheme.fromSeed(
    seedColor: kNavyMid,
    primary: kNavyMid,
    secondary: kMaroon,
  ),
  appBarTheme: const AppBarTheme(
    centerTitle: true,
    backgroundColor: kNavy,
    foregroundColor: Colors.white,
  ),
);