import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/calculator_engine.dart';
import '../../state/calculator_controller.dart';
import 'calc_key.dart';

class CalcKeypad extends StatelessWidget {
  const CalcKeypad({super.key, this.gap = defaultGap});

  static const double defaultGap = 10;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final c = context.read<CalculatorController>();
    final pending = context.select<CalculatorController, String?>(
      (c) => c.pendingOperator,
    );

    void tap(VoidCallback action) {
      HapticFeedback.lightImpact();
      action();
    }

    Widget num(String d) => CalcKey(
      label: d,
      semanticLabel: d,
      kind: KeyKind.number,
      onTap: () => tap(() => c.digit(d)),
    );

    Widget op(String symbol, String spoken) => CalcKey(
      label: symbol,
      semanticLabel: spoken,
      kind: KeyKind.operator,
      active: pending == symbol,
      onTap: () => tap(() => c.operator(symbol)),
    );

    final rows = <List<Widget>>[
      [
        CalcKey(
          label: 'AC',
          semanticLabel: 'Limpar tudo',
          kind: KeyKind.action,
          onTap: () => tap(c.clear),
        ),
        CalcKey(
          label: '⌫',
          icon: Icons.backspace_outlined,
          semanticLabel: 'Apagar',
          kind: KeyKind.action,
          onTap: () => tap(c.backspace),
          onLongPress: () => tap(c.clear),
        ),
        CalcKey(
          label: '%',
          semanticLabel: 'Porcentagem',
          kind: KeyKind.operator,
          onTap: () => tap(c.percent),
        ),
        op(opDiv, 'Dividir'),
      ],
      [num('7'), num('8'), num('9'), op(opMul, 'Multiplicar')],
      [num('4'), num('5'), num('6'), op(opSub, 'Subtrair')],
      [num('1'), num('2'), num('3'), op(opAdd, 'Somar')],
      [
        CalcKey(
          label: '±',
          semanticLabel: 'Mais ou menos',
          kind: KeyKind.number,
          onTap: () => tap(c.toggleSign),
        ),
        num('0'),
        CalcKey(
          label: ',',
          semanticLabel: 'Vírgula',
          kind: KeyKind.number,
          onTap: () => tap(c.decimalPoint),
        ),
        CalcKey(
          label: '=',
          semanticLabel: 'Igual',
          kind: KeyKind.equals,
          onTap: () => tap(c.equals),
        ),
      ],
    ];

    return Column(
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) SizedBox(height: gap),
          Expanded(
            child: Row(
              children: [
                for (var k = 0; k < rows[r].length; k++) ...[
                  if (k > 0) SizedBox(width: gap),
                  Expanded(child: rows[r][k]),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}
