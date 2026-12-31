# Note tecniche — camcom_stock_marche_6cifre

## Fonte

- Camera di Commercio delle Marche / InfoCamere — snapshot `2026-09-30`
  (<https://opendata.marche.camcom.it/data/2026-09-30-Stock-Imprese-Attive-Marche.csv>)
- CSV long, `;`, UTF-8, header; CC-BY 4.0.
- **Snapshot**: l'URL contiene la data; va aggiornato al trimestre successivo.
- `freshness: probe` su `ETag`/`Last-Modified`.

## Struttura raw e clean

| | |
|---|---|
| Raw | 34.172 righe × 7 colonne |
| Clean | 34.172 righe × 8 colonne (incluso `comune_key`) |
| Colonne clean | provincia, comune, comune_key, settore, divisione, classe, sottocategoria, imprese |
| Province | 5 (Marche) |
| Comuni | 227 |
| Settori | 21 |
| Livelli ATECO | settore → divisione → classe → sottocategoria |

`comune_key` = nome comune canonico (senza prefisso `AN001 `, uppercase):
combacia 227/227 con `camcom_stock_marche.mart_serie_comune.comune_key` e
`mart_comune_ateco.comune_key`.

## Grano e chiave

`primary_key = [provincia, comune, settore, divisione, classe, sottocategoria]`
— 34.172 chiavi distinte, 0 null.

`(comune, settore)` da solo non basta: 2.731 gruppi duplicati per la gerarchia.

## Qualità (run 2026-12-15)

- 0 null.
- `imprese` min 1, max 346; nessuno zero.
- `ranges: {imprese: {min: 0}}`.
- `readiness` prima del fix: `validation_rules_coverage` 4/7 → ora 7/7.

## Mart

| Tabella | Grano | Righe |
|---|---|---:|
| `mart_6cifre_provincia` | provincia × settore | 104 |
| `mart_6cifre_comune` | comune × provincia × settore (+ `comune_key`) | 3.394 |
| `mart_gerarchia` | gerarchia completa × comune (+ `comune_key`) | 34.172 |

## Quirk e limiti

- Snapshot, non serie: per il trend usare `camcom_stock_marche`.
- La chiave completa serve a evitare fan-out tra livelli ATECO.
- 227 comuni: copertura regionale, non nazionale.

## Deroghe

Nessuna.
