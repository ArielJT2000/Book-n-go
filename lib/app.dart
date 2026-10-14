import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:book_n_go/core/router/app_router.dart';
import 'package:book_n_go/core/theme/appearance_controller.dart';
import 'package:book_n_go/core/theme/app_theme.dart';
import 'package:book_n_go/core/constants/app_strings.dart';

class BookNGoApp extends StatelessWidget {
  const BookNGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppearanceController.instance,
      builder: (context, _) {
        final dark = AppearanceController.instance.isDark;
        return MaterialApp.router(
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.current,
          routerConfig: appRouter,
          builder: (context, child) {
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}
