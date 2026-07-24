import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intelligent_mobile_based_reminder_system/controllers/app_controller.dart';
import 'package:intelligent_mobile_based_reminder_system/screens/auth_screen.dart';
import 'package:intelligent_mobile_based_reminder_system/screens/main_shell.dart';
import 'package:intelligent_mobile_based_reminder_system/screens/onboarding_screen.dart';
import 'package:intelligent_mobile_based_reminder_system/screens/splash_screen.dart';
import 'package:intelligent_mobile_based_reminder_system/services/local_store.dart';
import 'package:intelligent_mobile_based_reminder_system/services/notification_service.dart';
import 'package:intelligent_mobile_based_reminder_system/theme/app_palette.dart';

class ReminderAppBootstrap extends StatefulWidget {
  const ReminderAppBootstrap({super.key});

  @override
  State<ReminderAppBootstrap> createState() => _ReminderAppBootstrapState();
}

class _ReminderAppBootstrapState extends State<ReminderAppBootstrap> {
  late final AppController _controller;
  late final Future<void> _startup;

  @override
  void initState() {
    super.initState();
    _controller = AppController(
      store: AppLocalStore(),
      notifications: NotificationService(),
    );
    _startup = _bootstrap();
  }

  Future<void> _bootstrap() async {
    await Future.wait<void>([
      _controller.initialize(),
      Future<void>.delayed(const Duration(milliseconds: 1800)),
    ]);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Minuto',
      theme: _buildTheme(),
      home: FutureBuilder<void>(
        future: _startup,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SplashScreen();
          }

          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              if (!_controller.onboardingCompleted) {
                return OnboardingScreen(
                  onContinue: _controller.completeOnboarding,
                );
              }

              if (!_controller.isAuthenticated) {
                return AuthScreen(controller: _controller);
              }

              return MainShell(controller: _controller);
            },
          );
        },
      ),
    );
  }

  ThemeData _buildTheme() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppPalette.primary,
      onPrimary: AppPalette.textDark,
      secondary: AppPalette.accent,
      onSecondary: AppPalette.textDark,
      error: AppPalette.danger,
      onError: AppPalette.textDark,
      surface: AppPalette.surface,
      onSurface: AppPalette.textLight,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppPalette.background,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: AppPalette.textLight,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppPalette.textLight,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppPalette.textLight,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppPalette.textLight,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          color: AppPalette.textMuted,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: AppPalette.textMuted,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppPalette.textLight,
        centerTitle: false,
      ),
      cardTheme: CardTheme(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: AppPalette.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppPalette.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppPalette.surfaceSoft,
        labelStyle: const TextStyle(color: AppPalette.textMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppPalette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: AppPalette.primary, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppPalette.primary,
          foregroundColor: AppPalette.textDark,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppPalette.textLight,
          side: const BorderSide(color: AppPalette.border),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppPalette.surface,
        selectedColor: AppPalette.primary,
        disabledColor: AppPalette.surfaceSoft,
        secondarySelectedColor: AppPalette.primary,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        labelStyle: const TextStyle(
          color: AppPalette.textMuted,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          color: AppPalette.textDark,
          fontWeight: FontWeight.w700,
        ),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppPalette.border),
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppPalette.backgroundAlt,
        indicatorColor: AppPalette.primary,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
          (states) => TextStyle(
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? AppPalette.textDark
                : AppPalette.textMuted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppPalette.textDark
                : AppPalette.textMuted,
          ),
        ),
      ),
    );
  }
}
