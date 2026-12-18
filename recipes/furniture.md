# Arredi · panca, sgabello e tavolo di servizio

Base: [bench.sculta](../examples/bench.sculta). Le quote servono a testare una procedura; ricavale dal rig e dalle pose reali, non dal presupposto che un avatar abbia proporzioni umane.

## Panca di sosta

- Contratto del campione: 1,60 × 0,50 × 0,46 m; seduta spessa 0,08 m; due supporti alti 0,38 m. Piano di battuta a Z=0,38 in Sculta. I centri dei supporti sono `±0,32w`, il vuoto interno è `0,64w − 0,12`, cioè 0,904 m qui.
- Vista bassa: proteggi il negativo fra i piedi. Vista alta: il vuoto può sparire, quindi fai leggere il piano con una zona di valore distinta. Prima prova legno e metallo sotto la stessa luce, poi l'usura nei punti di contatto reali.
- Se il giocatore può sedersi, definisci in una scena contenitore un punto di riferimento separato dal pivot al suolo. Verifica direzione di uscita, altezza del bacino rispetto alla seduta, spazio per gambe e appoggio dei piedi. Un marker al centro della mesh non garantisce una posa corretta.

## Due derivazioni

1. **Sgabello:** riduci larghezza e profondità attorno al centro, conserva l'altezza compatibile e ricalcola la distanza fra i supporti. Quando il vuoto si chiude conviene sostituirli con un basamento riconoscibile, non allargare accidentalmente il collider.
2. **Tavolo di servizio:** parti dalla quota della mano nell'animazione di interazione. Conserva il piano orizzontale e lo spazio sotto il bordo; trasforma i supporti larghi in gambe o cavalletti. Un bordo sporgente più scuro aiuta a leggere il piano ma non deve nascondere il punto di pickup. Metti piccoli oggetti nello spazio locale di un gruppo separato.

## Scelte di costo

Dagli angoli di gioco più frequenti chiediti se i quattro piedini sono visibili o se bastano due masse. Sulle istanze lontane valuta un unico materiale con palette o una texture condivisa. La collisione può essere un box unico solo se nessun oggetto deve passare sotto o poggiare su una quota diversa. Per un arredo spostabile valuta pochi proxy convessi e controlla la stabilità durante l'urto.

**Prova finale:** due personaggi affiancati se previsto, ingresso/uscita, camera dietro lo schienale se aggiunto, distacco su pavimento chiaro e scuro, verifiche dopo reimport. [Raccordi e riflessi](../references/materials-pbr.md).
