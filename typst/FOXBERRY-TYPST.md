# Foxberry dla Typst: prezentacje (Touying) i dokumenty

Instrukcja dla agenta, który przygotowuje wykłady w Typst (sekcje 1–10) oraz skrypty i instrukcje laboratoryjne (sekcja 11). Foxberry to jasny wariant palety Nord z akcentem marki **foxberry** (przygaszony róż). Motyw daje kolory, typografię, układ slajdu, callouty i środowiska matematyczne. Treść, strukturę i język określają osobne wytyczne (np. `wyklad-opowiesc`, `wytyczne-jazykowe`).

Jeśli źródłem wykładu jest `.qmd`, przeczytaj `reveal/FOXBERRY-REVEAL.md` i użyj konwertera z `typst/quarto/` (opis w `typst/README.md`). Ten przewodnik dotyczy pisania od razu w Typst.

## 1. Import

Motyw jest zainstalowany jako lokalny pakiet. Nie kopiuj `foxberry.typ` do katalogu wykładu i nie zmieniaj go:

```typst
#import "@local/foxberry:0.1.0": *
```

Jeśli pakietu nie ma (błąd `package not found`), skopiuj `foxberry.typ`, `core.typ`, `doc.typ`, `Foxberry.tmTheme` i katalog `vendor/` obok wykładu i importuj `"foxberry.typ"`. Poprawki potrzebne tylko w jednym wykładzie wpisuj w pliku wykładu, nie w motywie.

## 2. Kompilacja

```sh
typst compile wyklad.typ
typst watch   wyklad.typ   # przebudowa przy każdym zapisie
typst compile --input palette=nightberry wyklad.typ wyklad-nightberry.pdf   # Nightberry, ciemne slajdy (tylko styl quiet)
```

- Motyw używa czcionek zainstalowanych w systemie: **Fira Sans Condensed** (Regular, Italic, SemiBold, SemiBoldItalic), **Fira Math** i **Iosevka SS04**. Fira w wersji z Google Fonts (`.ttf`).
- **Fira Sans Extra Condensed nie może być zainstalowana.** Jej pliki kursywy podają tę samą szerokość co Condensed i Typst bierze je do zwykłej kursywy. Gdy kursywa wygląda na zbyt wąską, sprawdź osadzone czcionki: `pdffonts wyklad.pdf` powinien pokazać tylko `FiraSansCondensed-*`, `FiraMath-Regular` i `Iosevka-SS04*`.
- Gdy wykład importuje plik z katalogu nadrzędnego (`../coś.typ`), dodaj `--root ..`.
- **Ostrzeżenie `detecting slide content overflow at page N` to błąd do poprawienia**, nie informacja. Treść slajdu N wychodzi poza stronę. Przed oddaniem pracy kompilacja ma przejść bez żadnego ostrzeżenia.
- Touying wykrywa tylko przepełnienie **w pionie**. Rysunek szerszy niż slajd wychodzi za prawy margines bez ostrzeżenia; to widać dopiero na podglądzie (sekcja 10). Tabeli z kolumnami `auto` to nie grozi: Typst zwęża kolumny i zawija tekst do szerokości akapitu. Przepełnić może tylko tabela ze stałymi szerokościami (`columns: (300pt, …)`) albo z długim wzorem lub kodem, których nie da się złamać.

## 3. Szkielet

```typst
#import "@local/foxberry:0.1.0": *
#import "@preview/cetz:0.4.2"        // tylko gdy są rysunki

#show: foxberry.with(
  lang: "pl",                          // "pl" (domyślnie) albo "en": nazwy środowisk, twarde spacje
  aspect: "16-9",                      // albo "16-10"
  style: "quiet",                      // "quiet" (domyślnie, wykład), "vivid" (wystąpienie popularnonaukowe) albo "desk" (okna jak na pulpicie)
  shadow: "soft",                      // tylko desk: "soft" (domyślnie, rozmyty cień) albo "layers" (trzy stopnie, zapas)
  config-info(
    title: [Kryptografia postkwantowa],
    subtitle: [Kraty i problem LWE],
    author: [Imię Nazwisko],
  ),
)

#title-slide()

= 1. Kraty

Jedno, dwa zdania wprowadzenia do rozdziału (pokażą się na slajdzie rozdziału).

== Czym jest krata?

Treść slajdu.
```

