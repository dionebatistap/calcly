import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/date_labels.dart';
import '../../models/history_entry.dart';
import '../../state/history_controller.dart';
import 'empty_state.dart';
import 'history_tile.dart';

/// Lista do histórico agrupada por dia. Usada na página e no painel lateral.
class HistoryView extends StatelessWidget {
  const HistoryView({super.key, required this.onSelect});

  final void Function(HistoryEntry entry) onSelect;

  @override
  Widget build(BuildContext context) {
    final history = context.watch<HistoryController>();
    if (history.isEmpty) return const EmptyState();

    final now = DateTime.now();
    final items = <Object>[]; // String (cabeçalho) ou HistoryEntry
    String? last;
    for (final e in history.entries) {
      final label = dayLabel(e.createdAt, now);
      if (label != last) {
        items.add(label);
        last = label;
      }
      items.add(e);
    }

    final scheme = Theme.of(context).colorScheme;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        if (item is String) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
            child: Text(
              item,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }
        final entry = item as HistoryEntry;
        return Dismissible(
          key: ValueKey('h${entry.id}'),
          background: _swipeBackground(scheme, Alignment.centerLeft),
          secondaryBackground: _swipeBackground(scheme, Alignment.centerRight),
          onDismissed: (_) => _remove(context, entry),
          child: HistoryTile(entry: entry, onTap: () => onSelect(entry)),
        );
      },
    );
  }

  Widget _swipeBackground(ColorScheme scheme, Alignment align) => Container(
    color: scheme.errorContainer,
    alignment: align,
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Icon(Icons.delete_outline_rounded, color: scheme.onErrorContainer),
  );

  void _remove(BuildContext context, HistoryEntry entry) {
    final history = context.read<HistoryController>();
    final messenger = ScaffoldMessenger.of(context);
    history.remove(entry);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Conta apagada'),
          action: SnackBarAction(
            label: 'Desfazer',
            onPressed: () => history.restore(entry),
          ),
        ),
      );
  }
}

/// Diálogo de confirmação + limpeza. Retorna depois de agir.
Future<void> confirmClearHistory(BuildContext context) async {
  final history = context.read<HistoryController>();
  if (history.isEmpty) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Limpar histórico?'),
      content: const Text('Todas as contas salvas serão apagadas.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Limpar'),
        ),
      ],
    ),
  );
  if (ok == true) await history.clear();
}
