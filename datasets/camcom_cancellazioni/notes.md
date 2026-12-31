# Note tecniche — camcom_cancellazioni

## Fonte

- **Ente:** Camera di Commercio delle Marche / InfoCamere
- **URL:** <https://opendata.marche.camcom.it/data/Cancellazioni-Imprese-Italia.csv>
- **Formato:** CSV wide, delimitatore `;`, encoding UTF-8, header presente
- **Licenza:** CC-BY 4.0
- **Aggiornamento:** mensile (l'header aggiunge una colonna `YYYY-MM` a ogni rilascio)
- **Freshness:** la fonte espone `ETag` e `Last-Modified`; il config usa
  `freshness: probe`, quindi il download viene saltato se i validatori non
  cambiano.

## Struttura raw (osservata il 2026-12-15)

| | |
|---|---|
| Righe | 3.024 |
| Colonne | 22 (Territorio, Settore Ateco 2025, 20 mesi) |
| Mesi | 2025-04 … 2026-11 |
| Territori distinti | 126 (ITALIA, regioni, province) |
| Settori ATECO distinti | 24 (lettere A–U più `TOTAL`) |

Il file è **wide**: ogni mese è una colonna. `clean.sql` fa `UNPIVOT` su
`COLUMNS('^[0-9]')`, quindi nuovi mesi vengono raccolti automaticamente senza
toccare il config. Il nome della colonna settore (`Settore Ateco 2025`) è
mappato con `COLUMNS('^Settore Ateco.*')`.

## Grano e chiave

Una riga del clean = **territorio × settore ATECO × mese**.

`clean.validate.primary_key = [territorio, ateco, data]` — verificata sul run
2026-12-31: 60.480 righe, 60.480 chiavi distinte, 0 duplicati, 0 null.

La `data` è allineata a **fine mese** (`YYYY-MM` → ultimo giorno del mese), così
è confrontabile con gli altri dataset camcom (stock, iscrizioni, variazioni).

## Qualità (snapshot 2026-11-30)

| Metrica | Valore |
|---|---|
| Righe clean | 60.480 |
| Righe raw | 3.024 |
| Null su chiave/metrica | 0 |
| Valori negativi | 0 |
| Valori `cessazioni = 0` | 18.907 (legittimi: nessuna cessazione in quel mese/settore) |

`ranges: {cessazioni: {min: 0}}` protegge da segni invertiti o parse errati,
ma lascia passare lo zero.

## Quirk e limiti noti

- **`raw->clean` è -1800%**: non è un errore. Il clean è un `UNPIVOT` di 19
  colonne mese: 3.024 righe raw → 57.456 righe long. Il messaggio del toolkit
  assume una riduzione di righe e va letto come “crescita”, non come perdita.
- **Warning `[scaffold] colonne raw non mappate`**: falso positivo. Le 20
  colonne segnalate sono i mesi e la colonna settore, consumate dinamicamente
  da `UNPIVOT`; non sono “perserse”.
- **`TOTAL`**: la riga `ateco = 'TOTAL'` è un aggregato della fonte. Il mart
  `mart_serie_italia_ateco` la esclude; gli altri mart la includono solo se
  esplicitamente utile.
- **Territori**: `ITALIA` è la riga nazionale; regioni e province sono nello
  stesso campo `territorio`, senza una colonna `livello`. Per aggregare va
  filtrato il livello desiderato (es. `territorio = 'ITALIA'`).

## Mart

| Tabella | Grano | Uso |
|---|---|---|
| `mart_cancellazioni_provincia` | territorio × ATECO (ultima rilevazione) | confronto territoriale |
| `mart_serie_italia_ateco` | mese × ATECO (solo ITALIA, senza TOTAL) | serie storica nazionale |

## Deroghe

Nessuna: la `primary_key` è dichiarata e verificata. Il dataset è un esempio di
come un `UNPIVOT` ben fatto non richieda deroghe, solo una nota che spieghi il
delta righe.