- W `config-info` podawaj tylko pola, które mają treść. Puste pole (np. `author: []`) zatrzymuje kompilację błędem Touying; brakującego autora po prostu pomiń.
- `=` zaczyna rozdział: osobny slajd z tytułem w kolorze foxberry i tekstem wprowadzenia. Numer rozdziału wpisuj w tytule („1. Kraty”). Nazwa rozdziału pokazuje się w pasku u dołu.
- `==` zaczyna slajd. Tytuł slajdu ma linię foxberry.
- `===` to nagłówek wewnątrz slajdu (półgruby, o 10% większy od tekstu, bez koloru, linii i tła), `====` to szary półgruby wiersz. Nie koloruj nagłówków i nie zamykaj ich w pudełkach: kolor oznacza rolę, a pudełko treść. Używaj ich do podziału treści slajdu, nie do tytułów slajdów.
- Slajd ma stałą wysokość 600 pt. Szerokość: 1067 pt (16:9) albo 960 pt (16:10).

**Styl.** `style: "quiet"` to styl wykładu i wszystkie zasady poniżej opisują przede wszystkim jego. `style: "vivid"` jest na wystąpienia popularnonaukowe:
- pudełka mają przyciemnione tło w kolorze roli i zaokrąglone rogi, callouty mają okrągłą ikonę przed tytułem;
- `===`, znaczniki list i numery są niebieskie, tytuły slajdów grube, z krótką lisią kreską;
- slajd rozdziału ma lisie tło, a strona tytułowa pasek palety u dołu;
- środowiska mają kolor według rodzaju (definicja niebieska, twierdzenie fioletowe, przykład zielony, uwaga brązowa);
- karty pokazują kolory tożsamości z `tones` (patrz zasada 2 w rozdziale 6).

**Nightberry (paleta ciemna).** `typst compile --input palette=nightberry` daje ciemne slajdy w stylu quiet (ciemny Nord z terminali: tło `#2E3440`, akcenty to oryginalne pastele Norda, plakietki to pastele z ciemnym tekstem). Paletę wybiera się przy kompilacji, nie w pliku, więc ten sam wykład daje oba PDF-y i żaden slajd nie zmienia układu. Z `vivid`, `desk` i dokumentami Nightberry kończy się błędem. Kolorów nie wpisuj ręcznie (`rgb("#…")`): nazwane kolory motywu (`muted`, `blue`, `fox`…) same zmieniają się w Nightberry, a wpisany kolor zostałby jasny.

`style: "desk"` przenosi na slajdy wygląd pulpitu Foxberry: zamiast linii są powierzchnie.
- każde pudełko jest oknem: jaśniejszy papier, cienka ramka, zaokrąglone rogi i miękki cień. Cień jest rozmyty (pakiet shadowed w `vendor/`); `shadow: "layers"` wraca do trzech przezroczystych stopni, gdyby nowa wersja Typst popsuła rozmycie;
- tytuł slajdu stoi na szarym pasku tytułu, pasek stanu to pas papieru z nazwą rozdziału w kolorze frost (jak katalog w prompcie) i numerem strony pogrubionym na niebiesko;
- callouty mają przyciemniony pasek tytułu w kolorze roli, który rzuca cień na treść; callout bez tytułu ma tylko kółko z ikoną przed tekstem;
- tytuły kart są pigułkami, a one i plakietki (`badge`) mają kolory rozjaśnione do 60%;
- kod ma numery wierszy i zakładkę języka, nagłówek tabeli rzuca cień na pierwszy wiersz;
- tekst jest o stopień jaśniejszy niż w quiet (Nord 2), kod w tekście nie ma tła, a `####` to mała etykieta z rozstrzelonych wersalików, jak w panelu bocznym edytora;
- nazwy środowisk mają kolor według rodzaju (definicja frost, twierdzenie niebieskie, przykład zielony, uwaga foxberry), wzory wystawione zostają gołe;
- strona tytułowa i slajd rozdziału mają trzy kropki okna w kolorze foxberry (jedyny akcent marki), a autor stoi w szarej pigułce w prawym dolnym rogu strony tytułowej;
- na slajdzie rozdziału opis jest w kolorze tekstu, więc hasła, które autor wyszarza (`#text(muted)[…]`), stoją stopień niżej.

