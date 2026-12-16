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
| Raw = clean | 113.206 righe × 7 colonne |
| Colonne | regione, provincia, settore, divisione, classe, sottocategoria, imprese |
| Regioni | 20 |
| Province | 108 |
| Settori | 23 |
| Livelli ATECO | settore → divisione → classe → sottocategoria |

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
| `mart_6cifre_regione` | regione × settore | 435 |
| `mart_6cifre_provincia` | provincia × settore | 2.270 |
| `mart_gerarchia` | gerarchia completa × provincia | 113.206 |

## Quirk e limiti

- `settore` non è la foglia: la foglia è `sottocategoria`; usare la chiave
  completa per evitare fan-out.
- Snapshot, non serie: per il trend usare `camcom_stock_italia`.
- Il file non ha la riga `TOTAL`.

## Deroghe

Nessuna.
