# Calcly — Calculadora com histórico

## Regras
- Flutter stable, Material 3, Dart null-safety.
- Sem internet, sem permissões, sem anúncios, sem analytics. Não adicionar pacotes que exijam rede.
- Lógica de cálculo isolada em lib/core/calculator_engine.dart, sem import de Flutter.
- Números com `decimal`/`rational`; formatação pt-BR (vírgula decimal) em lib/core/number_format.dart.
- SQLite só via repositórios em lib/data/. A UI nunca escreve SQL.
- Toda tecla tem área ≥ 48dp e Semantics label.
- Rodar `flutter analyze` e `flutter test` ao fim de cada tarefa; não terminar com falhas.
- Textos da UI em português do Brasil.

## Notas de ambiente (esta máquina)
- `dynamic_color` está fixado em 1.8.1: a 1.9.x exige toolchain Android mais novo que o Flutter 3.35.
- Gradle/Java não confia no certificado SSL da rede. Para buildar, exporte um truststore com os
  certificados do Windows e use JAVA_TOOL_OPTIONS (ver README.md, seção "Build").
- Em testes de widget, qualquer acesso ao SQLite (ffi) precisa estar dentro de `tester.runAsync`.
- `privacyPolicyUrl` em lib/core/constants.dart é um placeholder até publicar a página.
