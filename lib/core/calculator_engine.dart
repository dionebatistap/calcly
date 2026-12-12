import 'package:decimal/decimal.dart';
import 'package:rational/rational.dart';

import 'number_format.dart';

/// Motor da calculadora: lógica pura, sem Flutter.
///
/// O estado é uma lista de tokens: números (`"125"`, `"-3.5"`, `"10%"`)
/// alternados com operadores (`+ − × ÷`). A aritmética é feita em
/// racionais, então `0,1 + 0,2` dá exatamente `0,3`.

const String opAdd = '+';
const String opSub = minusSign;
const String opMul = '×';
const String opDiv = '÷';
const List<String> operators = [opAdd, opSub, opMul, opDiv];

const String divByZeroMessage = 'Não é possível dividir por zero';

/// Conta concluída, pronta para ir ao histórico.
class CalcRecord {
  const CalcRecord(this.expression, this.result);
  final String expression;
  final String result;
}

class _DivByZero implements Exception {}

class CalculatorEngine {
  static const int maxDigits = 15;

  final List<String> _t = [];
  bool _evaluated = false;
  String? _error;
  String _lastExpression = '';

  // ---------------------------------------------------------------- leitura

  String? get error => _error;
  bool get isEvaluated => _evaluated;
  bool get isEmpty => _t.isEmpty;

  /// Operador aguardando o próximo número (para destacar a tecla).
  String? get pendingOperator =>
      _error == null && !_evaluated && _t.isNotEmpty && _isOperator(_t.last)
      ? _t.last
      : null;

  /// Linha pequena (expressão).
  String get expression {
    if (_error != null || _evaluated) {
      return _evaluated ? '$_lastExpression =' : _expressionText(_t);
    }
    if (_t.isEmpty) return '';
    if (_t.length == 1 && !_t.first.endsWith('%')) return '';
    return _expressionText(_t);
  }

  /// Linha grande (resultado ao vivo ou número em digitação).
  String get display {
    if (_error != null) return _error!;
    if (_t.isEmpty) return '0';
    if (_evaluated) return formatDecimal(Decimal.parse(_t.first));
    if (_t.length == 1 && !_t.first.endsWith('%')) {
      return _formatToken(_t.first);
    }
    try {
      final v = _evaluate(_trimmed(_t));
      return v == null ? _formatToken(_t.first) : formatDecimal(_toDecimal(v));
    } on _DivByZero {
      return '';
    }
  }

  /// Número corrente (para copiar). Retorna o que está no display.
  String get copyText => display;

  // --------------------------------------------------------------- entrada

  void digit(String d) {
    assert(d.length == 1 && '0123456789'.contains(d));
    if (_error != null) clear();
    if (_evaluated) {
      _t
        ..clear()
        ..add(d);
      _evaluated = false;
      return;
    }
    if (_t.isEmpty || _isOperator(_t.last)) {
      _t.add(d);
      return;
    }
    final cur = _t.last;
    if (cur.endsWith('%')) return;
    if (_digitCount(cur) >= maxDigits) return;
    if (cur == '0') {
      _t[_t.length - 1] = d;
    } else if (cur == '-0') {
      _t[_t.length - 1] = '-$d';
    } else {
      _t[_t.length - 1] = '$cur$d';
    }
  }

  void decimalPoint() {
    if (_error != null) clear();
    if (_evaluated) {
      _t
        ..clear()
        ..add('0.');
      _evaluated = false;
      return;
    }
    if (_t.isEmpty || _isOperator(_t.last)) {
      _t.add('0.');
      return;
    }
    final cur = _t.last;
    if (cur.endsWith('%') || cur.contains('.')) return;
    if (cur == '-') {
      _t[_t.length - 1] = '-0.';
      return;
    }
    if (_digitCount(cur) >= maxDigits) return;
    _t[_t.length - 1] = '$cur.';
  }

  void operator(String op) {
    assert(operators.contains(op));
    if (_error != null) return;
    if (_t.isEmpty) {
      // Só o menos pode abrir uma expressão (número negativo).
      if (op == opSub) {
        _t.add('-');
      }
      return;
    }
    if (_evaluated) _evaluated = false;
    // Número negativo incompleto ("-" ou "5 × -"): descarta o sinal.
    if (_t.last == '-') {
      _t.removeLast();
      if (_t.isEmpty) return;
    }
    if (_isOperator(_t.last)) {
      _t[_t.length - 1] = op;
    } else {
      _t.add(op);
    }
  }

  void toggleSign() {
    if (_error != null) return;
    if (_t.isEmpty || _isOperator(_t.last)) {
      _t.add('-');
      _evaluated = false;
      return;
    }
    _evaluated = false;
    final cur = _t.last;
    if (cur == '-') {
      _t.removeLast();
      return;
    }
    _t[_t.length - 1] = cur.startsWith('-') ? cur.substring(1) : '-$cur';
  }

