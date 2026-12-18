# Architettura · progettare il varco partendo dal giocatore

Campioni indipendenti: [arco](../examples/arch.sculta) e [anta](../examples/door.sculta). Non sono dimensionati per essere innestati direttamente: il varco dell'arco è largo 1,60 m, l'anta 1,08 m. Non colmare i 52 cm residui scalando tutto, compreso il pomolo. Progetta un telaio, un sopraluce o un varco dedicato.

## Ricetta: portale leggibile in prospettiva

1. Misura il volume del personaggio con il collider reale. Se il diametro orizzontale è `D` e vuoi un margine laterale `c` per parte, la sezione libera minima lungo l'attraversamento è `D + 2c`. Non è il modulo esterno. Prova ingressi diagonali, due personaggi se previsto, telecamera e oggetti trasportati.
2. Costruisci i montanti come volumi a quota zero. Il campione ha larghezza 2,40 m, due spalle da 0,40 m e imposta a 2,10 m. Un arco con sette punti sul profilo inferiore si legge da lontano senza una serie di conci separati. Modella il contorno in XY, estrudi da `-d/2` a `d/2` e ruota +90° su X: la coordinata verticale del disegno diventa Z.
3. Se cambi l'apertura aggiorna anche i punti della corona: nel campione il profilo è esplicito, non pilotato da `w` e `rise` in ogni coordinata. Conserva una fascia di materiale sopra la chiave e almeno un contatto reale sulle spalle. Ispeziona una sezione poco sotto e poco sopra l'imposta.
4. Fai leggere l'accesso con il contrasto fra interno e cornice e l'andamento del pavimento. Non trattare una porta finta come l'unico percorso praticabile. In top-down prevedi che l'architrave possa coprire il personaggio: prova occlusione in movimento prima di decorare.
5. In Godot inizia con collisioni semplici di spalle e parte superiore. All'approccio laterale controlla che la collisione non sporga nel vuoto dell'arco. Un proxy più conservativo della curva va documentato, non nascosto.

## Ricetta: porta incernierata

L'anta occupa X da −0,54 a +0,54 m. Fronte −Y, retro +0,04 m; il pomolo arriva a −0,15 m. L'ingombro profondo è quindi 0,19 m, non lo spessore di 0,08 m della sola anta. La posizione del cardine è `(-0.54,0,0)`. Tieni telaio e stipiti fuori dal gruppo `Cardine`.

Per invertirla sposta il pivot a `(+w/2,0,0)`, cambia segno a `x_grip`, aggiorna il contratto di prova nella copia e verifica il verso della rotazione Y in Godot. È diverso dal riflettere tutto il livello. Il punto più lontano del meccanismo può essere una maniglia: controlla l'intero inviluppo delle parti, non solo il centro del bordo.

**Prova di regressione:** varco sgombro a porte aperte, barriera a porte chiuse, luce radente senza z-fighting, niente deriva della cerniera tra due cicli. [Controlli in Godot](../references/godot-integration.md).
