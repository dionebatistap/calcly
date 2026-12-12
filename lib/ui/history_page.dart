import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/calculator_controller.dart';
import '../state/history_controller.dart';
import 'widgets/history_view.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final empty = context.select<HistoryController, bool>((h) => h.isEmpty);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Histórico'),
        backgroundColor: Colors.transparent,
        actions: [
          IconButton(
            tooltip: 'Limpar histórico',
            onPressed: empty ? null : () => confirmClearHistory(context),
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: HistoryView(
          onSelect: (entry) {
            context.read<CalculatorController>().reuse(entry.result);
            Navigator.pop(context);
          },
        ),
      ),
    );
  }
}
