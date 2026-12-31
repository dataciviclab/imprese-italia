# Note tecniche — camcom_stock_marche

## Fonte

- Camera di Commercio delle Marche / InfoCamere — <https://opendata.marche.camcom.it/data/Stock-Imprese-Attive-Marche.csv>
- CSV wide, `;`, UTF-8, header; CC-BY 4.0; aggiornamento mensile.
- `freshness: probe` su `ETag`/`Last-Modified`.

## Struttura raw e clean

| | |
|---|---|
| Raw | 5.448 righe × 22 colonne (Territorio, Settore, 20 mesi) |
| Clean | 108.960 righe × 5 colonne (incluso `comune_key`) |
| Mesi | 2025-04 … 2026-11 (20) |
| Comuni | 227 |
| Settori ATECO | 24 (A–U + `TOTAL`) |

## Grano e chiave

Una riga = **comune × settore ATECO × mese**.
`primary_key = [territorio, ateco, data]` — 108.960 chiavi distinte, 0 null.
Nel clean `territorio` contiene il **comune** (le Marche non hanno la riga
nazionale in questo file).

`comune_key` (clean e mart) = nome comune canonico (senza prefisso `AN-01 `,
uppercase): combacia 227/227 con `camcom_stock_marche_6cifre.mart_6cifre_comune.comune_key`.

## Qualità (snapshot 2026-11-30)

- 0 null, 0 negativi.
- `imprese` min 0, max 8.044.
- 36.476 zeri: legittimi (nessuna impresa attiva in quel mese/comune/settore).
- `ranges: {imprese: {min: 0}}`.

## Mart

| Tabella | Grano | Righe |
|---|---|---:|
| `mart_comune_ateco` | comune × ATECO (ultimo mese) | 5.448 |
| `mart_serie_comune` | mese × comune | 4.540 |

## Quirk noti

- `raw->clean` negativo: `UNPIVOT`, non perdita.
- `[scaffold] colonne raw non mappate` falso positivo.
- Granularità comunale: 227 comuni, non tutte le province italiane.
- La somma dei comuni non coincide necessariamente con il totale Marche,
  perché qui non c'è la riga regionale: per il totale usare `camcom_stock_italia`.

## Deroghe

Nessuna.
