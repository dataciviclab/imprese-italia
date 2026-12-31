# Note tecniche — camcom_stock_italia

## Fonte

- Camera di Commercio delle Marche / InfoCamere — <https://opendata.marche.camcom.it/data/Stock-Imprese-Attive-Italia.csv>
- CSV wide, `;`, UTF-8, header; CC-BY 4.0; aggiornamento mensile.
- `freshness: probe` su `ETag`/`Last-Modified`.

## Struttura raw e clean

| | |
|---|---|
| Raw | 3.024 righe × 22 colonne (Territorio, Settore, 20 mesi) |
| Clean | 60.480 righe × 5 colonne (incluso `territorio_key`) |
| Mesi | 2025-04 … 2026-11 (20) |
| Territori | 126 (Italia, regioni, province) |
| Settori ATECO | 24 (A–U + `TOTAL`) |

## Grano e chiave

Una riga = **territorio × settore ATECO × mese**.
`primary_key = [territorio, ateco, data]` — 60.480 chiavi distinte, 0 null.

`territorio_key` (clean e mart con territorio) è la chiave normalizzata per i
join con gli snapshot 6cifre: uppercase, rimozione suffissi `(NUTS ...)`,
trattini→spazi, alias `AOSTA`→`VALLE D'AOSTA`, `BOLZANO-BOZEN`→`BOLZANO`,
`MONZA E BRIANZA`→`MONZA E DELLA BRIANZA`. Match con 6cifre: 20/20 regioni,
105/105 province mensili (restano 3 province solo 6cifre: Barletta-Andria-Trani,
Sud Sardegna, Territorio non definito).

## Qualità (snapshot 2026-11-30)

- 0 null, 0 negativi.
- `imprese` min 0, max 5.066.352.
- 4.689 zeri: legittimi (nessuna impresa attiva in quel mese/settore).
- `ranges: {imprese: {min: 0}}`.

## Mart

| Tabella | Grano | Righe |
|---|---|---:|
| `mart_provincia_ateco` | territorio × ATECO (ultimo mese) | 3.024 |
| `mart_serie_italia_ateco` | mese × ATECO (Italia, senza `TOTAL`) | 460 |
| `mart_serie_territorio` | mese × territorio × tipo (Italia/regione/provincia) | 2.520 |

## Quirk noti

- `raw->clean` negativo: è un `UNPIVOT`, non una perdita di righe.
- `[scaffold] colonne raw non mappate` è un falso positivo sull'`UNPIVOT`.
- `territorio` mescola livelli; `mart_serie_territorio` espone
  `territorio_tipo` per separarli e `territorio_key` per i join con 6cifre.

## Deroghe

Nessuna.
