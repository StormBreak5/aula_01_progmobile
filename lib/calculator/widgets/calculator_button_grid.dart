import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/calculator_state.dart';
import '../registry/calculator_operation_registry.dart';
import '../models/calculator_operation.dart';
import 'bhaskara_screen.dart';

// ── Colour palette ─────────────────────────────────────────────────────────
const _bgButton = Color(0xFF1A1A2E); // digit buttons
const _bgControl = Color(0xFF16213E); // C / ⌫ / . buttons
const _bgOperation = Color(0xFF1A1040); // operation buttons base
const _accentPurple = Color(0xFF9B59B6); // operation accent

/// Auto-builds operation buttons from the [CalculatorOperationRegistry] plus
/// the fixed digit/control buttons. Zero view changes are needed when adding
/// a new operation — it appears automatically here.
class CalculatorButtonGrid extends StatelessWidget {
  const CalculatorButtonGrid({super.key});

  static const double _btnSize = 72.0;
  static const double _btnPad = 6.0;

  @override
  Widget build(BuildContext context) {
    final registry = context.watch<CalculatorOperationRegistry>();
    final state = context.read<CalculatorState>();

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Operation buttons (auto-generated from registry) ──────────────
          _operationRow(registry.operations, state),
          const SizedBox(height: 4),
          // ── Row 1: C  ⌫  .  Bx ─────────────────────────────────────────
          _fixedRow([
            _controlBtn('C', onTap: state.clear),
            _controlBtn('⌫', onTap: state.backspace),
            _controlBtn('.', onTap: state.inputDecimal),
            _controlBtn(
              'Bx',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BhaskaraScreen()),
              ),
            ),
          ]),
          // ── Digit rows ────────────────────────────────────────────────────
          _fixedRow(_digitBtns(['7', '8', '9'], state)),
          _fixedRow(_digitBtns(['4', '5', '6'], state)),
          _fixedRow(_digitBtns(['1', '2', '3'], state)),
          // ── Last row: 0 (wide)  = ─────────────────────────────────────────
          _fixedRow([_digitBtnWide('0', state), _equalsBtn(state)]),
        ],
      ),
    );
  }

  // ── Rows ─────────────────────────────────────────────────────────────────

  Widget _operationRow(List<CalculatorOperation> ops, CalculatorState state) {
    return SizedBox(
      height: _btnSize + _btnPad * 2,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: ops.map((op) {
            return _operationBtn(
              op.symbol,
              onTap: () => op.isUnary
                  ? state.applyUnaryOperation(op)
                  : state.applyBinaryOperation(op),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _fixedRow(List<Widget> children) {
    return SizedBox(
      height: _btnSize + _btnPad * 2,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: children,
      ),
    );
  }

  List<Widget> _digitBtns(List<String> digits, CalculatorState state) =>
      digits.map((d) => _digitBtn(d, state)).toList();

  // ── Buttons ───────────────────────────────────────────────────────────────

  Widget _digitBtn(String d, CalculatorState state) {
    return _glassBtn(
      label: d,
      bgColor: _bgButton,
      textColor: Colors.white,
      onTap: () => state.inputDigit(d),
    );
  }

  Widget _digitBtnWide(String d, CalculatorState state) {
    return _glassBtn(
      label: d,
      width: _btnSize * 2 + _btnPad * 2,
      bgColor: _bgButton,
      textColor: Colors.white,
      onTap: () => state.inputDigit(d),
    );
  }

  Widget _controlBtn(String label, {required VoidCallback onTap}) {
    return _glassBtn(
      label: label,
      bgColor: _bgControl,
      textColor: Colors.grey[300]!,
      onTap: onTap,
    );
  }

  Widget _operationBtn(String label, {required VoidCallback onTap}) {
    return _glassBtn(
      label: label,
      bgColor: _bgOperation,
      textColor: _accentPurple,
      borderColor: _accentPurple.withValues(alpha: 0.35),
      onTap: onTap,
    );
  }

  Widget _equalsBtn(CalculatorState state) {
    return _GradientBtn(
      size: _btnSize,
      padding: _btnPad,
      gradient: const LinearGradient(
        colors: [Color(0xFFFF9F0A), Color(0xFFFF6B00)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      onTap: state.computeResult,
      child: const Text(
        '=',
        style: TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _glassBtn({
    required String label,
    double? width,
    required Color bgColor,
    required Color textColor,
    Color? borderColor,
    required VoidCallback onTap,
  }) {
    return _GlassBtn(
      width: width ?? _btnSize,
      height: _btnSize,
      padding: _btnPad,
      bgColor: bgColor,
      borderColor: borderColor ?? Colors.white.withValues(alpha: 0.08),
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 22,
          fontWeight: FontWeight.w400,
        ),
      ),
    );
  }
}

// ── Reusable animated glass button ───────────────────────────────────────────

class _GlassBtn extends StatefulWidget {
  final double width;
  final double height;
  final double padding;
  final Color bgColor;
  final Color borderColor;
  final VoidCallback onTap;
  final Widget child;

  const _GlassBtn({
    required this.width,
    required this.height,
    required this.padding,
    required this.bgColor,
    required this.borderColor,
    required this.onTap,
    required this.child,
  });

  @override
  State<_GlassBtn> createState() => _GlassBtnState();
}

class _GlassBtnState extends State<_GlassBtn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      reverseDuration: const Duration(milliseconds: 160),
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: 0.91,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _onTapDown(TapDownDetails _) => _ctrl.forward();
  void _onTapUp(TapUpDetails _) {
    _ctrl.reverse();
    widget.onTap();
  }

  void _onTapCancel() => _ctrl.reverse();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(widget.padding),
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: ScaleTransition(
          scale: _scale,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(widget.width - widget.padding),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                width: widget.width,
                height: widget.height,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.bgColor.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(
                    widget.width - widget.padding,
                  ),
                  border: Border.all(color: widget.borderColor, width: 1.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.35),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Gradient equals button ────────────────────────────────────────────────────

class _GradientBtn extends StatefulWidget {
  final double size;
  final double padding;
  final LinearGradient gradient;
  final VoidCallback onTap;
  final Widget child;

  const _GradientBtn({
    required this.size,
    required this.padding,
    required this.gradient,
    required this.onTap,
    required this.child,
  });

  @override
  State<_GradientBtn> createState() => _GradientBtnState();
}

class _GradientBtnState extends State<_GradientBtn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      reverseDuration: const Duration(milliseconds: 160),
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: 0.91,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _onTapDown(TapDownDetails _) => _ctrl.forward();
  void _onTapUp(TapUpDetails _) {
    _ctrl.reverse();
    widget.onTap();
  }

  void _onTapCancel() => _ctrl.reverse();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(widget.padding),
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: ScaleTransition(
          scale: _scale,
          child: Container(
            width: widget.size,
            height: widget.size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: widget.gradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF9F0A).withValues(alpha: 0.45),
                  blurRadius: 20,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