  void percent() {
    if (_error != null || _t.isEmpty) return;
    final cur = _t.last;
    if (_isOperator(cur) || cur == '-' || cur.endsWith('%')) return;
    _evaluated = false;
    _t[_t.length - 1] = '$cur%';
  }

  void backspace() {
    if (_error != null) {
      clear();
      return;
    }
    if (_t.isEmpty) return;
    if (_evaluated) {
      _evaluated = false;
    }
    final cur = _t.last;
    if (_isOperator(cur)) {
      _t.removeLast();
      return;
    }
    final next = cur.substring(0, cur.length - 1);
    if (next.isEmpty || next == '-') {
      _t.removeLast();
    } else {
      _t[_t.length - 1] = next;
    }
  }

  void clear() {
    _t.clear();
    _evaluated = false;
    _error = null;
    _lastExpression = '';
  }

  /// Coloca um número já formatado (pt-BR) como número corrente.
  /// Usado ao tocar num item do histórico. Retorna `false` se inválido.
  bool load(String shown) {
    final plain = plainFromDisplay(shown);
    if (plain == null) return false;
    if (_error != null) clear();
    if (_evaluated || _t.isEmpty || _isOperator(_t.last)) {
      if (_evaluated) {
        _t.clear();
        _evaluated = false;
      }
      _t.add(plain);
    } else {
      _t[_t.length - 1] = plain;
    }
    return true;
  }

  /// Calcula. Retorna o registro para o histórico, ou `null` se não há
  /// nada novo a registrar (já calculado, expressão incompleta, erro).
  CalcRecord? equals() {
    if (_error != null || _evaluated || _t.isEmpty) return null;
    final toks = _trimmed(_t);
    if (toks.isEmpty) return null;
    if (toks.length == 1 && !toks.first.endsWith('%')) return null;
    final Rational? value;
    try {
      value = _evaluate(toks);
    } on _DivByZero {
      _lastExpression = _expressionText(toks);
      _error = divByZeroMessage;
      return null;
    }
    if (value == null) return null;
    final dec = _toDecimal(value);
    final exprText = _expressionText(toks);
    final resultText = formatDecimal(dec);
    _lastExpression = exprText;
    _t
      ..clear()
      ..add(dec.toString());
    _evaluated = true;
    return CalcRecord(exprText, resultText);
  }

  // ---------------------------------------------------------------- privado

  bool _isOperator(String s) => operators.contains(s);

  int _digitCount(String s) => s.replaceAll(RegExp(r'[^0-9]'), '').length;

  /// Remove operador final e sinal solto, que ainda não são calculáveis.
  List<String> _trimmed(List<String> t) {
    final r = List<String>.of(t);
    while (r.isNotEmpty && (_isOperator(r.last) || r.last == '-')) {
      r.removeLast();
    }
    return r;
  }

  String _formatToken(String tok) => tok == '-' ? minusSign : formatEntry(tok);

  String _expressionText(List<String> toks) =>
      toks.map((e) => _isOperator(e) ? e : _formatToken(e)).join(' ');

  Rational _num(String tok) {
    var s = tok.endsWith('%') ? tok.substring(0, tok.length - 1) : tok;
    if (s.endsWith('.')) s = s.substring(0, s.length - 1);
    return Rational.parse(s);
  }

  /// Avalia respeitando precedência. `null` se não houver o que calcular.
  Rational? _evaluate(List<String> toks) {
    if (toks.isEmpty) return null;
    final nums = <Rational>[];
    final ops = <String>[];
    for (var i = 0; i < toks.length; i++) {
      if (i.isOdd) {
        ops.add(toks[i]);
        continue;
      }
      final tok = toks[i];
      var v = _num(tok);
      if (tok.endsWith('%')) {
        final hundred = Rational.fromInt(100);
        if (i > 0 && (toks[i - 1] == opAdd || toks[i - 1] == opSub)) {
          // 200 + 10% = 200 + (10% de 200)
          final left = _evaluate(toks.sublist(0, i - 1))!;
          v = left * v / hundred;
        } else {
          v = v / hundred;
        }
      }
      nums.add(v);
    }

    // 1ª passada: × e ÷
    final n2 = <Rational>[nums.first];
    final o2 = <String>[];
    for (var i = 0; i < ops.length; i++) {
      final op = ops[i];
      final rhs = nums[i + 1];
      if (op == opMul) {
        n2.last = n2.last * rhs;
      } else if (op == opDiv) {
        if (rhs == Rational.zero) throw _DivByZero();
        n2.last = n2.last / rhs;
      } else {
        o2.add(op);
        n2.add(rhs);
      }
    }
    // 2ª passada: + e −
    var acc = n2.first;
    for (var i = 0; i < o2.length; i++) {
      acc = o2[i] == opAdd ? acc + n2[i + 1] : acc - n2[i + 1];
    }
    return acc;
  }

  Decimal _toDecimal(Rational r) => r.toDecimal(
    scaleOnInfinitePrecision: displayScale,
    toBigInt: (v) => v.round(),
  );
}
