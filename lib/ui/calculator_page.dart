import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../state/calculator_controller.dart';
import '../state/history_controller.dart';
import 'history_page.dart';
import 'widgets/app_menu.dart';
import 'widgets/calc_display.dart';
import 'widgets/calc_keypad.dart';
import 'widgets/history_view.dart';
import 'widgets/tape.dart';

class CalculatorPage extends StatelessWidget {
  const CalculatorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final wide = box.maxWidth > wideBreakpoint;
            if (!wide) return const _CalculatorPane(wide: false);
            return Row(
              children: [
                const Expanded(flex: 5, child: _CalculatorPane(wide: true)),
                VerticalDivider(
                  width: 1,
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
                const Expanded(flex: 4, child: _HistoryPanel()),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CalculatorPane extends StatelessWidget {
  const _CalculatorPane({required this.wide});

  final bool wide;

  static const double _topBarHeight = 56;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // Altura curta (paisagem no celular): tudo mais compacto, mas
        // as teclas nunca ficam menores que 48dp.
        final short = box.maxHeight < 520;
        final gap = short ? 6.0 : CalcKeypad.defaultGap;
        final showTopBar = !wide;
        final minKeypad = 5 * 48 + 4 * gap;
        final minDisplay = short ? 64.0 : 88.0;
        final padTop = showTopBar ? 0.0 : 8.0;
        const padBottom = 12.0;
        const between = 12.0;
        final needed =
            (showTopBar ? _topBarHeight : 0) +
            padTop +
            minDisplay +
            between +
            minKeypad +
            padBottom;
        final height = box.maxHeight < needed ? needed : box.maxHeight;

        final content = SizedBox(
          height: height,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, padTop, 16, padBottom),
            child: Column(
              children: [
                if (showTopBar)
                  const SizedBox(height: _topBarHeight, child: _TopBar()),
                if (!wide && !short)
                  const Expanded(flex: 3, child: Tape())
                else
                  const Spacer(flex: 1),
                const SizedBox(height: 8),
                CalcDisplay(compact: short),
                const SizedBox(height: between),
                Expanded(
                  flex: short ? 5 : 6,
                  child: CalcKeypad(gap: gap),
                ),
              ],
            ),
          ),
        );

        if (box.maxHeight >= needed) return content;
        return SingleChildScrollView(child: content);
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        const SizedBox(width: 8),
        Text(
          'Calcly',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Histórico',
          icon: const Icon(Icons.history_rounded),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const HistoryPage()),
          ),
        ),
        const AppMenu(),
      ],
    );
  }
}

/// Painel lateral (tablet / paisagem).
class _HistoryPanel extends StatelessWidget {
  const _HistoryPanel();

  @override
  Widget build(BuildContext context) {
    final empty = context.select<HistoryController, bool>((h) => h.isEmpty);
    return Column(
      children: [
        SizedBox(
          height: 56,
          child: Row(
            children: [
              const SizedBox(width: 24),
              Text('Histórico', style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              IconButton(
                tooltip: 'Limpar histórico',
                onPressed: empty ? null : () => confirmClearHistory(context),
                icon: const Icon(Icons.delete_sweep_outlined),
              ),
              const AppMenu(),
              const SizedBox(width: 8),
            ],
          ),
        ),
        Expanded(
          child: HistoryView(
            onSelect: (e) =>
                context.read<CalculatorController>().reuse(e.result),
          ),
        ),
      ],
    );
  }
}
