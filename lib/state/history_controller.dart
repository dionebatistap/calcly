import 'package:flutter/foundation.dart';

import '../data/history_repository.dart';
import '../models/history_entry.dart';

class HistoryController extends ChangeNotifier {
  HistoryController(this._repo);

  final HistoryRepository _repo;
  List<HistoryEntry> _entries = const [];

  /// Mais recentes primeiro.
  List<HistoryEntry> get entries => _entries;
  bool get isEmpty => _entries.isEmpty;

  Future<void> load() async {
    try {
      _entries = await _repo.list();
    } catch (e) {
      debugPrint('Falha ao carregar histórico: $e');
    }
    notifyListeners();
  }

  Future<void> add(String expression, String result) async {
    try {
      final saved = await _repo.insert(
        HistoryEntry(
          expression: expression,
          result: result,
          createdAt: DateTime.now(),
        ),
      );
      _entries = [saved, ..._entries];
      if (_entries.length > _repo.maxEntries) {
        _entries = _entries.sublist(0, _repo.maxEntries);
      }
    } catch (e) {
      debugPrint('Falha ao salvar histórico: $e');
    }
    notifyListeners();
  }

  Future<void> remove(HistoryEntry entry) async {
    _entries = _entries.where((e) => e.id != entry.id).toList();
    notifyListeners();
    try {
      if (entry.id != null) await _repo.delete(entry.id!);
    } catch (e) {
      debugPrint('Falha ao apagar: $e');
    }
  }

  /// Desfazer: reinsere mantendo a data original.
  Future<void> restore(HistoryEntry entry) async {
    try {
      await _repo.insert(entry);
      _entries = await _repo.list();
    } catch (e) {
      debugPrint('Falha ao restaurar: $e');
    }
    notifyListeners();
  }

  Future<void> clear() async {
    _entries = const [];
    notifyListeners();
    try {
      await _repo.clear();
    } catch (e) {
      debugPrint('Falha ao limpar: $e');
    }
  }
}
