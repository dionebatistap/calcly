# Plano — Calculadora com Histórico (Flutter + SQLite)

> **Objetivo:** publicar um app simples, bonito e estável no **teste fechado** do Google Play para tirar a conta de desenvolvedor da condição de inativa.
> **Ferramenta:** Claude Code, em casa.
> **Prazo realista:** 1 tarde (código, build e ficha da loja) + o tempo da revisão do Google (de horas a alguns dias).

---

## 1. Visão do produto

**Nome sugerido:** `Calcly`, `Conta Fácil` ou `Calcula+`. Evite nomes de marcas e a palavra "Calculator" sozinha, porque é genérica demais para a busca.

**Proposta:** uma calculadora limpa e agradável, que guarda o histórico das contas para reutilizar depois.

**Fora do escopo (de propósito):** internet, login, anúncios, compras, permissões, analytics e notificações. Cada item a menos é uma pergunta a menos na revisão e um risco a menos.

---

## 2. Stack

| Item | Escolha | Por quê |
|---|---|---|
| Framework | Flutter (stable mais recente) | Rápido de fazer, e o target SDK já vem atualizado |
| UI | Material 3 (`useMaterial3: true`) | Visual moderno sem esforço |
| Cor | `dynamic_color` + seed color de fallback | Usa as cores do papel de parede no Android 12+ |
| Banco | `sqflite` + `path` | SQLite local, custo zero |
| Precisão | `decimal` | Evita `0.1 + 0.2 = 0.30000000000000004` |
| Estado | `ChangeNotifier` + `provider` (ou só `setState`) | Simples; nada de arquitetura pesada |
| Ícone | `flutter_launcher_icons` | Gera ícone adaptativo |
| Splash | `flutter_native_splash` (opcional) | Abertura com a cor do app |

**Fonte:** use a fonte padrão (Roboto) ou **embuta** uma fonte em `assets/fonts`. **Não** use `google_fonts` baixando em tempo de execução, porque isso exige internet e muda a declaração de dados.

---

## 3. Funcionalidades (MVP)

### Tela 1 — Calculadora
- Display com duas linhas:
  - **Expressão** (menor, cor secundária): `125 × 3 +`
  - **Resultado ao vivo** (grande, com fonte que se ajusta ao tamanho): `375`
- Teclado:
  - `AC` · `⌫` · `%` · `÷`
  - `7 8 9` · `×`
  - `4 5 6` · `−`
  - `1 2 3` · `+`
  - `±` · `0` · `,` · `=`
- Separador decimal em **vírgula** e milhar com **ponto** (pt-BR), usando `intl`.
- Ao tocar `=`, o resultado vira a nova expressão e a conta é salva no histórico.
- **Toque longo no display** copia o resultado (com SnackBar "Copiado").
- Feedback háptico leve nas teclas (`HapticFeedback.lightImpact`).

### Tela 2 — Histórico
- Lista agrupada por dia ("Hoje", "Ontem", "08/12/2026").
- Cada item mostra a expressão (pequena) e o resultado (grande).
- **Tocar** num item leva o resultado de volta para a calculadora.
- **Deslizar** um item o apaga, com SnackBar e botão "Desfazer".
- Botão "Limpar histórico" com diálogo de confirmação.
- **Estado vazio** amigável: ícone e o texto "Suas contas aparecem aqui".

### Navegação
- Ícone de relógio no AppBar da calculadora abre o histórico.
- Em celular na horizontal ou tablet (largura > 600dp), mostrar calculadora e histórico **lado a lado**.

### Configurações (mínimas, num menu ⋮)
- Tema: Sistema / Claro / Escuro (salvo no SQLite, numa tabela `settings`).
- "Sobre": versão do app e link da política de privacidade.

---

## 4. Regras de cálculo (motor)

Separe a lógica num arquivo puro (`calculator_engine.dart`), sem Flutter, para testar fácil.

- Precedência correta: `2 + 3 × 4 = 14`.
- Divisão por zero mostra **"Não é possível dividir por zero"** e não trava.
- Não permitir dois operadores seguidos: trocar o último (`5 + ×` vira `5 ×`).
- Não permitir duas vírgulas no mesmo número.
- `%`: `200 + 10%` = `220` (comportamento de calculadora comum); `50%` sozinho = `0,5`.
- `±` inverte o sinal do número atual.
- Limitar a entrada a cerca de 15 dígitos por número; acima disso, usar notação científica no display.
- `=` repetido não deve duplicar o registro no histórico.

---

## 5. Banco de dados (SQLite)

```sql
CREATE TABLE history (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  expression  TEXT    NOT NULL,
  result      TEXT    NOT NULL,
  created_at  INTEGER NOT NULL  -- epoch millis
);
CREATE INDEX idx_history_created ON history(created_at DESC);

CREATE TABLE settings (
  key   TEXT PRIMARY KEY,
  value TEXT NOT NULL
);
```