Wszystkie trzy style mają te same funkcje, rozmiary tekstu i odstępy, więc zmiana stylu prawie niczego nie przesuwa. Dwa wyjątki w desk mogą złamać wiersz inaczej: kod w tekście jest o 4% większy (żeby wysokość małych liter zgadzała się z Fira Sans Condensed), a `####` jest mniejszy. Treść piszesz tak samo; zmieniasz tylko `style`.

## 4. Elementy

| Element | Kiedy | Składnia |
|---|---|---|
| `definition` | nowe pojęcie | `#definition(title: [krata])[…]` |
| `theorem`, `lemma`, `corollary` | twierdzenie, lemat, wniosek | `#theorem(title: [Regev], label: <thm-regev>)[…]` |
| `proof` | dowód lub szkic dowodu, zaraz po twierdzeniu | `#proof[…]`, `#proof(title: [szkic])[…]` |
| `example` | przykład liczbowy, ćwiczenie | `#example[…]` |
| `remark` | uwaga poboczna | `#remark[…]` |
| `note` | informacja, kontekst | `#note([Tytuł])[…]`, tytuł może być `none` |
| `tip` | dobra praktyka | `#tip([Tytuł])[…]` |
| `warning` | ostrzeżenie, częsty błąd | `#warning([Tytuł])[…]` |
| `caution` | ryzyko, ograniczenie | `#caution([Tytuł])[…]` |
| `important` | zagrożenie, atak, rzecz krytyczna | `#important([Tytuł])[…]` |
| `takeaway` | jedno zdanie do zapamiętania, na końcu slajdu | `#takeaway[…]` |
| `cards` | 2–3 równoległe pojęcia, warianty, opcje obok siebie (wszystkie paski niebieskie) | `#cards([*Tytuł* treść], [*Tytuł* treść])` |
| `cards(tones:)` | za i przeciw: zielony pasek „za”, czerwony „przeciw” | `#cards(tones: ("pro", "con"), [*Za* …], [*Przeciw* …])` |
| `cards(tones:)` z nazwami palety | warianty z kolorem tożsamości: widać go w vivid, w quiet karty zostają niebieskie | `#cards(tones: ("blue", "frost", "purple"), [*Wiedza* …], [*Posiadanie* …], [*Cecha* …])` |
| `stats` | slajd „w liczbach”: duże liczby z krótkim podpisem, pudełka równej wysokości | `#stats(("blue", [6], [cyfr w kodzie]), ("frost", [30 s], [ważności kodu]))`; kolor widać tylko w vivid |
| `badge` | etykieta w linii tekstu: status, wersja, norma | `#badge[beta]`, `#badge(tone: "green")[FIDO2]`; `tone`: `blue`, `frost`, `green`, `yellow`, `orange`, `red`, `purple`, `fox` |
| `source` | źródło, przypis bibliograficzny, na dole slajdu | `#source[…]` |
| `figure-full` | rysunek na całą wolną wysokość slajdu | `#figure-full(image("x.svg"))` |
| `screenshot` | zrzut ekranu albo zdjęcie z białym tłem: cienka ramka i zaokrąglenie, bez marginesu | `#screenshot(image("login.png", width: 80%))` |
| `figure-panel` | szare tło pod rysunkiem, gdy kilka rysunków stoi obok siebie | `#grid(columns: (1fr, 1fr), gutter: 1em, figure-panel(cetz.canvas(…)), figure-panel(cetz.canvas(…)))` |
| tabela | zestawienie | zwykłe `#table(columns: …, table.header(…), …)`; motyw nadaje styl (85% tekstu). Domyślnie kolumny `auto` (`columns: 3`): tabela ma szerokość treści i jest wyśrodkowana. Kolumny `fr` (`columns: (1fr, 1.4fr)`) rozciągają ją na szerokość akapitu; tylko gdy w komórkach są zdania, które muszą się zawijać. Za wysoką tabelę zmniejsz punktowo: `#text(.8em, table(…))` |

