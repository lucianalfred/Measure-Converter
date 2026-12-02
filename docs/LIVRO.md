# Conversor de Medidas — do zero a uma app moderna em Flutter

> Um capítulo ao estilo do livro *Flutter Projects* (Simone Alessandria), reescrito para **Flutter 3.44 / Dart 3.12**, **Material 3**, null safety e as boas práticas de 2026.

| Antes (versão do livro) | Depois — tema claro | Depois — tema escuro |
|:---:|:---:|:---:|
| <img src="screenshots/antes.png" width="220"/> | <img src="screenshots/light.png" width="220"/> | <img src="screenshots/dark.png" width="220"/> |

---

## Índice

1. [O que vamos construir](#capítulo-1--o-que-vamos-construir)
2. [O que mudou desde o livro](#capítulo-2--o-que-mudou-desde-o-livro)
3. [Teoria: widgets, árvore e estado](#capítulo-3--teoria-widgets-árvore-e-estado)
4. [Organizar o projecto](#capítulo-4--organizar-o-projecto)
5. [O modelo: unidades e categorias](#capítulo-5--o-modelo-unidades-e-categorias)
6. [A lógica de conversão](#capítulo-6--a-lógica-de-conversão)
7. [Ler e escrever números como um português](#capítulo-7--ler-e-escrever-números-como-um-português)
8. [O tema: Material 3 e modo escuro](#capítulo-8--o-tema-material-3-e-modo-escuro)
9. [Widgets reutilizáveis](#capítulo-9--widgets-reutilizáveis)
10. [O ecrã principal](#capítulo-10--o-ecrã-principal)
11. [O ponto de entrada: `main.dart`](#capítulo-11--o-ponto-de-entrada-maindart)
12. [Testes](#capítulo-12--testes)
13. [Princípios de UI/UX aplicados](#capítulo-13--princípios-de-uiux-aplicados)
14. [Exercícios](#capítulo-14--exercícios)

---

## Capítulo 1 — O que vamos construir

Uma aplicação que converte medidas entre unidades. O utilizador:

1. escolhe a **grandeza** (Comprimento, Massa ou Volume);
2. escreve um **valor**;
3. escolhe a unidade **de origem** e a **de destino**;
4. vê o **resultado imediatamente**, enquanto escreve.

Pelo caminho vamos aprender:

- a diferença entre `StatelessWidget` e `StatefulWidget`, e como funciona o `setState`;
- a separar **modelo**, **lógica** e **interface** em ficheiros diferentes;
- a usar **enums melhorados**, classes imutáveis e `const`;
- a construir um **tema Material 3** com modo claro e escuro a partir de uma única cor;
- a criar **widgets reutilizáveis** e a compô-los;
- animações implícitas (`AnimatedSwitcher`, `AnimatedRotation`);
- folhas inferiores (*bottom sheets*), área de transferência e `SnackBar`;
- testes unitários e testes de widgets.

---

## Capítulo 2 — O que mudou desde o livro

O livro original foi escrito para Flutter 1.x. A versão anterior deste projecto seguia-o quase à letra. Muita coisa mudou entretanto:

| No livro / versão anterior | Hoje | Porquê |
|---|---|---|
| `MyApp()` sem `const` nem `key` | `const UnitConverterApp({super.key})` | `const` evita reconstruções; `super.key` (Dart 2.17) é o atalho para passar a chave |
| Material 2, cores soltas (`Colors.blue[900]`) | **Material 3** com `ColorScheme.fromSeed` | Paleta harmoniosa, acessível e com modo escuro grátis |
| `DropdownButton` | `SegmentedButton` + *bottom sheet* | Alvos de toque maiores, mais legível em telemóvel |
| Botão “Convert” | Conversão **ao vivo** | Menos um passo para o utilizador |
| `double.parse(text)` | `double.tryParse` | `parse` lança excepção com texto inválido → a app rebentava |
| Lista de `String` (`'meters'`) | `enum` + classe `Unit` | O compilador apanha erros de escrita |
| `switch` com cada par de unidades | Fator para a **unidade-base** | Adicionar uma unidade é uma linha |
| `MediaQuery.of(context).size` para paddings | Paddings fixos + `ConstrainedBox(maxWidth)` | Mais previsível; não estica em tablets |
| Tudo em `main.dart` | Pastas `models/`, `util/`, `theme/`, `widgets/`, `screens/` | Cada ficheiro tem uma responsabilidade |

### Bugs que a versão antiga tinha

Vale a pena olhar para eles — são erros muito comuns:

```dart
// 1) Rebentava se o utilizador escrevesse "abc", "1,5" ou apagasse o texto:
_numberFrom = double.parse(text);

// 2) Mostrava o aviso mas… continuava e convertia na mesma (faltava `return`):
if (_startMeasure == null || ...) {
  setState(() => _resultMessage = "Por favor, preenche todos os campos");
}
Conversion c = Conversion();   // ← executado mesmo com campos vazios

// 3) Gramas, quilogramas, libras e onças apareciam na lista mas o
//    `switch` só conhecia comprimentos → "This conversion cannot be performed".
```

A nova arquitectura torna os três **impossíveis**: o número é lido com `tryParse`, não existe botão que se possa carregar “cedo demais”, e só aparecem unidades compatíveis com a categoria escolhida.

---

## Capítulo 3 — Teoria: widgets, árvore e estado

### 3.1 Tudo é um widget

Em Flutter, a interface é uma **árvore de widgets**. Um widget é uma *descrição* imutável de uma parte da interface — não é o pixel desenhado, é a receita.

```
MaterialApp
└── ConverterScreen
    └── Scaffold
        ├── AppBar
        └── ListView
            ├── CategorySelector
            ├── MeasureCard (De)
            │   ├── TextField
            │   └── UnitSelector
            ├── IconButton (trocar)
            └── MeasureCard (Para)
                ├── ResultDisplay
                └── UnitSelector
```

Por trás, o Flutter mantém mais duas árvores: a de **Elements** (que liga cada widget à sua posição e guarda o `State`) e a de **RenderObjects** (que mede e pinta). Quando reconstróis widgets, o Flutter compara a árvore nova com a antiga e só actualiza o que mudou. É por isso que reconstruir é barato.

### 3.2 `StatelessWidget` vs `StatefulWidget`

- **StatelessWidget** — tudo o que precisa vem do construtor. Ex.: `CategorySelector` recebe a categoria seleccionada e uma função a chamar quando muda. Ele próprio não se lembra de nada.
- **StatefulWidget** — tem um objecto `State` que **sobrevive** entre reconstruções. Ex.: `ConverterScreen` lembra-se da categoria, das unidades e do texto escrito.

Regra prática: **comece por Stateless**. Só passa a Stateful quando o widget tiver de se *lembrar* de algo que muda.

### 3.3 `setState`

```dart
setState(() {
  _from = unit;
});
```

`setState` faz duas coisas: executa a função (que altera o estado) e marca o widget como “sujo”. No próximo frame, o Flutter chama `build()` outra vez e a interface reflecte os valores novos. **Nunca** altere o estado fora de `setState` esperando ver mudanças no ecrã.

### 3.4 Estado vs valores derivados

Uma ideia central desta versão: **guarde o mínimo possível**. O resultado da conversão *não* é estado — é calculado a partir do estado:

```
estado:    categoria, unidade de origem, unidade de destino, texto escrito
derivado:  número lido, erro?, resultado, taxa "1 m = 0,001 km"
```

A versão antiga guardava `_result` e `_resultMessage` em variáveis. Isso cria o risco de ficarem **dessincronizados** (mudas a unidade e o resultado antigo continua lá). Calculando-os em *getters*, isso nunca acontece.

### 3.5 Fluxo de dados: “dados descem, eventos sobem”

Os widgets filhos recebem **dados** pelo construtor e devolvem **eventos** através de *callbacks* (`ValueChanged<T>`, `VoidCallback`). O pai decide o que fazer:

```
ConverterScreen  ── unit, units ──────────▶  UnitSelector
                 ◀── onChanged(novaUnidade) ─
```

Isto chama-se **elevar o estado** (*lifting state up*): o estado vive no antepassado comum mais próximo de quem precisa dele.

---

## Capítulo 4 — Organizar o projecto

```
lib/
├── main.dart                     ← ponto de entrada + tema claro/escuro
├── models/
│   └── unit.dart                 ← UnitCategory (enum) e Unit (dados)
├── util/
│   ├── convert_util.dart         ← Converter: matemática pura
│   └── number_format.dart        ← ler "1,5" e escrever "1 234,5"
├── theme/
│   └── app_theme.dart            ← cores, formas, tipografia
├── widgets/
│   ├── category_selector.dart    ← Comprimento | Massa | Volume
│   ├── measure_card.dart         ← cartão "De" / "Para"
│   ├── unit_selector.dart        ← botão + bottom sheet de unidades
│   └── result_display.dart       ← número grande animado
└── screens/
    └── converter_screen.dart     ← junta tudo e guarda o estado
test/
├── converter_test.dart           ← testes unitários (sem UI)
└── widget_test.dart              ← testes de widgets
```

**Porquê?** Cada pasta responde a uma pergunta:

- `models/` — *que dados existem?*
- `util/` — *que regras se aplicam?* (sem `import 'package:flutter/...'` em `convert_util.dart`, por isso testa-se em milissegundos)
- `theme/` — *como se parece?*
- `widgets/` — *que peças de interface reutilizo?*
- `screens/` — *como se juntam as peças num ecrã?*

Para criar o projecto de raiz:

```bash
flutter create unit_converter
cd unit_converter
mkdir lib/models lib/util lib/theme lib/widgets lib/screens
```

Não precisamos de nenhum pacote externo: tudo vem com o Flutter.

---

## Capítulo 5 — O modelo: unidades e categorias

### 5.1 Enums melhorados

Desde o Dart 2.17, um `enum` pode ter campos, construtor e métodos:

```dart
enum UnitCategory {
  length('Comprimento', Icons.straighten_rounded),
  mass('Massa', Icons.scale_rounded),
  volume('Volume', Icons.water_drop_outlined);

  const UnitCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  List<Unit> get units =>
      Unit.all.where((unit) => unit.category == this).toList(growable: false);
}
```

Agora `UnitCategory.mass.label` é `'Massa'` e `UnitCategory.mass.units` devolve as unidades de massa. Toda a informação de uma categoria vive num só lugar.

### 5.2 A classe `Unit`

```dart
@immutable
class Unit {
  const Unit({
    required this.name,
    required this.symbol,
    required this.category,
    required this.toBase,
  });

  final String name;        // "Quilómetros"
  final String symbol;      // "km"
  final UnitCategory category;
  final double toBase;      // 1 km = 1000 m  →  1000
}
```

Pontos importantes:

- **`required`** — com null safety, o compilador obriga a passar todos os campos.
- **`final` + construtor `const`** — o objecto nunca muda depois de criado (*imutável*). Objectos `const` iguais são **o mesmo objecto** em memória, por isso `==` funciona sem termos de o redefinir.
- **`@immutable`** — anotação que pede ao analisador para avisar se alguém adicionar um campo não-`final`.

### 5.3 A teoria da unidade-base

A versão antiga tinha um `switch` que convertia tudo para metros e depois de metros para o destino. A ideia estava certa; só faltava levá-la até ao fim.

Escolhemos uma **unidade-base** por categoria (metro, quilograma, litro) e guardamos, para cada unidade, **quantas unidades-base cabem numa**:

| Unidade | `toBase` (em metros) |
|---|---|
| m | 1 |
| km | 1000 |
| cm | 0,01 |
| mi | 1609,344 |
| ft | 0,3048 |

Converter de A para B é então:

$$\text{resultado} = \text{valor} \times \frac{A_{\text{toBase}}}{B_{\text{toBase}}}$$

Exemplo: 3 mi → km = 3 × 1609,344 / 1000 = **4,828032 km**.

**Porque é melhor?** Com *n* unidades, uma tabela de pares precisaria de *n × (n−1)* entradas (8 unidades → 56 fórmulas). Com a unidade-base precisamos de **n números**. Adicionar “jardas” é **uma linha**:

```dart
Unit(name: 'Jardas', symbol: 'yd', category: UnitCategory.length, toBase: 0.9144),
```

> Os fatores usados são as definições exactas internacionais (1 in = 0,0254 m; 1 lb = 0,45359237 kg; 1 gal EUA = 3,785411784 L).

---

## Capítulo 6 — A lógica de conversão

```dart
class Converter {
  const Converter();

  double? convert(double value, Unit from, Unit to) {
    if (from.category != to.category) return null;
    if (from == to) return value;
    return value * from.toBase / to.toBase;
  }
}
```

Repara no tipo de retorno: **`double?`**. A versão antiga devolvia `0` quando não sabia converter, o que é ambíguo (0 metros é um resultado válido!). Com null safety, `null` significa claramente “não há resultado” e o compilador obriga quem chama a tratar esse caso.

Este ficheiro **não importa Flutter**. É Dart puro. Consequência: é testável sem emulador e reutilizável noutro projecto (um servidor, uma CLI…).

---

## Capítulo 7 — Ler e escrever números como um português

Em Portugal escrevemos `1 234,5` e não `1,234.5`. Dois utilitários tratam disso.

### 7.1 Ler: `parseNumber`

```dart
double? parseNumber(String text) {
  final normalized = text.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
  if (normalized.isEmpty) return null;
  return double.tryParse(normalized);
}
```

- aceita `1,5` **e** `1.5` (o teclado numérico de alguns telemóveis só tem um deles);
- ignora espaços;
- **`tryParse`** devolve `null` em vez de lançar excepção — é a correcção do bug nº 1.

### 7.2 Escrever: `formatNumber`

```dart
String formatNumber(double value, {int maxDecimals = 6}) {
  if (value.isNaN || value.isInfinite) return '—';
  if (value == 0) return '0';

  final abs = value.abs();
  if (abs >= 1e15 || abs < 1e-6) {
    return value.toStringAsExponential(4).replaceAll('.', ',');
  }

  var text = abs.toStringAsFixed(maxDecimals);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }

  final parts = text.split('.');
  final integer = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ' ',
  );
  final formatted = parts.length > 1 ? '$integer,${parts[1]}' : integer;
  return value < 0 ? '-$formatted' : formatted;
}
```

Passo a passo, para `1234567.25`:

1. `toStringAsFixed(6)` → `"1234567.250000"`
2. remover zeros à direita → `"1234567.25"`
3. a expressão regular `\B(?=(\d{3})+(?!\d))` encontra as posições *entre* dígitos seguidas de múltiplos de 3 dígitos → `"1 234 567"`
4. juntar com vírgula → `"1 234 567,25"`

**Teoria — vírgula flutuante:** em binário, `0.1 + 0.2` é `0.30000000000000004`. Arredondar a 6 casas e remover zeros esconde esse ruído e mostra `0,3`. Usamos ` ` (espaço não separável) para que `1 000` nunca fique partido entre duas linhas.

> Numa app multilingue usaríamos o pacote `intl` (`NumberFormat.decimalPattern('pt_PT')`). Aqui fizemos à mão para perceber o que acontece por dentro.

---

## Capítulo 8 — O tema: Material 3 e modo escuro

### 8.1 Teoria: o sistema de cores do Material 3

O Material 3 não pede que escolhas dez cores. Escolhes **uma cor-semente** e o algoritmo (HCT — *Hue, Chroma, Tone*) gera uma paleta tonal completa com **pares de contraste garantido**:

| Papel | Uso nesta app |
|---|---|
| `primary` / `onPrimary` | botão de trocar |
| `primaryContainer` / `onPrimaryContainer` | pastilhas com o símbolo (`km`) |
| `secondaryContainer` / `onSecondaryContainer` | cartão do resultado (destaque) |
| `surface`, `surfaceContainerHigh/Highest` | fundo, cartões, selectores |
| `onSurfaceVariant` | textos secundários |

A regra de ouro: **um texto sobre `X` usa sempre `onX`**. Assim o contraste está correcto em claro *e* em escuro sem pensares nisso.

### 8.2 O código

```dart
abstract final class AppTheme {
  static const Color seed = Color(0xFF4F46E5); // índigo

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero,
      ),
      bottomSheetTheme: const BottomSheetThemeData(showDragHandle: true),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      // ...
    );
  }
}
```

- `abstract final class` (Dart 3) — não se pode instanciar nem estender: é só um “saco” de funções estáticas.
- Os **temas de componentes** (`cardTheme`, `inputDecorationTheme`…) definem o estilo **uma vez**. Os widgets ficam limpos: um simples `Card(...)` já sai com cantos de 28 px e sem sombra.
- `elevation: 0` + cor de superfície — o Material 3 prefere **separar por cor tonal** em vez de sombras.

Experimenta mudar `seed` para `Colors.teal` e corre a app: toda a interface muda de forma coerente.

---

## Capítulo 9 — Widgets reutilizáveis

### 9.1 `CategorySelector` — `SegmentedButton`

```dart
return LayoutBuilder(
  builder: (context, constraints) {
    final showIcons = constraints.maxWidth >= 420;

    return SegmentedButton<UnitCategory>(
      showSelectedIcon: false,
      segments: [
        for (final category in UnitCategory.values)
          ButtonSegment(
            value: category,
            icon: showIcons ? Icon(category.icon) : null,
            label: Text(category.label, maxLines: 1, softWrap: false),
          ),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  },
);
```

- **`for` dentro de listas** (*collection for*) gera um segmento por valor do enum. Uma categoria nova aparece automaticamente.
- `selected` é um **`Set`** porque o `SegmentedButton` também suporta selecção múltipla.
- **`LayoutBuilder`** dá-nos o espaço disponível. Num telemóvel estreito, “Comprimento” com ícone partia-se em duas linhas; escondemos os ícones abaixo de 420 px. É *design responsivo* ao nível do componente.

### 9.2 `UnitSelector` — *bottom sheet* e `Future`

Em vez de um `DropdownButton` minúsculo, mostramos um botão grande que abre uma folha inferior com a lista completa.

<img src="screenshots/picker.png" width="240"/>

```dart
Future<void> _openPicker(BuildContext context) async {
  final chosen = await showModalBottomSheet<Unit>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _UnitPickerSheet(units: units, selected: unit),
  );
  if (chosen != null && chosen != unit) onChanged(chosen);
}
```

**Teoria — navegação com resultado:** `showModalBottomSheet<Unit>` empurra uma nova *rota* e devolve um `Future<Unit?>`. Dentro da folha, `Navigator.pop(context, unit)` fecha-a **e** devolve a unidade. Se o utilizador fechar arrastando, recebemos `null`. O `await` deixa-nos escrever este fluxo assíncrono como se fosse sequencial.

A pastilha com o símbolo esconde uma lição de *layout*:

```dart
// Um Container com `alignment` expande-se para ocupar todo o espaço.
// Sem `alignment`, ajusta-se ao conteúdo.
return Container(
  constraints: const BoxConstraints(minWidth: 44, minHeight: 40),
  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
  decoration: BoxDecoration(
    color: scheme.primaryContainer,
    borderRadius: BorderRadius.circular(12),
  ),
  child: Text(symbol, textAlign: TextAlign.center, ...),
);
```

> **A regra de ouro do layout em Flutter:** *as restrições descem, os tamanhos sobem, o pai define a posição.* Dentro de uma `Row` a pastilha recebe largura “infinita” e encolhe ao texto; dentro de `ListTile.leading` recebe “até à largura toda” — e um `Container` com `alignment` aceita a oferta e ocupa tudo. Durante o desenvolvimento deste capítulo foi exactamente isso que aconteceu: a lista de unidades apareceu com os nomes espremidos letra a letra na margem direita. Retirar `alignment` resolveu.

### 9.3 `MeasureCard` — composição

O mesmo widget desenha o cartão “De” e o cartão “Para”. O que muda é o que lhe passamos:

```dart
class MeasureCard extends StatelessWidget {
  const MeasureCard({
    super.key,
    required this.label,
    required this.child,      // TextField OU ResultDisplay
    required this.unit,
    required this.units,
    required this.onUnitChanged,
    this.highlighted = false, // cartão do resultado em cor de destaque
    this.trailing,            // botão copiar (opcional)
  });
  // ...
  Row(children: [
    Text(label.toUpperCase(), ...),
    const Spacer(),
    ?trailing,                // Dart 3.8: só insere se não for null
  ]),
```

**Teoria — composição em vez de herança:** em Flutter não se cria `ResultCard extends InputCard`. Cria-se um widget genérico que aceita outros widgets (`child`, `trailing`) como parâmetros. O `?trailing` é um **elemento null-aware** (Dart 3.8): antes escrevia-se `if (trailing != null) trailing!`.

### 9.4 `ResultDisplay` — animação implícita

```dart
AnimatedSwitcher(
  duration: const Duration(milliseconds: 220),
  transitionBuilder: (child, animation) => FadeTransition(
    opacity: animation,
    child: SlideTransition(
      position: Tween(begin: const Offset(0, 0.15), end: Offset.zero)
          .animate(animation),
      child: child,
    ),
  ),
  child: Align(
    key: ValueKey(text),          // ← o segredo
    alignment: Alignment.centerLeft,
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, style: style, maxLines: 1),
    ),
  ),
)
```

- O `AnimatedSwitcher` anima quando o filho **muda de identidade**. Como o tipo é sempre `Align`, usamos uma **`ValueKey(text)`**: texto diferente → chave diferente → widget “novo” → o número antigo desvanece e o novo sobe.
- `FittedBox(scaleDown)` encolhe números enormes em vez de os cortar com “…”.
- `SizedBox(height: 56)` à volta reserva espaço fixo: a interface **não salta** enquanto anima.

---

## Capítulo 10 — O ecrã principal

### 10.1 O estado

```dart
class _ConverterScreenState extends State<ConverterScreen> {
  static const _converter = Converter();

  final _inputController = TextEditingController(text: '1');

  UnitCategory _category = UnitCategory.length;
  late Unit _from = _category.units[0];
  late Unit _to = _category.units[1];
  double _swapTurns = 0;

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }
```

- **`TextEditingController`** dá-nos acesso ao texto e permite alterá-lo (ex.: botão limpar). Começa com `'1'` para que a app mostre logo um exemplo útil (“1 m = 0,001 km”) em vez de um ecrã vazio.
- **`late`** permite inicializar `_from` a partir de `_category` (outro campo).
- **`dispose`** — tudo o que cria *listeners* ou recursos (controllers, animações, streams) tem de ser libertado, senão há fugas de memória.

### 10.2 Valores derivados

```dart
String get _rawInput => _inputController.text;
double? get _input => parseNumber(_rawInput);
bool get _hasError => _rawInput.trim().isNotEmpty && _input == null;

double? get _result {
  final value = _input;
  return value == null ? null : _converter.convert(value, _from, _to);
}
```

Repara em `final value = _input;`: copiar para uma variável local permite ao Dart **promover** o tipo de `double?` para `double` depois do teste a `null` (*type promotion*). Com o getter directamente, isso não funcionaria.

### 10.3 Acções

```dart
void _onCategoryChanged(UnitCategory category) {
  setState(() {
    _category = category;
    _from = category.units[0];
    _to = category.units[1];
  });
}

void _swapUnits() {
  setState(() {
    final previousFrom = _from;
    _from = _to;
    _to = previousFrom;
    _swapTurns += 0.5; // meia volta na animação
  });
}

Future<void> _copyResult() async {
  final result = _result;
  if (result == null) return;
  final text = '${formatNumber(result)} ${_to.symbol}';
  await Clipboard.setData(ClipboardData(text: text));
  if (!mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('Copiado: $text')));
}
```

- **`if (!mounted) return;`** — depois de um `await`, o ecrã pode já ter sido fechado. Usar `context` nesse caso é um erro; o *lint* `use_build_context_synchronously` lembra-nos disso.
- **`..` (cascata)** — chama dois métodos sobre o mesmo objecto sem repetir `ScaffoldMessenger.of(context)`.
- Porque não `(_from, _to) = (_to, _from)`? Atribuições com *patterns* (records do Dart 3) só funcionam com **variáveis locais**, não com campos. O analisador avisa-nos — e por isso usamos uma variável temporária.

### 10.4 O `build`

O esqueleto:

```dart
Scaffold(
  appBar: AppBar(title: ..., actions: [botão do tema]),
  body: SafeArea(
    child: GestureDetector(              // tocar fora fecha o teclado
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Center(
        child: ConstrainedBox(            // máx. 560 px em tablets/desktop
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(children: [
            pergunta, CategorySelector,
            MeasureCard('De',  child: TextField),
            botão trocar (AnimatedRotation),
            MeasureCard('Para', child: ResultDisplay, trailing: copiar),
            taxa de referência,
          ]),
        ),
      ),
    ),
  ),
)
```

- **`SafeArea`** evita o *notch* e a barra de gestos.
- **`ListView`** em vez de `Column` dentro de `SingleChildScrollView`: faz *scroll* quando o teclado aparece e é mais simples.
- **`ConstrainedBox(maxWidth: 560)`** — num ecrã de 1920 px, cartões de ponta a ponta são difíceis de ler. Esta é a forma mais simples de *responsividade*.

O campo de texto:

```dart
TextField(
  controller: _inputController,
  keyboardType: const TextInputType.numberWithOptions(decimal: true),
  inputFormatters: [
    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
  ],
  style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
  decoration: InputDecoration(
    hintText: '0',
    errorText: _hasError ? 'Número inválido' : null,
    suffixIcon: _rawInput.isEmpty ? null : IconButton(
      tooltip: 'Limpar',
      icon: const Icon(Icons.close_rounded),
      onPressed: () => setState(_inputController.clear),
    ),
  ),
  onChanged: (_) => setState(() {}),
)
```

Três camadas de defesa contra entradas más:

1. **teclado numérico** — o utilizador quase não consegue escrever letras;
2. **`inputFormatters`** — mesmo colando texto, só passam dígitos, `.`, `,` e espaços;
3. **`errorText`** — para casos como `1,2,3`, uma mensagem clara em vez de um *crash*.

`onChanged: (_) => setState(() {})` parece estranho mas é intencional: o texto já está no controller; só pedimos ao Flutter para reconstruir, e os *getters* recalculam o resultado. É a **conversão ao vivo**.

O botão de trocar:

```dart
AnimatedRotation(
  turns: _swapTurns,                   // 0 → 0.5 → 1.0 …
  duration: const Duration(milliseconds: 300),
  curve: Curves.easeOutBack,           // passa ligeiramente e volta: "mola"
  child: IconButton.filled(
    tooltip: 'Trocar unidades',
    icon: const Icon(Icons.swap_vert_rounded),
    onPressed: _swapUnits,
  ),
)
```

**Teoria — animações implícitas:** widgets `Animated*` (`AnimatedRotation`, `AnimatedContainer`, `AnimatedOpacity`…) animam sozinhos sempre que um parâmetro muda. Não há `AnimationController` para gerir. Usa-os por omissão; passa a animações explícitas só quando precisares de controlo fino (repetir, pausar, sincronizar).

---

## Capítulo 11 — O ponto de entrada: `main.dart`

```dart
void main() => runApp(const UnitConverterApp());

class UnitConverterApp extends StatefulWidget {
  const UnitConverterApp({super.key});
  @override
  State<UnitConverterApp> createState() => _UnitConverterAppState();
}

class _UnitConverterAppState extends State<UnitConverterApp> {
  ThemeMode _themeMode = ThemeMode.system;

  bool get _isDark {
    if (_themeMode == ThemeMode.system) {
      final platform = WidgetsBinding.instance.platformDispatcher;
      return platform.platformBrightness == Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }

  void _toggleTheme() {
    setState(() => _themeMode = _isDark ? ThemeMode.light : ThemeMode.dark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Conversor de Medidas',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _themeMode,
      home: ConverterScreen(isDark: _isDark, onToggleTheme: _toggleTheme),
    );
  }
}
```

Este é o exemplo mais claro de **elevar o estado**: o botão está no `AppBar` do `ConverterScreen`, mas o tema afecta o `MaterialApp` inteiro. Por isso o estado vive no topo e desce como `isDark` + `onToggleTheme`.

`ThemeMode.system` faz a app seguir o telemóvel logo no arranque; o botão substitui essa escolha.

> Em apps maiores, passar callbacks por muitos níveis torna-se cansativo (*prop drilling*). É aí que entram `InheritedWidget`, `provider`, `riverpod` ou `bloc`. Para dois níveis, um callback é a solução certa.

---

## Capítulo 12 — Testes

```bash
flutter test
```

### 12.1 Testes unitários (`test/converter_test.dart`)

Testam a lógica sem interface. Correm em milissegundos:

```dart
test('comprimento', () {
  expect(converter.convert(1, unit('km'), unit('m')), 1000);
  expect(converter.convert(1, unit('mi'), unit('km')), closeTo(1.609344, 1e-9));
});

test('categorias diferentes devolvem null', () {
  expect(converter.convert(1, unit('m'), unit('kg')), isNull);
});
```

Usa-se **`closeTo`** para números decimais porque a vírgula flutuante raramente é exacta.

### 12.2 Testes de widgets (`test/widget_test.dart`)

Montam a app num ambiente simulado e interagem com ela como um utilizador:

```dart
testWidgets('o botão trocar inverte as unidades', (tester) async {
  await tester.pumpWidget(const UnitConverterApp());
  await tester.enterText(find.byKey(const Key('input')), '2');
  await tester.tap(find.byKey(const Key('swap')));
  await tester.pumpAndSettle();             // espera as animações acabarem

  expect(find.text('2 000'), findsOneWidget);   // 2 km = 2 000 m
});
```

- `pumpWidget` — constrói a árvore;
- `enterText` / `tap` — simulam o utilizador;
- `pump` — avança um frame; `pumpAndSettle` — avança até não haver animações;
- `find.byKey` — por isso demos `Key('input')` e `Key('swap')` aos widgets.

O teste que vinha com o projecto (“Counter increments”) era o *template* do `flutter create` e falhava desde o primeiro dia. Agora há **13 testes** e todos passam.

---

## Capítulo 13 — Princípios de UI/UX aplicados

| Princípio | Antes | Agora |
|---|---|---|
| **Prevenir erros** em vez de os reportar | Podia escolher metros → libras | Só aparecem unidades da mesma categoria |
| **Feedback imediato** | Botão “Convert” | Resultado actualiza a cada tecla, com animação |
| **Hierarquia visual** | Rótulos de 24 px maiores que os valores | O número é o maior elemento; rótulos pequenos em maiúsculas |
| **Agrupar o que está relacionado** (lei da proximidade) | Campos soltos | Valor + unidade dentro do mesmo cartão |
| **Destacar o objectivo** | Resultado em texto cinzento no fundo | Cartão do resultado com cor de destaque |
| **Alvos de toque ≥ 48 px** | Setas de dropdown pequenas | Selectores com 56 px de altura e área inteira clicável |
| **Reduzir passos** | Escrever → escolher → escolher → carregar | Valor e unidades já preenchidos; trocar com 1 toque; copiar com 1 toque |
| **Linguagem consistente** | Mistura de inglês/português, gralhas (“Pleaser”) | Tudo em português, frases curtas |
| **Formato local** | `1500.0` | `1 500` e `0,001` |
| **Acessibilidade** | Sem tooltips | `tooltip` em todos os botões de ícone (lidos pelos leitores de ecrã), contraste garantido pelo M3 |
| **Conforto visual** | Só tema claro | Claro/escuro, segue o sistema |
| **Contexto** | — | “1 m = 0,001 km” por baixo, para perceber a escala |

---

## Capítulo 14 — Exercícios

1. **Temperatura.** Adiciona Celsius, Fahrenheit e Kelvin. Vais descobrir que o fator `toBase` não chega: °F = °C × 9/5 **+ 32** é uma conversão *afim*, não linear. Sugestão: dá a `Unit` duas funções, `toBaseFn` e `fromBaseFn`.
2. **Mais categorias.** Área (m², ha, acres) e velocidade (km/h, m/s, nós). Repara que só tocas em `unit.dart`.
3. **Lembrar a última conversão.** Usa o pacote `shared_preferences` para guardar categoria, unidades e valor, e restaurá-los no arranque.
4. **Histórico.** Mostra as últimas 5 conversões numa lista por baixo; um toque repõe-na.
5. **Internacionalização.** Usa `flutter_localizations` + ficheiros `.arb` para ter a app em português e inglês, e o pacote `intl` para formatar números conforme o idioma.
6. **Layout em tablet.** Com `LayoutBuilder`, acima de 720 px mostra os cartões “De” e “Para” lado a lado, com o botão de trocar no meio a rodar na horizontal.
7. **Teste de golden.** Escreve um teste com `matchesGoldenFile` para detectar alterações visuais acidentais.

---

### Como correr

```bash
flutter pub get
flutter run            # escolhe o dispositivo
flutter test           # 13 testes
flutter analyze        # sem avisos
```
