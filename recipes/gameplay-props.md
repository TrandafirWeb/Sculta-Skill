# Oggetti di gioco · cassa, botte e faro

Obiettivo: tre asset che non si confondono alla camera di gioco. La funzionalità è un esempio di design, non è implementata nei GLB.

| Asset | Prima lettura | Dettaglio funzionale | Non fare affidamento solo su… |
|---|---|---|---|
| [Cassa](../examples/crate.sculta) | Massa bassa a gradoni | Fermi a coppia sul lato accessibile | Differenza di roughness dal legno di sfondo |
| [Botte](../examples/barrel.sculta) | Profilo convesso verticale | Cerchi che descrivono il volume | Più doghe quando si vedono appena pochi pixel |
| [Faro](../examples/beacon.sculta) | Fusto stretto e calotta larga | Fascia luminosa sotto la calotta | Solo colore o bloom |

## A. Cassa: costruisci gli stati prima dei dettagli

Il campione è una posa chiusa, non un oggetto animato. La profondità massima è data dal coperchio e dai fermi, non dal corpo. Per uno stato aperto separa il coperchio in un gruppo con perno sul bordo posteriore. **Il corpo nel campione è pieno**: se la camera vede l'interno, sostituiscilo con un guscio prima di aprirlo e valuta lo spessore. Decidi quali fermi si muovono, controlla il perno e la posa estrema. Non far attraversare il coperchio dalla parete dietro la cassa.

Prova A/B con `camera-crate.json`: coppia di fermi sul fronte contro coppia con risvolto sopra. Verifica che il gesto sia comprensibile alla distanza di attivazione; se la Camera3D è molto alta privilegia il piano superiore. Vedi [ciclo di revisione](../references/visual-review.md).

## B. Botte: la forma è il profilo

Il campione usa un profilo di rivoluzione con due tratti cilindrici `r=0,33` per ospitare anelli separati. Mantieni stesso numero di lati e orientamento per profilo e fasce. Le fasce arrivano a raggio 0,346 m, la pancia a 0,355 m: è quest'ultima a dare il diametro 0,71 m. Se aumenti lo spessore dei cerchi, ricalcola quale raggio domina. Una fascia perfettamente aderente su un tratto conico richiede un profilo coerente, non un cilindro che taglia le doghe.

Per una versione da lontano elimina la geometria dei cerchi solo se una campitura o texture mantiene il ritmo. Se può rotolare, prova la collisione semplificata sui gradini: le facce visibili non devono necessariamente diventare altrettanti spigoli di collisione.

## C. Faro: stato distinguibile senza colore

1. Posa base `beacon.sculta`: lente fra Z=0,76 e 1,08, tetto fino a 1,22. Mantieni la base circolare e lo stesso asse per le varianti.
2. Variante spenta: riduci la parte esposta della lente aumentando una fascia opaca nello stesso intervallo. Riduci l'emissione. Verifica la nuova altezza totale e se serve una mesh in più nel contratto.
3. Variante attiva: lente esposta. Per il gameplay progetta in Godot lo spostamento dei pezzi o lo scambio delle varianti. Controlla che l'override della luce non attivi tutte le altre copie.
4. Riprendi due fari affiancati senza colore e con post-processing spento. Se sembrano uguali cambia quantità di lente visibile o silhouette. Condividi il risultato alla distanza d'uso, non soltanto ingrandito.

Scegli una delle [sei direzioni artistiche](../references/game-art-styles.md) e applicala anche alle altre due sagome. Conserva un solo accento di interazione e riduci quello degli oggetti decorativi.