- Na jednym slajdzie **najwyżej dwa pudełka** (callout, środowisko, takeaway). Więcej pudełek to już kakofonia; podziel slajd.
- `takeaway` występuje najwyżej raz na slajdzie i zawsze na końcu.
- `*pogrubienie*` jest półgrube i zostaje w kolorze tekstu. Nie koloruj pojedynczych słów, chyba że kolor niesie znaczenie (np. `#text(red)[atak]`).

## 5. Środowiska matematyczne

- Twierdzenie, lemat i wniosek mają **wspólną numerację** (jak w LaTeX-u z amsthm). Definicje i przykłady mają osobne liczniki. `numbered: false` wyłącza numer.
- Liczniki nie przyrastają przy krokach `#pause`.
- **Środowiska nie mają koloru.** To szare pudełko, węższe od akapitu, z tekstem w rozmiarze akapitu (to treść, nie komentarz) i z tytułem w pierwszym wierszu („**Twierdzenie 1 (Regev).**”); twierdzenia, lematy i wnioski są kursywą, a dowód nie ma pudełka. Nie koloruj ich i nie zamieniaj na callouty: kolory należą do calloutów (komentarzy), a kolorowe twierdzenie obok calloutu w tym samym kolorze sugeruje związek, którego nie ma.
- Odsyłacz: nadaj środowisku `label: <thm-regev>`, a w tekście napisz `#thm-ref(<thm-regev>)`. Wynik: „Twierdzenie 2” jako link.
- **Polska odmiana:** `#thm-ref(<x>)` daje zawsze mianownik. W zdaniu odmieniaj rzeczownik sam i bierz tylko numer: `na mocy twierdzenia #thm-ref(<thm-regev>, name: false)`.
- Wzory: `$…$` w linii, `$ … $` (ze spacjami) jako osobny wiersz. Wzory są fioletowe; tak ma być.

## 6. Kolory

Import motywu udostępnia nazwy kolorów. **Nazwy `blue`, `green`, `red`, `orange`, `yellow`, `purple` po imporcie oznaczają kolory Foxberry**, nie domyślne kolory Typst.

| Nazwa | Do czego |
|---|---|
| `ink`, `ink-2`, `muted`, `subtle` | tekst, tekst drugorzędny, szary opis, znaczniki list |
| `bg`, `surface`, `surface-2`, `border` | tło slajdu, tło pudełek, tło nagłówka tabeli, linie |
| `blue`, `frost`, `green`, `yellow`, `orange`, `red`, `purple`, `fox` | tekst w kolorze akcentu (kontrast ≥ 4.5:1) |
| `blue-bright`, `frost-bright`, `green-bright`, `yellow-bright`, `orange-bright`, `red-bright`, `purple-bright`, `fox-bright` | linie, strzałki, punkty, krawędzie (nie tekst) |
| `fox-badge`, `blue-badge`, `frost-badge`, `green-badge`, `yellow-badge`, `orange-badge`, `red-badge`, `purple-badge` | jasne tło z ciemnym tekstem (odznaki) |

