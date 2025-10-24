import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:info_eventz/pages/home/home_page.dart';
import 'package:info_eventz/pages/login/login_page.dart';
import 'package:info_eventz/pages/splash/splash_page.dart';
import 'package:info_eventz/utils/theme.dart';

class InfoEventzApp extends ConsumerWidget {
  const InfoEventzApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'InfoEventz',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashPage(),
        '/login': (context) => const LoginPage(),
        '/home': (context) => const HomePage(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}