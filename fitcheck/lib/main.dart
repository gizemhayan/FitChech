import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fitcheck/presentation/pages/splash_screen.dart';
import 'package:fitcheck/presentation/pages/login_page.dart';
import 'package:fitcheck/presentation/pages/main_navigation_page.dart';
import 'package:fitcheck/presentation/pages/add_clothing_page.dart';
import 'package:fitcheck/data/database/app_database.dart';
import 'package:fitcheck/data/services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Veritabanını başlat (ilk kez çalışırsa örnek veriler otomatik eklenir)
  await AppDatabase.instance.database;
  
  // Test için logout yap (giriş ekranını görmek için) - ihtiyaç olduğunda aktif et
  // await AuthService().logout();
  
  runApp(const ProviderScope(child: MainApp()));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FitCheck',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      home: const AuthCheck(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/home': (context) => const MainNavigationPage(),
        '/add-clothing': (context) => const AddClothingPage(),
      },
    );
  }
}

/// Kullanıcı oturum kontrolü
class AuthCheck extends StatelessWidget {
  const AuthCheck({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: AuthService().isLoggedIn(),
      builder: (context, snapshot) {
        // Yüklenirken de login sayfasını göster
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoginPage();
        }

        if (snapshot.hasData && snapshot.data == true) {
          return const MainNavigationPage();
        }

        return const LoginPage();
      },
    );
  }
}
