# Quickstart: Fórmula de Bhaskara

**Branch**: `001-bhaskara-formula`

---

## Para desenvolvedores

### Como a funcionalidade funciona

1. O usuário toca no botão **Bx** (ou ícone de Bhaskara) na tela principal da calculadora.
2. A `BhaskaraScreen` é empilhada via `Navigator.push`.
3. O usuário insere o coeficiente **A**, toca **✓ Confirmar**.
4. O usuário insere o coeficiente **B**, toca **✓ Confirmar**.
5. O usuário insere o coeficiente **C**, toca **✓ Confirmar**.
6. O `BhaskaraState` calcula Delta, X' e X" e exibe os resultados.
7. O botão **↺ Limpar** reinicia o wizard do passo A.
8. A seta de volta (AppBar) retorna à calculadora principal.

---

## Estrutura de arquivos nova

```
lib/
└── calculator/
    ├── models/
    │   ├── bhaskara_result.dart          ← NEW: value object do resultado
    │   ├── bhaskara_step.dart            ← NEW: enum BhaskaraInputStep
    │   └── bhaskara_state.dart           ← NEW: ChangeNotifier com a lógica
    └── widgets/
        ├── bhaskara_screen.dart          ← NEW: tela completa com Provider
        ├── bhaskara_display.dart         ← NEW: display de input/resultado
        ├── bhaskara_button_grid.dart     ← NEW: teclado numérico + Confirmar + Limpar
        └── calculator_button_grid.dart   ← MODIFY: adicionar botão "Bx" no row fixo
```

```
test/
└── calculator/
    ├── models/
    │   └── bhaskara_state_test.dart      ← NEW: unit tests da BhaskaraState
    └── widgets/
        └── bhaskara_screen_test.dart     ← NEW: widget tests da BhaskaraScreen
```

---

## Arquivo `main.dart`

**Nenhuma alteração necessária.** A `BhaskaraScreen` é injetada com seu próprio
`ChangeNotifierProvider` internamente, sem modificar os providers do app raiz.

---

## Como testar localmente

```powershell
# Rodar todos os testes
flutter test

# Só os testes da Bhaskara
flutter test test/calculator/

# Checar linting (sem avisos permitidos)
flutter analyze

# Formatar arquivos novos
dart format lib/calculator/models/bhaskara_result.dart
dart format lib/calculator/models/bhaskara_step.dart
dart format lib/calculator/models/bhaskara_state.dart
dart format lib/calculator/widgets/bhaskara_screen.dart
dart format lib/calculator/widgets/bhaskara_display.dart
dart format lib/calculator/widgets/bhaskara_button_grid.dart
dart format lib/calculator/widgets/calculator_button_grid.dart
```

---

## Teste manual rápido (smoke test)

1. `flutter run` (dispositivo ou emulador)
2. Toque em **Bx** — a tela Bhaskara deve abrir.
3. Digite `1`, Confirmar → `5`, Confirmar → `6`, Confirmar.  
   Esperado: `Δ=1  X'=-2.0  X"=-3.0`
4. Toque em **↺ Limpar** — todos os campos resetam para o passo A.
5. Digite `1`, Confirmar → `0`, Confirmar → `1`, Confirmar.  
   Esperado: `Δ=-4  Sem raízes reais`
6. Toque em **↺ Limpar**, depois digite `0`, Confirmar.  
   Esperado: `A não pode ser zero`.
7. Toque na seta de volta — retorna à calculadora principal sem alterar nada.
