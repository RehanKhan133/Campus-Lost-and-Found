import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'models/item_model.dart';
import 'screens/login_screens.dart';
import 'screens/dashboard_screen.dart';
import 'screens/add_item_screen.dart';
import 'screens/details_screen.dart';
import 'screens/edit_item_screen.dart';
import 'screens/about_screen.dart';

void main() {
  runApp(const DhamtorfinderApp());
}

class DhamtorfinderApp extends StatelessWidget {
  const DhamtorfinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dhamtor Finder',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      initialRoute: '/login',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/login':
            return MaterialPageRoute(builder: (_) => const LoginScreen());
          case '/home':
            return MaterialPageRoute(builder: (_) => const MainDashboardScreen());
          case '/add':
            return MaterialPageRoute(builder: (_) => const AddItemScreen());
          case '/details':
            final item = settings.arguments as ItemModel;
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => ItemDetailsScreen(item: item),
            );
          case '/edit':
            final item = settings.arguments as ItemModel;
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => EditItemScreen(item: item),
            );
          case '/about':
            return MaterialPageRoute(builder: (_) => const AboutScreen());
          default:
            return MaterialPageRoute(builder: (_) => const LoginScreen());
        }
      },
    );
  }
}