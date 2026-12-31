# Note tecniche — camcom_iscrizioni

## Fonte

- Camera di Commercio delle Marche / InfoCamere — <https://opendata.marche.camcom.it/data/Iscrizioni-Imprese-Italia.csv>
- CSV wide, `;`, UTF-8, header; CC-BY 4.0; aggiornamento mensile.
- La fonte espone `ETag`/`Last-Modified`: `freshness: probe` evita il download
  quando il file non cambia.

## Struttura raw e clean

| | |
|---|---|
| Raw | 3.024 righe × 22 colonne (Territorio, Settore ATECO, 20 mesi) |
| Clean | 60.480 righe × 4 colonne |
| Mesi | 2025-04 … 2026-11 (20) |
| Territori | 126 (Italia, regioni, province) |
| Settori ATECO | 24 (A–U + `TOTAL`) |

`clean.sql` fa `UNPIVOT` su `COLUMNS('^[0-9]')`: nuovi mesi vengono raccolti
automaticamente.

## Grano e chiave

Una riga = **territorio × settore ATECO × mese**.
`primary_key = [territorio, ateco, data]` — 60.480 chiavi distinte, 0 null.

La `data` è allineata a fine mese, come gli altri dataset camcom.

## Qualità (snapshot 2026-11-30)

- 0 null, 0 negativi.
- `nuove_imprese` min 0, max 36.854.
- 21.489 zeri: legittimi, nessuna iscrizione in quel mese/settore.
- `ranges: {nuove_imprese: {min: 0}}`.

## Mart

| Tabella | Grano | Righe |
|---|---|---:|
| `mart_iscrizioni_provincia` | territorio × ATECO (ultimo mese) | 3.024 |
| `mart_serie_italia_ateco` | mese × ATECO (Italia, senza `TOTAL`) | 460 |

## Quirk noti

- `raw->clean` è **-1800%**: è un `UNPIVOT` (3.024 → 57.456), non una perdita.
- Il warning `[scaffold] colonne raw non mappate` è un falso positivo: le colonne
  mensili sono consumate dinamicamente dall'`UNPIVOT`.
- `ateco = 'TOTAL'` è un aggregato della fonte; il mart serie lo esclude.

## Deroghe

Nessuna: chiave dichiarata e verificata.
