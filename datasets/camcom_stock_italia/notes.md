# Note tecniche — camcom_stock_italia

## Fonte

- Camera di Commercio delle Marche / InfoCamere — <https://opendata.marche.camcom.it/data/Stock-Imprese-Attive-Italia.csv>
- CSV wide, `;`, UTF-8, header; CC-BY 4.0; aggiornamento mensile.
- `freshness: probe` su `ETag`/`Last-Modified`.

## Struttura raw e clean

| | |
|---|---|
| Raw | 3.024 righe × 21 colonne |
| Clean | 57.456 righe × 4 colonne |
| Mesi | 2025-04 … 2026-10 (19) |
| Territori | 126 (Italia, regioni, province) |
| Settori ATECO | 24 (A–U + `TOTAL`) |

## Grano e chiave

Una riga = **territorio × settore ATECO × mese**.
`primary_key = [territorio, ateco, data]` — 57.456 chiavi distinte, 0 null.

## Qualità (run 2026-12-15)

- 0 null, 0 negativi.
- `imprese` min 0, max 5.066.352.
- 4.458 zeri (7,8%): legittimi (nessuna impresa attiva in quel mese/settore).
- `ranges: {imprese: {min: 0}}`.

## Mart

| Tabella | Grano | Righe |
|---|---|---:|
| `mart_provincia_ateco` | territorio × ATECO (ultimo mese) | 3.024 |
| `mart_serie_italia_ateco` | mese × ATECO (Italia, senza `TOTAL`) | 437 |
| `mart_serie_territorio` | mese × territorio × tipo (Italia/regione/provincia) | 2.394 |

## Quirk noti

- `raw->clean` negativo: è un `UNPIVOT`, non una perdita di righe.
- `[scaffold] colonne raw non mappate` è un falso positivo sull'`UNPIVOT`.
- `territorio` mescola livelli; `mart_serie_territorio` espone
  `territorio_tipo` per separarli.

## Deroghe

Nessuna.
