import 'package:flutter/material.dart';
import 'package:book_n_go/core/router/app_router.dart';
import 'package:book_n_go/core/theme/app_theme.dart';
import 'package:book_n_go/core/constants/app_strings.dart';

class BookNGoApp extends StatelessWidget {
  const BookNGoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
