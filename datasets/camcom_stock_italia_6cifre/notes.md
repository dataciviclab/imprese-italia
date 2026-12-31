# Note tecniche — camcom_stock_italia_6cifre

## Fonte

- Camera di Commercio delle Marche / InfoCamere — snapshot `2026-09-30`
  (<https://opendata.marche.camcom.it/data/2026-09-30-Stock-Imprese-Attive-Italia.csv>)
- CSV long, `;`, UTF-8, header; CC-BY 4.0.
- **Snapshot**: l'URL contiene la data. Al trimestre successivo va aggiornato il
  path in `dataset.yml` (non è una serie mensile).
- `freshness: probe` su `ETag`/`Last-Modified`.

## Struttura raw e clean

| | |
|---|---|
| Raw | 113.206 righe × 7 colonne |
| Clean | 113.206 righe × 9 colonne (incluse `regione_key`, `provincia_key`) |
| Colonne clean | regione, regione_key, provincia, provincia_key, settore, divisione, classe, sottocategoria, imprese |
| Regioni | 20 |
| Province | 108 |
| Settori | 23 |
| Livelli ATECO | settore → divisione → classe → sottocategoria |

`regione_key` / `provincia_key` sono chiavi normalizzate per i join con le serie
mensili (`camcom_stock_italia.mart_serie_territorio.territorio_key`): 20/20
regioni, 105/105 province presenti nelle serie mensili. Restano solo 6cifre
`BARLETTA-ANDRIA-TRANI`, `SUD SARDEGNA`, `TERRITORIO NON DEFINITO` (non presenti
nelle serie mensili).

Il file è già **long**: nessun `UNPIVOT`, una riga per gerarchia ATECO completa
e provincia.

## Grano e chiave

`primary_key = [regione, provincia, settore, divisione, classe, sottocategoria]`
— 113.206 chiavi distinte, 0 null.

La chiave completa è necessaria: `(provincia, settore)` da solo ha 2.096 gruppi
duplicati (il settore si ripete su più livelli della gerarchia).

## Qualità (run 2026-12-15)

- 0 null.
- `imprese` min 1, max 17.397; nessuno zero.
- `ranges: {imprese: {min: 0}}` (lo zero non è escluso a priori, ma oggi non
  compare).
- `readiness` prima del fix: `validation_rules_coverage` 4/7 → ora 7/7.

## Mart

| Tabella | Grano | Righe |
|---|---|---:|
| `mart_6cifre_regione` | regione × settore (+ `regione_key`) | 435 |
| `mart_6cifre_provincia` | provincia × settore (+ `provincia_key`) | 2.270 |
| `mart_gerarchia` | gerarchia completa × provincia (+ key) | 113.206 |

## Quirk e limiti

- `settore` non è la foglia: la foglia è `sottocategoria`; usare la chiave
  completa per evitare fan-out.
- Snapshot, non serie: per il trend usare `camcom_stock_italia`.
- Il file non ha la riga `TOTAL`.

## Deroghe

Nessuna.
