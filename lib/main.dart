import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:book_n_go/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es', null);
  runApp(const BookNGoApp());
}
