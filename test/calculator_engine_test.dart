import 'package:calcly/core/calculator_engine.dart';
import 'package:calcly/core/number_format.dart';
import 'package:flutter_test/flutter_test.dart';

/// Atalhos: dígitos, `,` vírgula, `+ - * /`, `=`, `%`, `~` (±), `<` (⌫), `C`.
/// Retorna os registros gerados por `=`.
List<CalcRecord> press(CalculatorEngine e, String keys) {
  final out = <CalcRecord>[];
  for (final k in keys.split('')) {
    switch (k) {
      case ',':
        e.decimalPoint();
      case '+':
        e.operator(opAdd);
      case '-':
        e.operator(opSub);
      case '*':
        e.operator(opMul);
      case '/':
        e.operator(opDiv);
      case '=':
        final r = e.equals();
        if (r != null) out.add(r);
      case '%':
        e.percent();
      case '~':
        e.toggleSign();
      case '<':
        e.backspace();
      case 'C':
        e.clear();
      default:
        e.digit(k);
    }
  }
  return out;
}

String calc(String keys) {
  final e = CalculatorEngine();
  press(e, keys);
  return e.display;
}

void main() {
  group('aritmética básica', () {
    test('quatro operações', () {
      expect(calc('7+5='), '12');
      expect(calc('7-5='), '2');
      expect(calc('7*5='), '35');
      expect(calc('8/4='), '2');
    });

    test('precedência: 2 + 3 × 4 = 14', () {
      expect(calc('2+3*4='), '14');
      expect(calc('10-6/2='), '7');
      expect(calc('2*3+4*5='), '26');
    });

    test('resultado ao vivo antes do =', () {
      final e = CalculatorEngine();
      press(e, '125*3+');
      expect(e.display, '375');
      expect(e.expression, '125 × 3 +');
    });

    test('precisão decimal: 0,1 + 0,2 = 0,3', () {
      expect(calc('0,1+0,2='), '0,3');
      expect(calc('0,3-0,1='), '0,2');
      expect(calc('1,1*1,1='), '1,21');
    });

    test('divisão não exata é arredondada', () {
      expect(calc('1/3='), '0,333333333333');
      expect(calc('2/3='), '0,666666666667');
      expect(calc('1/3*3='), '1');
    });

    test('negativos', () {
      expect(calc('3-5='), '−2');
      expect(calc('-5+8='), '3');
      expect(calc('5*~3='), '−15');
    });
  });

  group('divisão por zero', () {
    test('mostra mensagem e não trava', () {
      final e = CalculatorEngine();
      final recs = press(e, '5/0=');
      expect(e.display, divByZeroMessage);
      expect(e.error, isNotNull);
      expect(recs, isEmpty);
    });

    test('próxima tecla recomeça', () {
      final e = CalculatorEngine();
      press(e, '5/0=7');
      expect(e.error, isNull);
      expect(e.display, '7');
    });

    test('AC e ⌫ limpam o erro', () {
      final e = CalculatorEngine();
      press(e, '5/0=C');
      expect(e.display, '0');
      press(e, '5/0=<');
      expect(e.display, '0');
    });

    test('0 ÷ 5 é válido', () {
      expect(calc('0/5='), '0');
    });
  });

  group('operadores', () {
    test('dois operadores seguidos trocam o último', () {
      final e = CalculatorEngine();
      press(e, '5+*');
      expect(e.expression, '5 ×');
      expect(calc('5+*3='), '15');
    });

    test('operador sem número é ignorado (menos abre negativo)', () {
      expect(calc('+5='), '5');
      expect(calc('*5'), '5');
      expect(calc('-5+2='), '−3');
    });

    test('continuar a partir do resultado', () {
      expect(calc('2+3=*4='), '20');
    });

    test('dígito depois de = começa conta nova', () {
      expect(calc('2+3=7'), '7');
    });
  });

  group('vírgula', () {
    test('não aceita duas vírgulas no mesmo número', () {
      expect(calc('1,5,5'), '1,55');
      final e = CalculatorEngine();
      press(e, '1,5,5');
      expect(e.display, '1,55');
    });

    test('vírgula sozinha vira 0,', () {
      expect(calc(','), '0,');
      expect(calc('5+,5='), '5,5');
    });

    test('vírgula depois de operador reinicia o número', () {
      expect(calc('1,5+2,5='), '4');
    });
  });

  group('porcentagem', () {
    test('50% sozinho = 0,5', () {
      expect(calc('50%'), '0,5');
      expect(calc('50%='), '0,5');
    });

    test('200 + 10% = 220', () {
      expect(calc('200+10%='), '220');
    });

    test('200 − 10% = 180', () {
      expect(calc('200-10%='), '180');
    });

    test('200 × 10% = 20', () {
      expect(calc('200*10%='), '20');
    });

    test('100 + 50 + 10% = 165', () {
      expect(calc('100+50+10%='), '165');
    });

    test('% duplo ou sem número é ignorado', () {
      expect(calc('5%%'), '0,05');
      final e = CalculatorEngine();
      press(e, '%');
      expect(e.display, '0');
    });
  });

  group('sinal ±', () {
    test('inverte o número atual', () {
      expect(calc('5~'), '−5');
      expect(calc('5~~'), '5');
      expect(calc('3+5~='), '−2');
    });

    test('± depois de = nega o resultado', () {
      expect(calc('2+3=~'), '−5');
    });

    test('0,5 negativo', () {
      expect(calc('0,5~'), '−0,5');
    });
  });

  group('digitação', () {
    test('zero à esquerda é substituído', () {
      expect(calc('007'), '7');
      expect(calc('0'), '0');
    });

    test('limita a 15 dígitos por número', () {
      expect(calc('1234567890123456789'), '123.456.789.012.345');
      expect(calc('1,2345678901234567'), '1,23456789012345');
    });

    test('milhar com ponto', () {
      expect(calc('1234567'), '1.234.567');
      expect(calc('1000*1000='), '1.000.000');
    });

    test('backspace', () {
      expect(calc('123<'), '12');
      expect(calc('1<'), '0');
      expect(calc('5+<'), '5');
      expect(calc('1,5<<'), '1');
    });

    test('backspace depois de = edita o resultado', () {
      expect(calc('12+30=<'), '4');
    });

    test('AC limpa tudo', () {
      final e = CalculatorEngine();
      press(e, '12+30C');
      expect(e.display, '0');
      expect(e.expression, '');
      expect(e.isEmpty, isTrue);
    });
  });

  group('números grandes', () {
    test('notação científica acima de 15 dígitos', () {
      expect(calc('999999999999999*1000='), '9,999999999e+17');
      expect(calc('999999999999999*10='), '9,999999999e+15');
    });

    test('abaixo do limite continua normal', () {
      expect(calc('99999999999999*10='), '999.999.999.999.990');
    });

    test('números muito pequenos', () {
      expect(calc('0,000000001/1000='), '1e-12');
    });
  });

  group('histórico (registro de = )', () {
    test('= gera um registro com expressão e resultado', () {
      final recs = press(CalculatorEngine(), '125*3=');
      expect(recs, hasLength(1));
      expect(recs.single.expression, '125 × 3');
      expect(recs.single.result, '375');
    });

    test('= repetido não duplica', () {
      final recs = press(CalculatorEngine(), '2+2====');
      expect(recs, hasLength(1));
    });

    test('= sem conta não registra', () {
      expect(press(CalculatorEngine(), '5='), isEmpty);
      expect(press(CalculatorEngine(), '='), isEmpty);
      expect(press(CalculatorEngine(), '5+='), isEmpty);
    });

    test('expressão depois de = mostra a conta com "="', () {
      final e = CalculatorEngine();
      press(e, '2+3=');
      expect(e.expression, '2 + 3 =');
      expect(e.display, '5');
    });

    test('duas contas em sequência geram dois registros', () {
      final recs = press(CalculatorEngine(), '2+2=*3=');
      expect(recs.map((r) => r.result), ['4', '12']);
      expect(recs[1].expression, '4 × 3');
    });
  });

  group('load (reuso do histórico)', () {
    test('coloca resultado formatado como número corrente', () {
      final e = CalculatorEngine();
      expect(e.load('1.234,5'), isTrue);
      expect(e.display, '1.234,5');
      press(e, '+1=');
      expect(e.display, '1.235,5');
    });

    test('negativo e inválido', () {
      final e = CalculatorEngine();
      expect(e.load('−7'), isTrue);
      expect(e.display, '−7');
      expect(e.load('abc'), isFalse);
    });

    test('substitui o número em edição', () {
      final e = CalculatorEngine();
      press(e, '2+9');
      e.load('50');
      expect(e.display, '52');
    });
  });

  group('number_format', () {
    test('plainFromDisplay', () {
      expect(plainFromDisplay('1.234,5'), '1234.5');
      expect(plainFromDisplay('−0,5'), '-0.5');
      expect(plainFromDisplay('x'), isNull);
    });
  });

  test('macaco: teclas aleatórias nunca lançam exceção', () {
    final keys = '0123456789,+-*/=%~<C';
    var seed = 42;
    int next() {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      return seed;
    }

    for (var run = 0; run < 300; run++) {
      final e = CalculatorEngine();
      for (var i = 0; i < 60; i++) {
        press(e, keys[next() % keys.length]);
        // Os getters também não podem lançar.
        e.display;
        e.expression;
      }
    }
  });
}