Zasady:

1. **Nigdy nie wpisuj kolorów szesnastkowo** (`rgb("#88C0D0")` i podobne). Pastelowe kolory Nord mają na jasnym tle kontrast poniżej 2:1. Używaj nazw z tabeli.
2. **Kolor niesie znaczenie, strukturę tworzy typografia.** Pudełko oznacza zawartość z rolą (callout, środowisko). Nagłówki `===` i `====` to sama typografia; nie otaczaj ich ramkami. Znaczniki list są szare z tego samego powodu: to struktura, nie znaczenie. Karty mają domyślnie jeden kolor, niebieski (informacja), bo równorzędne warianty mają wyglądać równo; zielony i czerwony dostają tylko „za” i „przeciw” (`tones`).
   **Kolor tożsamości** (`tones` z nazwą palety) mówi, *które* to pojęcie, a nie jak je oceniać. Wybieraj go jawnie, nigdy według kolejności kart, i trzymaj dla tego samego pojęcia w całym wykładzie (np. „posiadanie” zawsze `frost`). Na warianty bierz kolory bez oceny: `blue`, `frost`, `purple`, `fox`. Zielony, czerwony, `yellow` i `orange` już coś znaczą (za, przeciw, ostrzeżenie). W quiet kolor tożsamości się nie pokazuje, więc można go wpisać zawczasu.
3. Znaczenia trzymaj w całym wykładzie: niebieski to informacja, zielony to dobra praktyka, czerwony to atak, błąd lub zagrożenie, brązowy (`yellow`) to ostrzeżenie. Foxberry to kolor marki (tytuł, rozdziały); w treści używaj go oszczędnie.
   **Lisi kolor w strukturze to jedyny wyjątek od zasady 2.** Linia pod tytułem slajdu, tytuł i kreska strony tytułowej, tytuły rozdziałów i pole z numerem strony są w kolorze foxberry. To podpis wykładu, a nie znaczenie: pokazuje, że slajdy należą do jednej całości, i nie mówi nic o treści. Dlatego motyw ustawia je sam, a w treści lisi kolor nie zastępuje żadnego innego (callouty, karty i odznaki mają swoje kolory). Nie dodawaj lisich linii ani ramek do własnych elementów.
4. Na jednym slajdzie najwyżej 2–3 akcenty.
5. Nie przekazuj informacji **wyłącznie** kolorem. Dodaj słowo, etykietę albo kształt.

## 7. Kroki (`#pause`)

```typst
Pierwsza myśl. #pause
Druga myśl, pokazana w następnym kroku.

#uncover("2-")[widoczne od kroku 2, ale miejsce zajęte od początku]
#only(3)[tylko w kroku 3, bez rezerwowania miejsca]
#alternatives[wersja A][wersja B]
#speaker-note[notatka dla prowadzącego]
```

Każdy krok to osobna strona PDF. Używaj kroków tam, gdzie kolejność odsłaniania ma znaczenie dydaktyczne (np. kolejne etapy konstrukcji), nie na każdym slajdzie.

## 8. Rysunki (CeTZ)

```typst
#import "@preview/cetz:0.4.2"

#align(center, cetz.canvas(length: 1.6cm, {
  import cetz.draw: *
  let (b1, b2) = ((2, 0.4), (0.7, 1.6))
  for i in range(-4, 5) { for j in range(-4, 5) {
    let p = (i * b1.at(0) + j * b2.at(0), i * b1.at(1) + j * b2.at(1))
    // tylko punkty w stałym oknie, więc rysunek ma stały rozmiar
    if calc.abs(p.at(0)) <= 4.5 and calc.abs(p.at(1)) <= 2.5 { circle(p, radius: .06, fill: muted, stroke: none) }
  }}
  line((0, 0), b1, stroke: 2pt + blue-bright, mark: (end: ">", fill: blue-bright))
  line((0, 0), b2, stroke: 2pt + fox-bright, mark: (end: ">", fill: fox-bright))
  content(b1, $bold(b)_1$, anchor: "north-west", padding: .1)
}))
```

