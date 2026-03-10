import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'calculator/models/calculator_state.dart';
import 'calculator/registry/calculator_operation_registry.dart';
import 'calculator/widgets/calculator_screen.dart';

// ── Built-in operations ────────────────────────────────────────────────────
import 'calculator/operations/add_operation.dart';
import 'calculator/operations/subtract_operation.dart';
import 'calculator/operations/multiply_operation.dart';
import 'calculator/operations/divide_operation.dart';
import 'calculator/operations/percent_operation.dart';
import 'calculator/operations/negate_operation.dart';
import 'calculator/operations/square_root_operation.dart';

// ── Extension example (US3 demo) ───────────────────────────────────────────
// To add a new operation: create a class (like below) + one register() line.
// Zero view changes required.
import 'calculator/operations/cube_operation.dart';

/// Creates the fully-configured app widget (with providers) for use by both
/// [main] and widget tests.
Widget buildApp() {
  final registry = CalculatorOperationRegistry()
    // Binary operations (registration order = button order)
    ..register(AddOperation())
    ..register(SubtractOperation())
    ..register(MultiplyOperation())
    ..register(DivideOperation())
    // Unary operations
    ..register(PercentOperation())
    ..register(NegateOperation())
    ..register(SquareRootOperation())
    // Extension demo (US3) — remove or keep as desired
    ..register(CubeOperation());

  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: registry),
      ChangeNotifierProvider(create: (_) => CalculatorState()),
    ],
    child: const CalculatorApp(),
  );
}

void main() {
  runApp(buildApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black),
      home: const CalculatorScreen(),
    );
  }
}
