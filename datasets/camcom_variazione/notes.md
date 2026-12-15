# Note tecniche — camcom_variazione

## Fonte

- Camera di Commercio delle Marche / InfoCamere — <https://opendata.marche.camcom.it/data/Variazione-Tendenziale-Stock-Imprese-Attive-Italia.csv>
- CSV wide, `;`, UTF-8, header; CC-BY 4.0; aggiornamento mensile.
- `freshness: probe` su `ETag`/`Last-Modified`.

## Struttura: cambia a marzo 2026

| Periodo | Righe/mese | ATECO |
|---|---:|---|
| 2025-04 … 2026-03 | 126 | solo `TOTAL` |
| 2026-04 … 2026-10 | ~2.781 | 24 (A–U + `TOTAL`) |

Prima di aprile 2026 la fonte pubblica **solo il totale per territorio**; da
aprile 2026 aggiunge il dettaglio per settore ATECO. Non è un buco del clean:
è un cambio di struttura della fonte.

## Grano e chiave

Una riga = **territorio × settore ATECO × mese**.
`primary_key = [territorio, ateco, data]` — 21.007 chiavi distinte, 0 null.

## Qualità (run 2026-12-15)

- 0 null.
- `variazione_pct` min -100, max 500; 8.311 valori negativi (legittimi).
- 1.263 zeri.
- `ranges: {variazione_pct: {min: -100}}` — sotto -100% è impossibile; il
  massimo non è limitato.

## Mart

| Tabella | Grano | Righe |
|---|---|---:|
| `mart_variazione_provincia` | territorio × ATECO × mese (ultimo mese) | 2.791 |
| `mart_serie_italia_ateco` | mese × ATECO (Italia, dal 2026-04) | 161 |

## Quirk e limiti

- **Non confrontare** la serie pre-aprile 2026 con quella successiva: prima è
  solo `TOTAL`, dopo è per ATECO.
- Il mart serie parte da aprile 2026: i mesi precedenti non hanno dettaglio
  settoriale.
- `raw->clean` è -594,7%: è un `UNPIVOT`, non una perdita.
- `[scaffold] colonne raw non mappate` falso positivo.

## Deroghe

Nessuna: la chiave è dichiarata e verificata, il cambio di struttura è
documentato qui.