- Linie, punkty, strzałki: kolory `-bright`. Wypełnienia dużych powierzchni: `surface`, `surface-2` albo `fox-badge`. Siatka i osie: `border`, `muted`.
- Kolejność kolorów serii danych: `blue-bright`, `fox-bright`, `green-bright`, `orange-bright`, `purple`, `yellow-bright`, `red-bright`. Czerwień zostaw na koniec albo na „złe” wartości.
- **Pułapka:** `#text(blue)[$x$]` zostawia wzór fioletowym, bo motyw koloruje wzory regułą `show`. Wzór w innym kolorze: `#{ show math.equation: set text(fill: blue); $x$ }`.
- Rysunek ma stały rozmiar: przytnij punkty do okna, jak wyżej, i dobierz `length` tak, żeby rysunek zmieścił się pod tytułem (wolne jest około 540 pt wysokości).
- **Tło i ramka.** Pojedynczy rysunek w kolorach motywu stoi bez ramki i bez tła: osie, punkty i wektory są w kolorach palety, więc należą do slajdu. Gdy dwa lub trzy rysunki stoją obok siebie (np. dobra i zła baza), każdy dostaje `figure-panel`; bez tła zlałyby się w jeden rysunek. Nie łącz `figure-panel` z rysunkiem, który ma własną ramkę (np. kwadrat $ZZ_q^2$). Zrzuty ekranu i zdjęcia (obce obrazy z białym tłem) idą przez `screenshot`; bez ramki ich biała krawędź tnie slajd.
- Rysunek liczony z parametrów (jak krata powyżej) jest lepszy od rysowanego punkt po punkcie: zmiana bazy w jednym miejscu zmienia cały rysunek.

## 9. Typografia

- Tekst: Fira Sans Condensed 20.4 pt, wyjustowany. Wzory: Fira Math. Kod: Iosevka SS04; w blokach 88% tekstu, w linii zielony, w rozmiarze tekstu. Zielony kod w linii nie oznacza „dobrej praktyki”.
- Blok PHP zaczynaj od `<?php` (bez zamykającego `?>`): wbudowana składnia koloruje kod dopiero po tym znaczniku, bez niego blok zostaje bez kolorów.
- Dla `lang: "pl"` motyw sam wstawia twardą spację po jednoliterowych spójnikach i przyimkach (w, z, i, o, u, a).
- Długi listing albo gęsty slajd: zmniejsz tylko ten fragment, `#[#set text(.9em) … ]`. Nie zmieniaj rozmiarów w motywie. Gdy nawet to nie wystarcza, podziel slajd.

## 10. Lista kontrolna przed oddaniem wykładu

- [ ] Kompilacja przechodzi **bez ostrzeżeń** (zwłaszcza bez `content overflow`).
- [ ] Żadnych kolorów szesnastkowych w pliku wykładu.
- [ ] Każdy rozdział (`=`) ma numer i zdanie wprowadzenia; każdy slajd (`==`) ma tytuł.
- [ ] Najwyżej dwa pudełka i jeden `takeaway` na slajdzie.
- [ ] Twierdzenia mają etykiety tam, gdzie tekst się do nich odwołuje; odwołania w zdaniu mają odmieniony rzeczownik i `name: false`.
- [ ] Rysunki używają nazw kolorów motywu.
- [ ] Obejrzyj jako PNG każdy slajd z rysunkiem lub szeroką tabelą oraz kilka pozostałych (`typst compile --pages 3 wyklad.typ podglad.png`) i sprawdź, czy nic nie wychodzi za prawy margines ani się nie nakłada.

## 11. Dokumenty: skrypty i instrukcje laboratoryjne

