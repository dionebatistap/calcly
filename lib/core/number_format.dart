import 'package:decimal/decimal.dart';

/// Formatação pt-BR: vírgula decimal e ponto como separador de milhar.
/// Código puro (sem Flutter) para ser testado facilmente.

const String minusSign = '−'; // −

final Decimal _sciUpper = Decimal.parse('1000000000000000'); // 1e15
final Decimal _sciLower = Decimal.parse('0.000000001'); // 1e-9

/// Quantos dígitos fracionários são mostrados no máximo.
const int displayScale = 12;

String _group(String intPart) {
  final b = StringBuffer();
  for (var i = 0; i < intPart.length; i++) {
    if (i > 0 && (intPart.length - i) % 3 == 0) b.write('.');
    b.write(intPart[i]);
  }
  return b.toString();
}

/// Formata um número em digitação (ex.: `1234.5`, `-0.`, `12%`).
/// Preserva a vírgula final e zeros à direita, pois o usuário ainda digita.
String formatEntry(String token) {
  var t = token;
  var neg = false;
  var pct = false;
  if (t.startsWith('-')) {
    neg = true;
    t = t.substring(1);
  }
  if (t.endsWith('%')) {
    pct = true;
    t = t.substring(0, t.length - 1);
  }
  final dot = t.indexOf('.');
  final intPart = dot == -1 ? t : t.substring(0, dot);
  final frac = dot == -1 ? null : t.substring(dot + 1);
  final b = StringBuffer();
  if (neg) b.write(minusSign);
  b.write(_group(intPart));
  if (frac != null) b.write(',$frac');
  if (pct) b.write('%');
  return b.toString();
}

/// Formata um resultado calculado. Usa notação científica para valores
/// muito grandes ou muito pequenos.
String formatDecimal(Decimal value) {
  if (value == Decimal.zero) return '0';
  final neg = value < Decimal.zero;
  final abs = neg ? -value : value;
  final sign = neg ? minusSign : '';

  if (abs >= _sciUpper || abs < _sciLower) {
    return '$sign${_scientific(abs)}';
  }

  final rounded = abs.round(scale: displayScale);
  if (rounded == Decimal.zero) return '0';
  final s = rounded.toString();
  final dot = s.indexOf('.');
  if (dot == -1) return '$sign${_group(s)}';
  var frac = s.substring(dot + 1);
  frac = frac.replaceFirst(RegExp(r'0+$'), '');
  final intPart = _group(s.substring(0, dot));
  return frac.isEmpty ? '$sign$intPart' : '$sign$intPart,$frac';
}

String _scientific(Decimal abs) {
  final s = abs.toString();
  final dot = s.indexOf('.');
  final ip = dot == -1 ? s : s.substring(0, dot);
  final fp = dot == -1 ? '' : s.substring(dot + 1);
  late String digits;
  late int exponent;
  if (ip != '0') {
    exponent = ip.length - 1;
    digits = ip + fp;
  } else {
    final zeros = fp.length - fp.replaceFirst(RegExp(r'^0+'), '').length;
    exponent = -(zeros + 1);
    digits = fp.substring(zeros);
  }
  digits = digits.replaceFirst(RegExp(r'0+$'), '');
  if (digits.isEmpty) digits = '0';
  final rest = digits.length > 1
      ? ',${digits.substring(1, digits.length > 10 ? 10 : digits.length)}'
      : '';
  final exp = exponent >= 0 ? '+$exponent' : '$exponent';
  return '${digits[0]}${rest}e$exp';
}

/// Converte texto exibido (pt-BR) de volta para o formato interno
/// (`1234.5`). Retorna `null` se não for um número válido.
String? plainFromDisplay(String shown) {
  var s = shown.trim().replaceAll(minusSign, '-').replaceAll('.', '');
  s = s.replaceAll(',', '.');
  if (!RegExp(r'^-?\d+(\.\d+)?$').hasMatch(s)) {
    // Notação científica: 1,5e+20
    final m = RegExp(r'^(-?\d(?:\.\d+)?)e([+-]\d+)$').firstMatch(s);
    if (m == null) return null;
    try {
      final d = Decimal.parse('${m.group(1)}e${m.group(2)}');
      return d.toString();
    } catch (_) {
      return null;
    }
  }
  return s;
}
