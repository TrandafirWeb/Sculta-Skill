# Veicoli · rover da ricognizione

Base: [rover.sculta](../examples/rover.sculta). È un modello visivo articolabile, non una simulazione di ruote o sospensioni. Qui «as/ad/ps/pd» distingue le quattro posizioni del campione; documenta lato e segno X secondo la convenzione del progetto.

## Impostare le quote dure

- Fronte −Y Sculta, ruote anteriori a Y=−0,50 m, posteriori a +0,50. Interasse 1,00 m. Centri a X=±0,68, carreggiata 1,36 m. Con pneumatici larghi 0,16 m la larghezza totale è 1,52 m. Gli assi ruota restano paralleli a X in Godot.
- Raggio 0,25 m con centri a quota 0,25: controlla appoggio dell'anello faccettato e non dedurre l'altezza da un singolo vertice ruotato. Lo scafo parte a 0,18 m. Il campione ha contatto laterale a filo: per uno sterzo reale prevedi più spazio e ridisegna sedi o asse.
- Misura l'intero arco della ruota sterzata e a fine corsa. Prima approssimazione in pianta: con raggio `r`, semilarghezza `a` e sterzo `θ`, la semiestensione laterale del rettangolo d'ingombro ruotato è `a |cos θ| + r |sin θ|`. A 30° qui è circa 0,194 m, non 0,08 m. È un limite conservativo, non un test di collisione preciso.

## Costruzione e posa

1. Prima le ruote, poi lo scafo: non scalarle per compensare lo scafo. Mantieni i cilindri centrati localmente e assegna il pivot del singolo gruppo rotante. Un mozzo decorativo gira con la ruota; il parafango no.
2. Loft della cabina: percorri gli angoli nello stesso ordine ad entrambe le quote. Il parabrezza più inclinato sul davanti aiuta a leggere la direzione anche in silhouette. In una visuale dall'alto prova una seconda asimmetria sul cofano.
3. Nel contenitore Godot separa inclinazione della scocca, corsa verticale, sterzo Y e rotolamento X. Verifica a mano che l'asse di rotolamento segua quello di sterzo. Per una verifica puramente visiva senza slittamento `|angolo| = distanza / r` in radianti. Scegli il segno con una prova sul fronte effettivo.
4. Il pneumatico simmetrico nasconde gli errori di rotazione: applica temporaneamente una tacca asimmetrica nella scena di test. Ruota di un quarto di giro: il centro deve restare fisso e la tacca spostarsi senza orbita del mozzo. Poi prova sterzo e sospensione simultaneamente.

**Variante lontana:** scafo e cabina statici più semplici, pneumatici con pochi settori. Se restano visibili nel gameplay preserva le quattro impronte anche nel LOD lontano. Misura i vantaggi del riuso di mesh contro la necessità di pivot distinti. [Riferimento orientamento](../references/godot-integration.md).
