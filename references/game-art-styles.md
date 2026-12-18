# Direzione artistica per il 3D di gioco

![Sei variazioni sullo stesso faro](../assets/style-atlas.png)

Studio illustrato, non render. Sei proposte per comunicare funzione e stato senza rumore superfluo. Vedi [A1–A4](sources.md). Il modello di partenza è [beacon.sculta](../examples/beacon.sculta).

## Prima separa quattro decisioni

1. **Forma:** proporzioni, asse dominante, spazi negativi, rapporto fra rette e curve. Un oggetto con pochi triangoli non diventa stilizzato per il solo fatto di averli.
2. **Superficie:** gerarchia di valori, pennellata, materiali, usura, scala della trama. Un modello semplice può avere materiali fisici. Uno complesso può avere ombre a campiture.
3. **Immagine:** camera, luce, gestione colore, filtri, contorni, pixelizzazione. Il GLB non congela lo stile dell'intero frame.
4. **Gioco:** cosa cambia con stato, distanza, movimento e affollamento. Se si dipende dal colore, aggiungere una diversa forma, posizione o cadenza leggibile anche senza tonalità.

Scegli una regola per asse e un vincolo che non cambi tra le varianti. Prendi una schermata del progetto come riferimento, non l'immagine di presentazione del prodotto. Se non esiste, compila il [brief](../templates/asset-brief.md) e comincia da un solo esemplare.

## Sei trattamenti per lo stesso faro

### 01 · Low-poly grafico

**Obiettivo:** la faccia stessa è la pennellata. Usa un tronco di cono con sezioni coerenti e una calotta ampia. Con `segs=8` e `flat()` orienta le diagonali per avere almeno un piano in luce e uno in ombra nella camera scelta. Non applicare un decimatore indiscriminato: può perdere la cadenza dei piani.

- Valore: piede scuro, corpo intermedio, luce più chiara. Mantieni una superficie calma.
- Variante: cambia il taglio della calotta, non tutti i colori. Controlla se una faccetta chiara viene confusa con la lente.
- Prova: osserva durante la rotazione; se le facce lampeggiano, riduci riflessi o rivedi orientamento e normali. Flat non significa unlit.

### 02 · Stylized morbido / giocattolo

**Obiettivo:** solidità tattile. Abbassa il baricentro visivo, allarga la base, ingrandisci la lente e raccorda bordi selezionati con `revolve` o bevel. Alterna grandi campiture opache a un unico materiale più lucido.

- Fai dialogare i raggi tra pezzi: il bordo principale prende luce, le incisioni subordinate non competono. Mantieni le facce di incastro piane.
- Variante: cappello bombato invece di cono. Non ridurre tutto a sfere senza una base stabile.
- Prova: sotto la luce laterale il volume deve restare leggibile senza un bordo disegnato. Se sembra gomma fusa, ripristina una transizione netta tra materiali.

### 03 · Pittorico / hand-painted

**Obiettivo:** guidare l'occhio con masse dipinte. Progetta profili leggermente asimmetrici, anelli larghi, poche isole UV con cuciture dove l'oggetto si divide davvero. Fai correre i segni lungo la forma. Sposta l'usura verso punti di presa, urto e drenaggio.

- Sculta definisce forma e campiture. Pennellate, sfumature dipinte, direzione delle fibre e controllo UV finale richiedono pittura o shader a valle. Un colore uniforme non è una texture dipinta.
- Se dipingi luce e ombra nell'albedo per un progetto unlit, non sommarle automaticamente a luci PBR dinamiche. Verifica in due direzioni di luce.
- Prova: riduci la schermata alla risoluzione di gioco; il primo elemento da leggere deve restare la lente, non le scalfitture.

### 04 · Toon / cel shading

**Obiettivo:** disegnare linee e aree d'ombra controllabili. Definisci un profilo senza microgradini, piani di luce ampi e un negativo fra cappello e fusto. Una protuberanza piccola crea interruzioni nel contorno quando la camera si muove.