- `version: 1` no `openDatabase`, já com `onUpgrade` preparado.
- Manter no máximo **500 registros**; ao inserir, apagar os mais antigos.
- Todo acesso fica num `HistoryRepository`, e a UI nunca chama SQL diretamente.

---

## 6. Design

**Diretriz:** minimalista, arejado e com contraste alto. Deve parecer um app do sistema, não um projeto de faculdade.

- **Seed color:** um azul-petróleo (`#006A6A`) ou índigo (`#4F5BD5`), usada só como fallback quando não houver cor dinâmica.
- **Teclas:** grandes e arredondadas (`RoundedRectangleBorder` com raio 24, ou círculos), em grid que ocupa ~60% da altura.
  - Números: `surfaceContainerHigh`
  - Operadores: `secondaryContainer`
  - `=`: `primary` (destaque)
  - `AC`/`⌫`: `tertiaryContainer`
- **Display:** resultado em 56–64sp com `FittedBox` para encolher números longos. A expressão fica em 20–24sp.
- **Animações sutis:** escala de 0.95 ao pressionar a tecla e `AnimatedSwitcher` na troca do resultado.
- **Modo escuro** completo e testado.
- **Edge-to-edge:** barra de status e de navegação transparentes, com `SafeArea`.

### Acessibilidade (o Google verifica no relatório de pré-lançamento)
- Área de toque **≥ 48×48dp** em tudo.
- `Semantics(label: ...)` nas teclas de símbolo: "dividir", "multiplicar", "apagar", "mais ou menos", "porcentagem".
- Contraste ≥ 4.5:1 (as cores do Material 3 já garantem, se você não inventar cor manual).
- Suportar fonte grande do sistema sem quebrar o layout (testar com escala 1.3x).

---

## 7. Estrutura de pastas

```
lib/
  main.dart
  app.dart                     # MaterialApp, temas, dynamic color
  core/
    calculator_engine.dart     # lógica pura
    number_format.dart         # formatação pt-BR
  data/
    database.dart              # abertura/migração SQLite
    history_repository.dart
    settings_repository.dart
  models/
    history_entry.dart
  state/
    calculator_controller.dart
    history_controller.dart
  ui/
    calculator_page.dart
    history_page.dart
    widgets/
      calc_display.dart
      calc_keypad.dart
      calc_key.dart
      history_tile.dart
      empty_state.dart
test/
  calculator_engine_test.dart
  history_repository_test.dart  # usando sqflite_common_ffi
  widget_smoke_test.dart
```

---

## 8. Testes (os seus)

- **Unitários do motor** (o mais importante): precedência, divisão por zero, %, ±, vírgula dupla, operador duplo, números grandes e `0,1 + 0,2 = 0,3`.
- **Repositório:** inserir, listar, apagar, limpar e o limite de 500 (com `sqflite_common_ffi` em memória).
- **Widget smoke test:** abrir o app, tocar `2 + 2 =`, verificar que aparece `4` e abrir o histórico.
- Rodar `flutter analyze` sem warnings antes de cada build.

---

## 9. Checklist do Google Play (os testes deles)

### 9.1 Técnico
- [ ] `applicationId` definitivo (ex.: `br.com.dione.calcly`), porque **não dá para mudar depois**.
- [ ] `versionCode` 1 e `versionName` 1.0.0.
- [ ] Target SDK no mínimo exigido pelo Play na data do envio (o Flutter stable atual já atende; confirmar em `android/app/build.gradle`).
- [ ] Build em **App Bundle** (`.aab`), que inclui 64-bit automaticamente.
- [ ] Keystore de upload criado e **guardado com backup** (arquivo e senhas). Ativar o **Play App Signing**.
- [ ] Nenhuma permissão no `AndroidManifest.xml`. Conferir que nem a `INTERNET` entrou no release (ela só aparece em debug/profile por padrão).
- [ ] `minifyEnabled`/R8 ligado no release (o Flutter já faz por padrão).
- [ ] Testar o **APK de release** num celular real antes de enviar: `flutter build apk --release` e instalar.

### 9.2 Relatório de pré-lançamento (robô automático)
O Google instala o app em vários aparelhos e sai tocando em tudo. Para passar limpo:
- [ ] Nenhum crash ao tocar teclas aleatórias rapidamente (testar "macacando" na mão).
- [ ] Nenhum crash ao girar a tela.
- [ ] Nenhum crash com o histórico vazio ou cheio.
- [ ] Os avisos de acessibilidade (área de toque, rótulos, contraste) estão resolvidos pela seção 6.

