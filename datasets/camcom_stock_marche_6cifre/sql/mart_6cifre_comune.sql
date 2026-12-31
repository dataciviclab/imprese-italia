-- mart_6cifre_comune.sql: Imprese attive per comune Marche x settore ATECO (2 cifre)

SELECT
    comune,
    comune_key,
    provincia,
    settore,
    SUM(imprese) AS imprese
FROM clean_input
GROUP BY comune, comune_key, provincia, settore
ORDER BY comune, provincia, settore