- `flat()` crea facce, non bande di illuminazione. Prova diffuse Toon del materiale Godot o uno shader controllato per bande e contorni. Il comportamento desiderato non viene incorporato dal semplice export di `mat`.
- Controlla l'ampiezza apparente del tratto in pixel. Un profilo a guscio invertito ha un costo e può fallire su superfici concave; una soluzione schermo può confondere bordi interni ed esterni. Scegli dopo una prova nel renderer reale.
- Prova: ruota la luce e verifica salti d'ombra sulla lente. Con camera fissa puoi privilegiare il disegno dal punto di vista principale; se la camera è libera ripeti su retro e lati.

### 05 · Retro 3D a bassa risoluzione

**Obiettivo:** austerità deliberata, non artefatti casuali. Semplifica la sagoma in poche sezioni robuste. Progetta un atlante con accenti allineati alla griglia dei texel, scegli un filtro intenzionale e definisci la risoluzione interna del gioco.

- Texture a bassa risoluzione, interpolazione affine simulata, oscillazione dei vertici, dithering e profondità colore sono decisioni diverse. Non sono conseguenze automatiche di `segs=6`. Disattiva una alla volta per capire quale serve.
- Su sfondo obliquo verifica lo scintillio con e senza mipmap. Nearest non obbliga a eliminare tutte le mipmap. Non compromettere puntamento e interazione per un effetto di epoca.
- Prova: sposta la camera lentamente di lato e osserva le linee sottili. Se sembrano sparire, allarga la fascia o riduci contrasto e frequenza.

### 06 · Industriale / hard-surface PBR

**Obiettivo:** far capire come è costruito. Separa basamento, custodia, guarnizione, lente e protezione superiore con spessori compatibili. Usa riflessi di bordo per sottolineare raccordi, non un bevel uniforme su ogni spigolo.

- Metallo esposto e vernice sono superfici diverse. Tratta la vernice coprente come dielettrico. Per avere dettagli ravvicinati senza appesantire ogni copia, valuta mappe da bake e un low-poly coerente. Non ripassare le mappe finite da `load()` senza verificare le perdite.
- Prova: controlla il profilo a luce radente e il metallo sotto un ambiente con riflessi. Il numero di bulloni non distingue l'acciaio dalla plastica.

## Altre direzioni componibili

| Direzione | Vincolo da preservare | Prima modifica / prova |
|---|---|---|
| Voxel / blocchi | Tutte le quote modulari sono multipli del passo, compreso l'ancoraggio. | Unisci i volumi statici compatibili o costruisci direttamente profili a scalini. Evita migliaia di cubi con facce interne. Verifica silhouette in diagonale. |
| Diorama isometrico | Lettura del tetto e delle due facce visibili; spazio fra oggetti sovrapposti. | Sposta l'accento sopra, abbassa muri occludenti o prevedi sezioni in gioco. Controlla il frame più affollato. La proiezione non è un materiale. |
| Realistico di scansione | Scala, densità dei texel e coerenza dei materiali prevalgono sulla simmetria. | Crea in Sculta solo lo scheletro rigido o proxy necessario; ricostruzione da foto, pulizia e bake appartengono ad altri strumenti. |
| Fantastico organico | Curva di gesto leggibile e ritmo grande/piccolo. | Profili progressivi, loft e sweep per forme rigide. Valuta il vuoto tra rami; per deformazioni e volti serve DCC. |

## Costruisci una famiglia, non una raccolta casuale

Esempio didattico “Molo”: `basalto` = supporto scuro, `oceano` = manufatto, `segnale` = azione, `luce` = stato. La cassa usa il colore di azione sui due fermi; il faro concentra il contrasto nella lente. Per rendere una cassa non apribile togli anche la coppia di fermi o cambiane la forma, non soltanto la saturazione. Per un faro spento abbassa la lente con un coperchio meccanico, per quello acceso esponila e illuminala. Mantieni ingombro fisico e nome del gruppo salvo modifica del contratto. Confronta attivo/inattivo su sfondo chiaro e scuro, in grigio e durante il movimento.

Registra nel [rapporto](../templates/review.md) una scelta respinta e il motivo verificabile. Se il riferimento è un titolo commerciale, estrai proporzioni, gerarchia, trattamento della luce e densità di dettaglio; disegna nuovi motivi e sagome invece di ricostruire gli asset di quel titolo.
