import 'package:flutter/foundation.dart';

import '../core/calculator_engine.dart';
import 'history_controller.dart';

class CalculatorController extends ChangeNotifier {
  CalculatorController(this._history);

  final HistoryController _history;
  final CalculatorEngine _engine = CalculatorEngine();

  /// Muda a cada `=` válido; a UI usa para animar só a troca de resultado.
  int resultSerial = 0;

  String get display => _engine.display;
  String get expression => _engine.expression;
  String? get error => _engine.error;
  String? get pendingOperator => _engine.pendingOperator;
  bool get isEmpty => _engine.isEmpty;
  String get copyText => _engine.copyText;

  void digit(String d) => _run(() => _engine.digit(d));
  void decimalPoint() => _run(_engine.decimalPoint);
  void operator(String op) => _run(() => _engine.operator(op));
  void toggleSign() => _run(_engine.toggleSign);
  void percent() => _run(_engine.percent);
  void backspace() => _run(_engine.backspace);
  void clear() => _run(_engine.clear);

  void equals() {
    final rec = _engine.equals();
    if (rec != null) {
      resultSerial++;
      _history.add(rec.expression, rec.result);
    } else if (_engine.error != null) {
      resultSerial++;
    }
    notifyListeners();
  }

  /// Traz um resultado do histórico de volta para a calculadora.
  bool reuse(String shownResult) {
    final ok = _engine.load(shownResult);
    if (ok) notifyListeners();
    return ok;
  }

  void _run(VoidCallback action) {
    action();
    notifyListeners();
  }
}