### 9.3 Conteúdo do app (Play Console → Política → Conteúdo do app)
- [ ] **Política de privacidade:** página simples no GitHub Pages dizendo que o app não coleta, não envia e não compartilha dados, e que o histórico fica só no aparelho.
- [ ] **Acesso ao app:** "Todas as funcionalidades estão disponíveis sem restrições".
- [ ] **Anúncios:** "Não, meu app não contém anúncios".
- [ ] **Classificação de conteúdo:** questionário IARC, categoria "Utilitário", tudo "Não". Resultado: Livre.
- [ ] **Público-alvo:** marcar **18+** (ou 13+). Evite incluir menores de 13, porque isso puxa a política de Famílias e exige mais coisas.
- [ ] **Segurança de dados:** "Não coleta nem compartilha dados de usuários".
- [ ] **App de notícias:** Não. **App governamental:** Não. **Recursos financeiros:** Nenhum. **Saúde:** Não.
- [ ] Declaração de **ID de publicidade:** Não usa.

### 9.4 Ficha da loja
- [ ] Nome (até 30 caracteres)
- [ ] Descrição curta (até 80): *"Calculadora bonita e simples, com histórico das suas contas."*
- [ ] Descrição completa (sem palavras-chave repetidas em excesso, sem emojis em excesso e sem citar outras marcas)
- [ ] Ícone 512×512 PNG
- [ ] Gráfico de destaque 1024×500
- [ ] 2 a 8 capturas de tela de celular (claro, escuro, histórico, paisagem)
- [ ] Categoria: **Ferramentas**
- [ ] E-mail de contato

### 9.5 Conta
- [ ] Verificar **telefone** e **e-mail** de contato da conta de desenvolvedor.
- [ ] Entrar no Play Console (o uso do console também conta como atividade).

### 9.6 Publicação
- [ ] Criar a faixa de **Teste fechado**, com uma lista de testadores (pelo menos o seu e-mail).
- [ ] Enviar a versão, que **vai para revisão do Google**. É esse envio que conta como atividade.
- [ ] Instalar pelo link de teste e confirmar que funciona.
- [ ] (Opcional, para produção futura) Conta pessoal criada após nov/2023: 12 testadores ativos por 14 dias contínuos e, depois, pedir acesso à produção.

---

## 10. Fases no Claude Code

Peça uma fase por vez e revise antes de seguir.

| Fase | Entrega | Pronto quando |
|---|---|---|
| 0 | `flutter create`, dependências, `CLAUDE.md` | `flutter run` abre o app padrão |
| 1 | `calculator_engine.dart` + testes | Todos os testes do motor passam |
| 2 | UI da calculadora (display + teclado + tema) | Faz contas no celular, claro e escuro |
| 3 | SQLite + repositórios + testes | O histórico persiste depois de fechar o app |
| 4 | Tela de histórico (agrupar, deslizar, desfazer, limpar, estado vazio) | Todos os fluxos funcionam |
| 5 | Layout de paisagem/tablet, acessibilidade, háptico, animações | Funciona com fonte 1.3x e girando a tela |
| 6 | Ícone, splash, nome, `applicationId`, assinatura | `.aab` de release gerado |
| 7 | Política de privacidade (HTML simples) + textos da loja | Pronto para colar no Console |
| 8 | Play Console + teste fechado | Versão enviada para revisão |

---

## 11. `CLAUDE.md` sugerido (colocar na raiz do projeto)

```markdown
# Calcly — Calculadora com histórico

## Regras
- Flutter stable, Material 3, Dart null-safety.
- Sem internet, sem permissões, sem anúncios, sem analytics. Não adicionar pacotes que exijam rede.
- Lógica de cálculo isolada em lib/core/calculator_engine.dart, sem import de Flutter.
- Números com `decimal`; formatação pt-BR (vírgula decimal) via `intl`.
- SQLite só via repositórios em lib/data/. A UI nunca escreve SQL.
- Toda tecla tem área ≥ 48dp e Semantics label.
- Rodar `flutter analyze` e `flutter test` ao fim de cada tarefa; não terminar com falhas.
- Textos da UI em português do Brasil.
```

---

## 12. Prompt inicial para o Claude Code

> Leia o `plano-calculadora-flutter.md` e o `CLAUDE.md`. Vamos executar a **Fase 0 e a Fase 1**: crie o projeto Flutter `calcly` com o `applicationId` `br.com.SEUNOME.calcly`, adicione as dependências da seção 2 e implemente o `calculator_engine.dart` com todos os casos da seção 4, cobertos por testes unitários. Rode `flutter test` e só pare quando tudo passar. Não implemente UI ainda.

Depois siga fase por fase:
> Fase 2: implemente a UI da calculadora conforme as seções 3 e 6. Mantenha o motor intacto.

---

## 13. Armadilhas comuns

- **Perder o keystore:** você não consegue mais atualizar o app. Faça backup em dois lugares.
- **Mudar o `applicationId` depois de enviar:** vira outro app.
- **Esquecer a política de privacidade:** o Console bloqueia o envio.
- **Marcar público infantil:** puxa exigências extras da política de Famílias.
- **Screenshots com moldura de outro aparelho ou marca:** podem gerar rejeição. Use capturas reais do app.
- **Enviar só para "teste interno":** ele não passa pela revisão do mesmo jeito. Use o **teste fechado** para garantir que a conta registre o envio.