Ten sam import daje szablon dokumentu A4. Klocki (callouty, środowiska matematyczne, `badge`, `cards`, `takeaway`, tabele, kod) działają tak samo jak na slajdach, więc fragment wykładu przenosisz do skryptu bez zmian.

```typst
#import "@local/foxberry:0.1.0": *
#show: foxberry-doc.with(
  title: [Funkcje skrótu],
  subtitle: [Notatki do wykładu 4],
  author: [Imię Nazwisko],
  date: [grudzień 2026],
  course: [Cyberbezpieczeństwo i kryptografia],
  toc: true,
)

= Czym jest funkcja skrótu     // rozdział, numer 1
== Trzy wymagania              // podrozdział, numer 1.1
```

- `style: "quiet"` (domyślny) to biała strona do druku, `style: "desk"` wersja na ekran. `toc: true` dodaje spis treści, `chapter-break: true` zaczyna każdy rozdział od nowej strony.
- `=` i `==` są numerowane automatycznie: nie wpisuj numeru w tytuł (inaczej niż w rozdziałach slajdów, `= 1. Tytuł`).
- Rysunki i tabele, do których odwołuje się tekst, opatruj podpisem: `#figure(table(…), caption: […])`. Źródła i dygresje dawaj w przypisach (`#footnote[…]`), nie w `#source`, który jest skrojony na slajd.
- Funkcje slajdów nie działają w dokumencie: `title-slide`, `#pause` i pozostałe kroki, `figure-full`, `speaker-note`.
- Nie zmieniaj rozmiaru tekstu ani marginesów: 11 pt i kolumna 150 mm to świadomy wybór (zwięzłe notatki, nie praca dyplomowa).

Instrukcja laboratoryjna:

```typst
#show: foxberry-doc.with(
  title: [Hasła i funkcje skrótu], subtitle: [Laboratorium 4],
  solutions: sys.inputs.at("solutions", default: "false") == "true",
)

#lab-info(([Cel], […]), ([Czas], [90 minut]), ([Potrzebne], […]))

#task(title: [Efekt lawinowy], points: 3)[
  Polecenie…
  #answer(lines: 3)[Rozwiązanie, widoczne tylko w kluczu.]
]
```

- `task` numeruje zadania sam („Zadanie 1”); `points` jest opcjonalne.
- `answer(lines: n)[…]` rysuje linie do pisania; rozwiązanie w nawiasach kwadratowych pojawia się zamiast nich w kluczu. Arkusz i klucz powstają z jednego pliku: `typst compile lab.typ` i `typst compile --input solutions=true lab.typ klucz.pdf`.
- Polecenia do wpisania w terminalu dawaj w bloku kodu (```` ```sh ````), nie w tekście.

### Dokument z Markdown lub Quarto

Notatki pisane w `.md` lub `.qmd` stają się tym samym dokumentem. W nagłówku YAML: `title`, `subtitle`, `author`, `date`, `course`, `lang`, `style` (`quiet` albo `desk`), `toc`.

- **Quarto:** skopiuj `quarto/_extensions/` obok pliku `.qmd`, w nagłówku `format: foxberry-typst`, potem `quarto render notatki.qmd`.
- **Pandoc:** `pandoc notatki.md -t typst --lua-filter quarto/qmd2foxberry.lua --template quarto/template-doc.typ --syntax-highlighting=idiomatic -o notatki.typ`, z `doc.typ`, `core.typ` i `Foxberry.tmTheme` obok wyniku.
- Callouty (`::: {.callout-note}`), środowiska (`::: {#def-x}`, `#thm-`, `#lem-`, `#cor-`, `#exm-`), `.proof`, `.remark` i odwołania `@thm-x` / `-@thm-x` zamieniają się w klocki Foxberry.
- Tabela z podpisem potrzebuje etykiety: `: Podpis {#tbl-nazwa}`. Bez niej Quarto gubi podpis.
