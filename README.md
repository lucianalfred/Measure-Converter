# Conversor de Medidas (unit_converter)

Aplicação Flutter para converter medidas de **comprimento**, **massa** e **volume**. Nasceu do exemplo do livro *Flutter Projects* e foi modernizada para Flutter 3.44 / Dart 3 com Material 3.

| Claro | Escuro | Escolher unidade |
|:---:|:---:|:---:|
| <img src="docs/screenshots/light.png" width="220"/> | <img src="docs/screenshots/dark.png" width="220"/> | <img src="docs/screenshots/picker.png" width="220"/> |

## Funcionalidades

- Conversão ao vivo enquanto escreves (aceita `1,5` ou `1.5`)
- Categorias separadas, por isso não é possível pedir conversões impossíveis
- Trocar origem/destino com um toque (com animação)
- Copiar o resultado para a área de transferência
- Números formatados à portuguesa (`1 234,5`)
- Tema claro/escuro (Material 3, gerado a partir de uma só cor)
- Layout que não estica demasiado em tablet/desktop

## 📖 Livro / tutorial

O passo a passo completo, com a teoria e o código explicado capítulo a capítulo, está em **[docs/LIVRO.md](docs/LIVRO.md)**.

## Estrutura

```
lib/
├── main.dart                  # app + tema claro/escuro
├── models/unit.dart           # UnitCategory e Unit
├── util/convert_util.dart     # lógica de conversão (Dart puro)
├── util/number_format.dart    # ler/formatar números
├── theme/app_theme.dart       # tema Material 3
├── widgets/                   # componentes reutilizáveis
└── screens/converter_screen.dart
```

## Correr

```bash
flutter pub get
flutter run
flutter test
```
