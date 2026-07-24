import 'package:flutter/material.dart';
import 'package:intelligent_mobile_based_reminder_system/theme/app_palette.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              CircleAvatar(
                radius: 36,
                backgroundColor: AppPalette.card,
                child: Icon(
                  Icons.notifications_none_rounded,
                  size: 34,
                  color: AppPalette.textDark,
                ),
              ),
              SizedBox(height: 20),
              Text(
                'Minuto',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppPalette.textLight,
                  height: 1.18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
