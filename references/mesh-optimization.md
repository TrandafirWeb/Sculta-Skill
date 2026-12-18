# Ottimizzare per il carico della scena

Fonti [G4–G6, S2, S5](sources.md). Non esiste un tetto universale per «low-poly», «mobile» o «AAA». Chiedi al progetto budget, risoluzione, hardware e renderer. Se mancano, riporta misure e confronti, non un verdetto di fluidità.

## Stabilisci una baseline

1. Registra versione di motore, renderer, hardware, risoluzione interna, VSync/limitatore, qualità ombre, AA e impostazioni di import. Usa la stessa scena, stesso percorso di camera e numero di copie prima/dopo. Scalda la scena per distinguere caricamento e shader dal costo a regime. Confronta build analoghe sul dispositivo target, non solo il viewport editor.
2. Salva un frame tipico e uno critico. Registra tempi CPU/GPU se disponibili, draw call, oggetti visibili, primitive, memoria video e tempi di caricamento. `1000/fps` dà il tempo complessivo per fotogramma, **non** il budget di questo oggetto. Esempio: 60 fps → 16,67 ms complessivi, inclusi gioco e rendering.
3. `inspect.invariants.tris` quantifica triangoli della geometria riletta. Non è il numero di vertici effettivi della GPU né le draw call. Una cucitura, un limite materiale e una normale dura possono separare vertici; ombre e altri passaggi ridisegnano geometria. Le dimensioni del GLB non sono l'occupazione a runtime.
4. Cambia una leva sola, ripeti lo stesso percorso, misura e conserva la variante solo se guadagna sul collo di bottiglia mantenendo la qualità approvata. Riporta anche la variazione tra ripetizioni. Non usare solo la media se il problema sono gli scatti.

## Albero di decisione

| Sintomo | Esperimento economico | Soluzione candidata e rischio |
|---|---|---|
| Molti oggetti piccoli, CPU impegnata | Sostituisci per confronto un isolato con pochi blocchi statici, stessa inquadratura. | Condividi mesh/materiali, raggruppa per zona. Unire l'intero livello riduce la granularità del culling. |
| Picco GPU quando guardi un bosco | Isola foglie trasparenti, ombre e risoluzione in prove separate. | Riduci strati e overdraw, prova chiome piene, alpha scissor o limiti alle ombre. Controlla frange e scintillio. |
| Molte primitive distanti | Confronta wireframe e LOD alla stessa scala. | Riduci profili lontani, attiva LOD di import se adatto. Verifica silhouette, fori, raccordi e salti. |
| Molte superfici per tinte piatte | Confronta palette in vertex color con tanti materiali. | Atlante o `vcolor`; controlla gestione colore e possibilità di personalizzare parti mobili. |
| Picchi di caricamento/memoria | Isola texture e duplicati di risorse. | Riduci risoluzione inutile, riusa immagini, valuta compressione del target. Una texture condivisa conta diversamente da copie indipendenti. |

## Tre scale di riduzione

**Oggetto.** Prima rimuovi ciò che non incide sul profilo al pixel target. Riduci `segs`, anelli e livelli dei raccordi nel sorgente, non solo a valle. Su una copia prova `decimate(ratio=...)` controllando il numero effettivo, non quello teorico. Ricontrolla WT, normali, UV, ingombro, fori e perni. Evita la decimazione tra bake e shading finale senza un confronto.

**Distanza.** La mesh LOD di Godot semplifica le singole mesh in base alla loro proiezione. Il risultato automatico può essere inadeguato per elementi grafici, ringhiere o sagome sottili. Per HLOD usa le visibility ranges per sostituire gruppi di dettagli con una massa semplificata a distanza. Non assumere che un suffisso `_LOD1` crei da solo la configurazione Godot. Valuta andata e ritorno oltre la soglia e il costo di eventuale dissolvenza. Evita di mostrare entrambi i modelli per errore.

**Ripetizione.** `inst` in Sculta serve a condividere mesh nel GLB; **non** garantisce un `MultiMeshInstance3D` all'import o una singola draw call. Per molti oggetti equivalenti e senza logica individuale valuta MultiMesh in Godot. L'insieme viene scartato come unità, non per singola copia: dividi una foresta in celle spaziali e confronta dimensioni di cella. Lascia porte interattive e collisioni selettive fuori dal batch se la logica lo richiede.

## Ordine di grandezza della memoria texture

Esempio calcolato: RGBA8 senza compressione, 2048² texel × 4 byte = 16 MiB per il livello base. Catena mip completa 2D di una texture quadrata potenza di due: circa ×4/3 → 21,3 MiB. Non applicare quel risultato a file PNG su disco, formati a blocchi o memoria allocata effettiva senza verificarli. Un atlante riduce potenzialmente cambi di materiale ma può aumentare area inutilizzata, vincoli di streaming e bleeding. Prova con la distanza più sfavorevole.

**Rapporto minimo:** `scenario e hardware → misura di partenza → modifica → nuova misura → difetto visivo cercato → decisione`. Specifica «non misurato» quando non disponi della GPU o del dispositivo target.
