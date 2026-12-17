# Foxberry: próbka Markdown

Ten plik pokazuje wszystkie elementy, które koloruje motyw Foxberry dla podglądów Markdown
(mddog: `mdd demo.md`). Foxberry to **jasny Nord z jednym ciepłym akcentem**: kolor niesie
*znaczenie*, a strukturę buduje typografia. Akcent foxberry pojawia się tylko tam, gdzie coś
zaznaczasz albo kończysz, na przykład w pasku cytatu, przy odhaczonym zadaniu albo w zaznaczeniu
tekstu myszą.

W tekście bywa **pogrubienie**, *kursywa*, ***oba naraz***, ~~przekreślenie~~, `kod w linii`,
<mark>wyróżnienie markerem</mark>, skrót klawiszowy <kbd>⌘</kbd> + <kbd>K</kbd>,
[link do strony Nord](https://www.nordtheme.com) i przypis[^paleta].

## Nagłówki

Nagłówki od drugiego do szóstego poziomu, jeden pod drugim. Szósty jest celowo cichszy.

### Trzeci poziom: sekcja w rozdziale

#### Czwarty poziom: podsekcja

##### Piąty poziom: akapit z tytułem

###### Szósty poziom: uwaga na marginesie

## Listy

Lista nienumerowana z zagnieżdżeniem:

- Ghostty i kitty: ten sam jasny motyw terminala
    - tło `#E5E9F0`, tekst `#3B4252`
    - zaznaczenie w kolorze foxberry
- Neovim, Zed i VS Code: edytory na jaśniejszym papierze
- Typst i Reveal.js: slajdy i dokumenty

Lista numerowana:

1. Wybierz paletę Nord.
2. Przyciemnij akcenty do kontrastu około 4:1.
3. Dodaj jeden ciepły kolor spoza Nordu.

Lista zadań:

- [x] motyw dla Ghostty i kitty
- [x] motyw dla Neovim i Zed
- [x] slajdy Typst w trzech stylach
- [x] motyw ciemny dla mddog
- [ ] wydanie 3.0

## Cytat

> Kolor tylko dla znaczenia, typografia dla struktury.
>
> Cytat może mieć kilka akapitów, a pasek z lewej strony ma kolor akcentu.

## Alerty

> [!NOTE]
> Notatka: informacja, którą warto znać, nawet przy szybkim czytaniu.

> [!TIP]
> Wskazówka: `r` w podglądzie przeładowuje motyw, a `T` pozwala porównać go z wbudowanymi.

> [!IMPORTANT]
> Ważne: motyw mddog przyjmuje tylko kolory w zapisie `#rrggbb`.

> [!WARNING]
> Ostrzeżenie: kolory składni mają kontrast około 4:1, więc na projektorze warto je sprawdzić.

> [!CAUTION]
> Uwaga: `make export` nadpisuje katalog `themes/` zawartością `~/.config`.

## Tabela

| Rola             | Nord      | Foxberry  | Kontrast |
|------------------|-----------|-----------|---------:|
| słowa kluczowe   | `#81A1C1` | `#5374B3` |    4.1:1 |
| ciągi znaków     | `#A3BE8C` | `#4E8044` |    4.2:1 |
| liczby           | `#B48EAD` | `#986393` |    4.1:1 |
| funkcje          | `#88C0D0` | `#287F92` |    4.1:1 |
| komentarze       | `#616E88` | `#6A7488` |    4.2:1 |
| akcent foxberry  | `#C68B9D` | `#A35E75` |    3.9:1 |

## Kod

Python, z komentarzem, ciągiem znaków, liczbą i nazwą funkcji:

```python
from dataclasses import dataclass


@dataclass
class Color:
    name: str
    hex: str

    def contrast(self, other: "Color") -> float:
        """Współczynnik kontrastu WCAG między dwoma kolorami."""
        a, b = sorted((self.luminance(), other.luminance()), reverse=True)
        return (a + 0.05) / (b + 0.05)  # 1.0 … 21.0


FOXBERRY = Color("foxberry", "#A35E75")
```

Rust:

```rust
fn mix(a: [u8; 3], b: [u8; 3], p: f32) -> [u8; 3] {
    let mut out = [0u8; 3];
    for i in 0..3 {
        out[i] = (a[i] as f32 * p + b[i] as f32 * (1.0 - p)).round() as u8;
    }
    out // tint(badge, 25%)
}
```

TypeScript:

```typescript
const palette = {
  background: "#E5E9F0",
  accent: "#A35E75",
} as const;

export function badge(label: string, tone: keyof typeof palette = "accent"): string {
  return `<span style="background:${palette[tone]}">${label}</span>`;
}
```

Powłoka:

```bash
# eksport motywów z własnej konfiguracji i kontrola
cd ~/WORK/FOXBERRY && make export && make check
mdd demo.md
```

JSON (klucze i wartości):

```json
{
  "name": "Foxberry",
  "appearance": "light",
  "accents": ["#5374B3", "#4E8044", "#A35E75"],
  "contrast": 4.1,
  "dark": false
}
```

HTML (znaczniki i atrybuty):

```html
<div class="window" data-style="desk">
  <h1>Foxberry</h1>
  <!-- trzy kropki okna -->
</div>
```

Diff:

```diff
 [colors]
-selection-background = #d8dee9
+selection-background = #d9bec6
 selection-foreground = #2e3440
```

## Matematyka

Wzór w linii: kontrast to $C = \frac{L_1 + 0.05}{L_2 + 0.05}$, gdzie $L_1 \ge L_2$.

Wzór wystawiony:

$$
L = 0.2126\,R + 0.7152\,G + 0.0722\,B
$$

## Diagram

```mermaid
flowchart LR
    P[palette.py] --> C[~/.config]
    C --> E[make export]
    E --> T[themes/]
    T --> R[README i zrzuty]
```

## Linia pozioma

Nad linią.

---

Pod linią.

[^paleta]: Pełna paleta jest w `palette.py`, a jej opis w `docs/PALETTE.md`.
