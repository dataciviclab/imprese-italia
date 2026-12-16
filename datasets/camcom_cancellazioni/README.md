# camcom_cancellazioni

**Quante imprese chiudono in Italia, e dove?**

Cessazioni di imprese dal Registro delle Imprese, per territorio e settore
ATECO, con dettaglio mensile. Risponde a una domanda semplice: il tessuto
imprenditoriale si sta svuotando, e in quali settori/territori?

- **Fonte:** Camera di Commercio delle Marche / InfoCamere — [opendata.marche.camcom.it](https://opendata.marche.camcom.it), CC-BY 4.0
- **Copertura:** aprile 2025 – ottobre 2026, mensile
- **Unità di analisi:** territorio × settore ATECO × mese
- **Righe clean:** 57.456
- **Territori:** Italia, regioni e province (126 valori nel campo `territorio`)

## Output

| Layer | File |
|---|---|
| RAW | `out/data/raw/camcom_cancellazioni/2026/raw_input.csv` |
| CLEAN | `out/data/clean/camcom_cancellazioni/2026/camcom_cancellazioni_2026_clean.parquet` |
| MART | `out/data/mart/camcom_cancellazioni/2026/mart_cancellazioni_provincia.parquet`, `mart_serie_italia_ateco.parquet` |

## Mart

- `mart_cancellazioni_provincia` — una riga per territorio × ATECO, ultima
  rilevazione disponibile. Per il confronto territoriale.
- `mart_serie_italia_ateco` — serie mensile Italia × ATECO (escluso `TOTAL`).

## Come interrogarlo

```python
import duckdb

con = duckdb.connect()
con.sql("""
    SELECT data, ateco, cessazioni
    FROM read_parquet('out/data/mart/camcom_cancellazioni/2026/mart_serie_italia_ateco.parquet')
    ORDER BY data, cessazioni DESC
    LIMIT 20
""").show()
```

## Limiti

- La fonte è **wide**: aggiunge una colonna per ogni mese. Il `clean.sql` la
  raccoglie con `UNPIVOT` dinamico, ma il nome della colonna settore va tenuto
  allineato (`Settore Ateco 2025`).
- `territorio` mescola livelli (Italia, regione, provincia): filtra il livello
  che ti serve, non aggregare senza consapevolezza.
- `cessazioni = 0` è un valore legittimo (nessuna cessazione in quel mese), non
  un missing.
- Il dato è di **flusso mensile**: non è lo stock delle imprese attive.

## Note tecniche

Vedi [`notes.md`](notes.md) per struttura raw, chiave, qualità e quirk.
