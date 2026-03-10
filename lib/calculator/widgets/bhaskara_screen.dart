import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/bhaskara_state.dart';
import 'bhaskara_display.dart';
import 'bhaskara_button_grid.dart';

/// Full-page Bhaskara (quadratic formula) calculator.
///
/// Push onto the navigator from the main calculator screen:
/// ```dart
/// Navigator.push(
///   context,
///   MaterialPageRoute(builder: (_) => const BhaskaraScreen()),
/// );
/// ```
///
/// This widget creates its own scoped [BhaskaraState] via
/// [ChangeNotifierProvider], so it does not pollute the root provider tree.
class BhaskaraScreen extends StatelessWidget {
  const BhaskaraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => BhaskaraState(),
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          title: const Text(
            'Bhaskara',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w300,
              letterSpacing: 1.5,
            ),
          ),
          centerTitle: true,
          leading: const BackButton(color: Colors.white),
          elevation: 0,
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: const BhaskaraDisplay(),
                ),
              ),
              const BhaskaraButtonGrid(),
            ],
          ),
        ),
      ),
    );
  }
}
