# Kit modulari · contratti di aggancio e prova di montaggio

Principio produttivo: moduli riutilizzabili e revisione del layout in parallelo alla finitura, vedi [A2](../references/sources.md). Le dimensioni qui sono un protocollo dimostrativo, non misure tratte da un gioco.

## Contratto del campione

[wall.sculta](../examples/wall.sculta) parte dall'estremità sinistra: `A=(0,0,0)`, `B=(2,0,0)` in metri; altezza 3,00 m, spessore massimo 0,24 m, fronte −Y. Il coperchio sporge 2 cm su entrambi i lati in profondità. Il pivot è sul piano mediano alla base del giunto, non al centro del pannello. Non usare `--pivot base` per sostituire questo riferimento. Le tre asole sono tagli passanti, non finestre attraversabili.

## Prima serie minima

| Pezzo | Impegno di progetto | Perché separarlo |
|---|---|---|
| Dritto | Segmento A→B; superfici di giunto piane. | Fissa passo e ritmo. |
| Mezzo passo | Estremi A→B/2, nuova distribuzione delle asole. | Chiude stanze dispari senza scala non uniforme. |
| Angolo interno/esterno | Definisci se i segmenti si incontrano su mezzeria, bordo interno o esterno. | Due rettangoli pieni ruotati alla stessa estremità si compenetrano per metà spessore. |
| Varco | Stesse interfacce del dritto scelto; se il varco è più largo definisci un multiplo di passo. | Mantiene il layout quando si cambia funzione. |
| Chiusura e variante | Termine rifinito e pannello cieco. | Evita buchi finali e ripetizione evidente. |

Per l'angolo scegli un giunto dedicato che assorba la sovrapposizione, oppure accorcia le facce di contatto secondo i riferimenti. Non spostare di poco l'intero modulo per nascondere lo z-fighting: la deriva si somma. Non smussare tutte le estremità se il risultato deve sembrare una parete continua.

## Montaggio da provare prima dei materiali

1. Disponi tre copie a X=0, 2, 4 m: l'ingombro lungo X deve finire a 6 m. Inquadra di fronte e di taglio, sopra e sotto. Esamina eventuali fessure anche contro uno sfondo chiaro.
2. Per orientamenti diversi imponi `T_successivo(A) = T_precedente(B)` nel mondo. Per un pezzo con rotazione R l'origine da assegnare è `B_mondo − R × A_locale`. Prova quattro svolte da 90° e chiudi un anello: riporta lo scarto fra ultimo connettore e primo. Le svolte devono essere modellate, non presupposte dal singolo pannello.
3. Sostituisci un segmento con una variante senza cambiare la trasformazione. Controlla altezza, continuità del motivo e densità texture. Una trim sheet va pensata con fascia continua alla quota concordata e padding verificato a distanza.
4. Attraversa la sequenza con il collider: nessun gradino invisibile o incastro. Ripeti passando obliquamente vicino al bordo. Se le luci rivelano giunti non geometrici controlla normali, UV2 e illuminazione prima di alterare la metrica.

**Costo:** confronta istanze separate, ripetizioni raggruppate e settori HLOD. Il blocco di culling utile dipende dalle linee di vista, non dal numero di stanze in un file. [Approfondimento](../references/mesh-optimization.md).
