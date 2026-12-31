# Note tecniche — demografia_imprese (compose)

## Cosa è

Compose **mart-only**: non ha RAW/CLEAN propri. Legge i dataset camcom del repo
via `support` e produce quattro mart analitici.

## Support

| Support | Dataset | Uso |
|---|---|---|
| `stock_italia` | `camcom_stock_italia` | stock per territorio × ATECO |
| `stock_marche` | `camcom_stock_marche` | stock comunale Marche |
| `iscrizioni` | `camcom_iscrizioni` | flusso nuove imprese |
| `cancellazioni` | `camcom_cancellazioni` | flusso cessazioni |
| `variazione` | `camcom_variazione` | variazione tendenziale |
| `ateco_2` | file `codelists/ateco_2.csv` | etichette ATECO |

I support `type: dataset` vengono eseguiti prima del compose e riusati se i
loro output sono già presenti. Se un support cambia schema, il compose è il
primo a rompersi: per questo i dataset a monte hanno `primary_key` e note.

## Grano e chiavi

| Mart | Grano | Righe | `primary_key` |
|---|---|---:|---|
| `mart_bilancio_mensile` | mese × ATECO | 460 | `[data, ateco]` |
| `mart_composizione_ateco` | mese × territorio × tipo × ATECO | 57.960 | `[data, territorio, territorio_tipo, ateco]` |
| `mart_specializzazione` | mese × ATECO (ultimo mese) | 23 | `[data, ateco]` |
| `mart_codici_anomali` | mese × ATECO (ultimo mese) | 24 | `[data, ateco]` |

Chiavi verificate sul run 2026-12-31: 0 duplicati su tutte le tabelle.

## Qualità e limiti

- `mart_bilancio_mensile` copre **20 mesi** (2025-04…2026-11) × 23 ATECO:
  usa `stock_italia` + `iscrizioni` + `cancellazioni` (**non** `variazione`);
  include 276 righe pre-aprile 2026 e non esclude nulla per il cambio di
  struttura della variazione.
- `mart_composizione_ateco` contiene territori a più livelli (Italia, regione,
  provincia): filtrare `territorio_tipo` prima di aggregare.
- `mart_specializzazione` e `mart_codici_anomali` sono sull'ultimo mese
  disponibile (2026-11-30), non su tutta la serie.
- `mart_codici_anomali` ha 24 righe: 19 codici standard + 4 speciali (X/V/U/P)
  + `TOTAL`; `classe_ateco` distingue `standard`/`codice_speciale_raro`/`aggregato`.
- La somma dei comuni Marche non è il totale Marche: il totale va preso da
  `camcom_stock_italia`.
- Provenienza compose: `partial` (segue solo `camcom_stock_italia`; gli altri
  4 clean sono input con sha ma senza parent).

## Deroghe

Nessuna: è un compose mart-only legittimo, con `mart.validate.table_rules`
completo (colonne + chiave + min_rows).
