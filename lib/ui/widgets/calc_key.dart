import 'package:flutter/material.dart';

enum KeyKind { number, operator, action, equals }

/// Tecla da calculadora. Ao toque ela encolhe e "morfa" de cantos
/// arredondados para uma pílula — esse é o feedback visual principal.
class CalcKey extends StatefulWidget {
  const CalcKey({
    super.key,
    required this.label,
    required this.semanticLabel,
    required this.kind,
    required this.onTap,
    this.onLongPress,
    this.active = false,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final String semanticLabel;
  final KeyKind kind;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  /// Operador pendente (ex.: acabou de tocar em ×): tecla fica invertida.
  final bool active;

  @override
  State<CalcKey> createState() => _CalcKeyState();
}

class _CalcKeyState extends State<CalcKey> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  (Color bg, Color fg) _colors(ColorScheme s) {
    if (widget.active) return (s.secondary, s.onSecondary);
    switch (widget.kind) {
      case KeyKind.number:
        // Calculada (não usa surfaceContainer*) para ter contraste em
        // qualquer esquema, inclusive cores dinâmicas do Android.
        return (
          Color.alphaBlend(s.onSurface.withValues(alpha: 0.10), s.surface),
          s.onSurface,
        );
      case KeyKind.operator:
        return (s.secondaryContainer, s.onSecondaryContainer);
      case KeyKind.action:
        return (s.tertiaryContainer, s.onTertiaryContainer);
      case KeyKind.equals:
        return (s.primary, s.onPrimary);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = _colors(scheme);
    final isSymbol = widget.kind != KeyKind.number;

    return Semantics(
      button: true,
      label: widget.semanticLabel,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: _down ? 0.95 : 1,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(_down ? 44 : 28),
            ),
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: widget.icon != null
                    ? Icon(widget.icon, color: fg, size: 30)
                    : Text(
                        widget.label,
                        style: TextStyle(
                          color: fg,
                          fontSize: isSymbol ? 30 : 32,
                          fontWeight: isSymbol
                              ? FontWeight.w500
                              : FontWeight.w400,
                          height: 1,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
