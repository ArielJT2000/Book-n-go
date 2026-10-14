import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:book_n_go/app.dart';
import 'package:book_n_go/core/theme/appearance_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es', null);
  await AppearanceController.instance.load();
  try {
    await Firebase.initializeApp();
  } catch (error, stack) {
    debugPrint('Firebase no quedó listo: $error\n$stack');
  }
  runApp(const BookNGoApp());
}
