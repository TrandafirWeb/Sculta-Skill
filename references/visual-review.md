# Revisione visiva ripetibile

Questa è una procedura per un agente che può osservare i file o per un artista, non un classificatore automatico. Se lo strumento disponibile non mostra immagini, riporta **NON ESEGUITO** e richiedi una schermata alla risoluzione del gioco. Principi: [A1, S3](sources.md).

## Quattro immagini, quattro domande

| Prova | Domanda | Prima correzione candidata |
|---|---|---|
| Quad Sculta | Appoggia, ha un fronte e i pezzi sono allineati? | Quote, base e assi nel sorgente. |
| Profilo o massa nera | Che cos'è quando sparisce la texture? | Cambia rapporto fra masse, vuoto o inclinazione, non la saturazione. |
| Camera di gioco, frame intero | Si vede dove e se interagire, anche fra altri oggetti? | Sposta l'indizio sulla faccia visibile o riduci rumore vicino. |
| Stesso frame in Godot sul target | Riflessi leggibili, niente lampeggiamenti, giunti o clipping? | Isola normali, luce, LOD, filtro e trasparenza, uno alla volta. |

Il quad normalmente mostra fronte, destra, sopra e isometria. Oggetti molto sottili possono attivare viste alternative: usa `-View front` o `-View right` per controllare esplicitamente quel profilo. La vista studio tende a riempire il frame: non usarla come misura della leggibilità nel gioco.

## Una camera riproducibile

Per la cassa usa [camera-crate.json](../examples/camera-crate.json) con `-Camera`. `eye`, `target`, `up` sono nello spazio Sculta Z-up; `width`, `height` in pixel. Usa uno solo tra `ortho_height` in unità di scena e `fov_y_degrees` per la prospettiva. I due assi di vista e alto non devono essere paralleli. La CLI nativa impone dimensioni da 1 a 2048 per l'immagine a camera esplicita. Per replicare una vista Godot con modello in identità, inverti `(X,Y,Z)` in `(X,-Z,Y)`. Se il modello è trasformato, porta prima camera e bersaglio nel suo spazio. Per una direzione applica la sola parte lineare. Riproduci la proiezione effettiva, non soltanto il numero di FOV.

Il wrapper genera `gameplay-view.png` separato dal quad. È una **simulazione della camera**, non il frame reale: niente UI, occlusori, illuminazione o shader di Godot. Confronta sempre a 100% e alla scala di visualizzazione finale, preferibilmente con sfondo chiaro e scuro, colore e scala di grigi.

## Ciclo osserva → modifica → misura

1. Salva nel [rapporto](../templates/review.md) revisione, camera e criterio dal brief, per esempio «due fermi distinguibili sulla faccia accessibile». Non scrivere solo «migliorare estetica».
2. Indica dove si vede il difetto. Esempio ipotetico: in alto i due fermi spariscono perché la proiezione nasconde il fronte. Isola la causa con una seconda vista, senza cambiare modello.
3. Cambia **una** famiglia di parametri: sposta i fermi verso il bordo superiore o aggiungi un risvolto nella sagoma, non modificare simultaneamente tinta, camera e luci. Se cambi parti o contratto, esplicita il motivo. Per un confronto A/B mantieni luce, campo e distanza.
4. Esporta nella cartella successiva. Rileggi tutti i controlli; apri le due immagini insieme. Se migliora la lettura ma si perde un vincolo di collisione o stile, la revisione non è accettabile. Non cancellare quella di partenza.
5. Chiudi quando il criterio è soddisfatto o quando la prova non può discriminare le varianti. Se la causa è nel renderer non iterare su geometria senza evidenza. Su un conflitto fra requisiti chiedi una scelta mirata.

Per famiglie di asset confronta alla stessa scala mondiale **e** alla stessa grandezza apparente: la prima prova errori di scala; la seconda coerenza di palette, raggi e frequenza dei dettagli. Un confronto di file o checksum non sostituisce nessuna delle due.
