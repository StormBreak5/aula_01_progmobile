# Quickstart: Simple Extensible Calculator

**Feature**: 001-extensible-calculator
**Date**: 2026-02-20

## Prerequisites

- Flutter SDK installed and on `PATH` (`flutter --version` should show 3.x+)
- Dart SDK ^3.11.0 (bundled with Flutter)
- A connected device or emulator (`flutter devices`)

## Run the App

```powershell
# From the repository root:
flutter pub get
flutter run
```

## Run Tests

```powershell
# Unit + widget tests:
flutter test

# With coverage:
flutter test --coverage
```

## Add a New Operation (Zero View Changes)

1. Create a new file in `lib/calculator/operations/` implementing `CalculatorOperation`:

   ```dart
   // lib/calculator/operations/cube_operation.dart
   final class CubeOperation implements CalculatorOperation {
     @override
     String get symbol => 'x³';
     @override
     String get label => 'Cube';
     @override
     bool get isUnary => true;
     @override
     double execute({required double a, double? b}) => a * a * a;
   }
   ```

2. Register it in `main.dart` (or the startup registry file):

   ```dart
   registry.register(CubeOperation());
   ```

3. Hot-restart the app — the `x³` button appears automatically. No view files were changed.

## Project Structure

```text
lib/
├── calculator/
│   ├── models/
│   │   ├── calculator_operation.dart   # Abstract contract
│   │   ├── calculator_state.dart       # ChangeNotifier state
│   │   └── calculator_exception.dart  # Domain exception
│   ├── operations/                     # One file per operation
│   │   ├── add_operation.dart
│   │   ├── subtract_operation.dart
│   │   ├── multiply_operation.dart
│   │   ├── divide_operation.dart
│   │   ├── percent_operation.dart
│   │   ├── negate_operation.dart
│   │   └── square_root_operation.dart
│   ├── registry/
│   │   └── calculator_operation_registry.dart
│   └── widgets/                        # View layer
│       ├── calculator_screen.dart
│       ├── calculator_display.dart
│       └── calculator_button_grid.dart
├── main.dart                           # App entry + registry setup
test/
├── calculator/
│   ├── models/
│   ├── operations/
│   └── widgets/
```

## Linting

```powershell
dart format lib/ test/
flutter analyze
```

Both MUST pass with zero errors before committing.
