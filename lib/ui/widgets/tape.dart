import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/calculator_controller.dart';
import '../../state/history_controller.dart';

/// A "fita": últimas contas aparecem esmaecidas acima do display.
/// Toque reaproveita o resultado; rolar para cima mostra mais.
class Tape extends StatelessWidget {
  const Tape({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryController>();
    final scheme = Theme.of(context).colorScheme;
    final entries = history.entries.take(30).toList();
    if (entries.isEmpty) return const SizedBox.shrink();

    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.transparent, Colors.black, Colors.black],
        stops: [0, 0.45, 1],
      ).createShader(rect),
      child: ListView.builder(
        reverse: true,
        padding: EdgeInsets.zero,
        itemCount: entries.length,
        itemBuilder: (context, i) {
          final e = entries[i];
          return Semantics(
            button: true,
            label:
                '${e.expression} é igual a ${e.result}. '
                'Toque para usar o resultado.',
            excludeSemantics: true,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.read<CalculatorController>().reuse(e.result),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${e.expression}  ',
                            style: TextStyle(
                              fontSize: 15,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          TextSpan(
                            text: e.result,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color: scheme.onSurface.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
