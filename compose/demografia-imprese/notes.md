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
| `mart_bilancio_mensile` | mese × ATECO | 414 | `[data, ateco]` |
| `mart_composizione_ateco` | mese × territorio × tipo × ATECO | 52.164 | `[data, territorio, territorio_tipo, ateco]` |
| `mart_specializzazione` | mese × ATECO (ultimo mese) | 23 | `[data, ateco]` |
| `mart_codici_anomali` | mese × ATECO (codici speciali) | 24 | `[data, ateco]` |

Chiavi verificate sul run 2026-12-15: 0 duplicati su tutte le tabelle.

## Qualità e limiti

- `mart_bilancio_mensile` esclude i mesi in cui la variazione non ha dettaglio
  settoriale (prima di aprile 2026): il join con `variazione` è solo dal mese
  in cui esiste `ateco != 'TOTAL'`.
- `mart_composizione_ateco` contiene territori a più livelli (Italia, regione,
  provincia): filtrare `territorio_tipo` prima di aggregare.
- `mart_specializzazione` e `mart_codici_anomali` sono sull'ultimo mese
  disponibile, non su tutta la serie.
- La somma dei comuni Marche non è il totale Marche: il totale va preso da
  `camcom_stock_italia`.

## Deroghe

Nessuna: è un compose mart-only legittimo, con `mart.validate.table_rules`
completo (colonne + chiave + min_rows).
