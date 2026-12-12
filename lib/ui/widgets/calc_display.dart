import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/calculator_engine.dart';
import '../../state/calculator_controller.dart';

/// Duas linhas: expressão (com operadores coloridos) e resultado ao vivo.
/// Toque longo copia o resultado.
class CalcDisplay extends StatelessWidget {
  const CalcDisplay({super.key, this.compact = false});

  final bool compact;

  Future<void> _copy(BuildContext context, CalculatorController c) async {
    if (c.error != null || c.isEmpty) return;
    HapticFeedback.mediumImpact();
    await Clipboard.setData(ClipboardData(text: c.copyText));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Copiado'),
          duration: Duration(milliseconds: 1400),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<CalculatorController>();
    final scheme = Theme.of(context).colorScheme;
    final isError = c.error != null;
    final bigSize = compact ? 44.0 : 64.0;

    final expressionStyle = TextStyle(
      fontSize: compact ? 18 : 22,
      color: scheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final result = isError
        ? Text(
            c.display,
            key: ValueKey('err${c.resultSerial}'),
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: compact ? 20 : 26,
              color: scheme.error,
              fontWeight: FontWeight.w500,
            ),
          )
        : FittedBox(
            key: ValueKey('res${c.resultSerial}'),
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              c.display,
              maxLines: 1,
              style: TextStyle(
                fontSize: bigSize,
                height: 1.1,
                fontWeight: FontWeight.w300,
                color: scheme.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          );

    return Semantics(
      liveRegion: true,
      label: 'Resultado ${c.display}. Toque e segure para copiar.',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPress: () => _copy(context, c),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              height: compact ? 26 : 32,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _ExpressionText(
                    text: c.expression,
                    style: expressionStyle,
                    operatorColor: scheme.primary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.25),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.centerRight,
                children: [...previous, if (current != null) current],
              ),
              child: SizedBox(
                key: ValueKey('wrap${c.resultSerial}${isError ? 'e' : ''}'),
                width: double.infinity,
                child: Align(alignment: Alignment.centerRight, child: result),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExpressionText extends StatelessWidget {
  const _ExpressionText({
    required this.text,
    required this.style,
    required this.operatorColor,
  });

  final String text;
  final TextStyle style;
  final Color operatorColor;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return Text(' ', style: style);
    final parts = text.split(' ');
    final spans = <InlineSpan>[];
    for (var i = 0; i < parts.length; i++) {
      final p = parts[i];
      final isOp = operators.contains(p) || p == '=';
      spans.add(
        TextSpan(
          text: i == 0 ? p : ' $p',
          style: isOp
              ? TextStyle(color: operatorColor, fontWeight: FontWeight.w600)
              : null,
        ),
      );
    }
    return Text.rich(TextSpan(children: spans), style: style, maxLines: 1);
  }
}
