import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'calculator_display.dart';
import 'calculator_button_grid.dart';

/// Root screen composing [CalculatorDisplay] and [CalculatorButtonGrid].
class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Make the status bar icons light on the dark background
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0D0D1A), // near-black blue
              Color(0xFF120D22), // deep purple-black
              Color(0xFF0A0A14), // near-black
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: const [
              Expanded(child: CalculatorDisplay()),
              CalculatorButtonGrid(),
            ],
          ),
        ),
      ),
    );
  }
}
