import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/bhaskara_state.dart';
import '../models/bhaskara_step.dart';

// ── Colours (match calculator_button_grid.dart palette) ───────────────────
const _bgButton = Color(0xFF1A1A2E);
const _bgControl = Color(0xFF16213E);
const _bgOperation = Color(0xFF1A1040);
const _accentPurple = Color(0xFF9B59B6);

/// Numeric keypad plus Confirmar, Limpar, and sign-toggle buttons
/// for the Bhaskara coefficient-entry wizard.
class BhaskaraButtonGrid extends StatelessWidget {
  const BhaskaraButtonGrid({super.key});

  static const double _btnSize = 72.0;
  static const double _btnPad = 6.0;

  @override
  Widget build(BuildContext context) {
    final s = context.read<BhaskaraState>();
    final step = context.watch<BhaskaraState>().step;
    final isResult = step == BhaskaraInputStep.result;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Row 1: ⌫  .  ± ─────────────────────────────────────────────
          _row([
            _controlBtn('⌫', onTap: s.backspace, disabled: isResult),
            _controlBtn('.', onTap: s.inputDecimal, disabled: isResult),
            _controlBtn('±', onTap: () => _toggleSign(s), disabled: isResult),
          ]),
          // ── Digit rows ──────────────────────────────────────────────────
          _row(_digits(['7', '8', '9'], s, isResult)),
          _row(_digits(['4', '5', '6'], s, isResult)),
          _row(_digits(['1', '2', '3'], s, isResult)),
          // ── Last row: 0 (wide) + Confirmar ──────────────────────────────
          _row([_digitWide('0', s, isResult), _confirmBtn(s, isResult)]),
          // ── Limpar ──────────────────────────────────────────────────────
          const SizedBox(height: 6),
          _resetBtn(s),
        ],
      ),
    );
  }

  // ── Rows ─────────────────────────────────────────────────────────────────

  Widget _row(List<Widget> children) => SizedBox(
    height: _btnSize + _btnPad * 2,
    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: children),
  );

  // ── Buttons ───────────────────────────────────────────────────────────────

  List<Widget> _digits(List<String> digits, BhaskaraState s, bool disabled) =>
      digits.map((d) => _digitBtn(d, s, disabled)).toList();

  Widget _digitBtn(String d, BhaskaraState s, bool disabled) => _GlassBtn(
    width: _btnSize,
    height: _btnSize,
    padding: _btnPad,
    bgColor: _bgButton,
    borderColor: Colors.white.withValues(alpha: 0.08),
    onTap: disabled ? null : () => s.inputDigit(d),
    child: Text(
      d,
      style: TextStyle(
        color: disabled ? Colors.grey : Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.w400,
      ),
    ),
  );

  Widget _digitWide(String d, BhaskaraState s, bool disabled) => _GlassBtn(
    width: _btnSize * 2 + _btnPad * 2,
    height: _btnSize,
    padding: _btnPad,
    bgColor: _bgButton,
    borderColor: Colors.white.withValues(alpha: 0.08),
    onTap: disabled ? null : () => s.inputDigit(d),
    child: Text(
      d,
      style: TextStyle(
        color: disabled ? Colors.grey : Colors.white,
        fontSize: 22,
      ),
    ),
  );

  Widget _controlBtn(
    String label, {
    required VoidCallback onTap,
    bool disabled = false,
  }) => _GlassBtn(
    width: _btnSize,
    height: _btnSize,
    padding: _btnPad,
    bgColor: _bgControl,
    borderColor: Colors.white.withValues(alpha: 0.08),
    onTap: disabled ? null : onTap,
    child: Text(
      label,
      style: TextStyle(
        color: disabled ? Colors.grey : Colors.grey[300]!,
        fontSize: 22,
      ),
    ),
  );

  Widget _confirmBtn(BhaskaraState s, bool isResult) => _GradientBtn(
    size: _btnSize,
    padding: _btnPad,
    gradient: LinearGradient(
      colors: isResult
          ? [Colors.grey.shade700, Colors.grey.shade800]
          : [const Color(0xFF9B59B6), const Color(0xFF6C3483)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    onTap: isResult ? null : s.confirm,
    child: Text(
      '✓',
      style: TextStyle(
        color: isResult ? Colors.grey : Colors.white,
        fontSize: 26,
        fontWeight: FontWeight.w500,
      ),
    ),
  );

  Widget _resetBtn(BhaskaraState s) => SizedBox(
    width: double.infinity,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: _btnPad),
      child: _GlassBtn(
        width: double.infinity,
        height: _btnSize * 0.7,
        padding: _btnPad,
        bgColor: _bgOperation,
        borderColor: _accentPurple.withValues(alpha: 0.35),
        onTap: s.reset,
        child: const Text(
          '↺  Limpar',
          style: TextStyle(
            color: _accentPurple,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ),
  );

  void _toggleSign(BhaskaraState s) {
    final v = double.tryParse(s.displayValue);
    if (v == null) return;
    s.inputRaw((-v).toString());
  }
}

// ── Reusable animated glass button ────────────────────────────────────────────

class _GlassBtn extends StatefulWidget {
  final double width;
  final double height;
  final double padding;
  final Color bgColor;
  final Color borderColor;
  final VoidCallback? onTap;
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

  Future<void> _onTapDown(TapDownDetails _) async {
    if (widget.onTap != null) await _ctrl.forward();
  }

  void _onTapUp(TapUpDetails _) {
    if (widget.onTap == null) return;
    _ctrl.reverse();
    widget.onTap!();
  }

  void _onTapCancel() => _ctrl.reverse();

  @override
  Widget build(BuildContext context) {
    final w = widget.width;
    final isFixed = w != double.infinity;
    return Padding(
      padding: EdgeInsets.all(widget.padding),
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: ScaleTransition(
          scale: _scale,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              isFixed ? w - widget.padding : 12,
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                width: w == double.infinity ? null : w,
                height: widget.height,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.bgColor.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(
                    isFixed ? w - widget.padding : 12,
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

// ── Gradient confirm button ────────────────────────────────────────────────────

class _GradientBtn extends StatefulWidget {
  final double size;
  final double padding;
  final LinearGradient gradient;
  final VoidCallback? onTap;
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

  Future<void> _onTapDown(TapDownDetails _) async {
    if (widget.onTap != null) await _ctrl.forward();
  }

  void _onTapUp(TapUpDetails _) {
    if (widget.onTap == null) return;
    _ctrl.reverse();
    widget.onTap!();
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
                  color: const Color(0xFF9B59B6).withValues(alpha: 0.35),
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
