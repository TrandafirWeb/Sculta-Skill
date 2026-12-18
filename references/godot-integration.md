# Dal GLB al comportamento in Godot 4

Riferimenti [G1–G10, S2](sources.md). Il successo di Sculta è una condizione sul modello, non una prova dell'importazione. Questa guida separa quattro passaggi.

## A. Staging isolato

Verifica editor e renderer del progetto (`config/features`, `rendering/renderer/rendering_method`, Mobile/Compatibility/Forward+). Non eseguire un progetto sconosciuto per provare un modello: può includere plugin, autoload o script di import. La suite [test-examples.ps1](../tests/test-examples.ps1) crea con `-Godot` una cartella nuova `isolated-project` senza la logica del gioco. Usa quell'ambiente per gli esempi. Non dovresti trovare una scena principale: il test carica esplicitamente il GLB.

Per un modello proprio prepara una cartella nuova con `project.godot` minimo, copia di [check-import.gd](../scripts/check-import.gd), `asset.glb` attendibile ed eventualmente `targets.json` con la chiave `asset`. Tutto nella radice di questa cartella, non dentro la skill. Esempio di progetto:

```ini
config_version=5
[application]
config/name="Prova modello"
```

In PowerShell assegna `$engine` al binario editor console verificato e `$project` alla directory **isolata**. Controlla che l'help locale includa `--import`. Stabilisci un timeout esterno in CI. Il primo comando importa, il secondo carica la scena generata:

```powershell
& $engine --headless --path $project --import
if ($LASTEXITCODE -ne 0) { throw 'Import non riuscito' }
& $engine --headless --path $project --script res://check-import.gd -- res://asset.glb res://targets.json
if ($LASTEXITCODE -ne 0) { throw 'Scena o contratto non validi' }
```

Controlla **anche** l'assenza di `ERROR:` / `SCRIPT ERROR:` e la presenza di `SCULTA_IMPORT_OK` nel secondo comando. Se ometti l'ultimo argomento il runner controlla caricamento, istanziazione e volume statico, non il contratto. Esempio `targets.json` per una copia rinominata della porta:

```json
{"asset":{"size_xyz":[1.08,0.19,2.1],"base_z":0,"parts":["anta","piastra","pomolo"],"pivot":{"node":"Cardine","xyz":[-0.54,0,0]}}}
```

`size_xyz` e `pivot.xyz` sono **Sculta, in metri**. `base_z` facoltativa è la quota minima attesa, predefinita 0. `parts` elenca le `MeshInstance3D`, non i contenitori. Con contratto si richiede materiale assegnato a ciascuna superficie e si controllano ingombro, base e, se presente, origine del nodo indicato. Tolleranza di prova 0,002 m per asse e distanza euclidea del pivot. Adattala se il progetto richiede altra precisione. Più chiavi nello stesso file permettono prove in serie.

**Limiti:** l'istanza non entra nello SceneTree di gioco; il runner accumula le trasformazioni padre→figlio e unisce le AABB delle mesh nel riferimento di importazione. Una AABB locale ruotata e poi trasformata può sovrastimare l'ingombro reale. Vale per oggetti rigidi, non per animazione, shader di vertice, skin, MultiMesh, fisica o collisioni in moto. Non controlla il nome del materiale, qualità UV, l'asse animato o l'effettiva parentela di ogni figlio. I nomi possono cambiare per impostazioni dell'importatore: diagnostica la causa prima di cambiare l'atteso.

## B. Inserimento nel progetto autorizzato

1. Scegli la destinazione secondo le convenzioni `res://` esistenti. Copia solo il GLB validato e le dipendenze necessarie, senza sovrascritture non confermate. Non modificare la cache `.godot/` a mano.
2. Attendi l'import, esamina Advanced Import Settings e trascina il GLB da **FileSystem** in una scena di prova. Per logica, collisioni e override crea una scena contenitore `.tscn` o una scena ereditata. Non fondare il lavoro su modifiche alla risorsa generata che una reimportazione può sostituire.
3. Controlla a scala unitaria. +Y è alto. La camera guarda verso −Z nel suo riferimento locale, mentre il fronte convenzionale di un asset glTF è +Z. Con il fronte Sculta −Y sono già coerenti. Per la cassa attesi 1,20 × 0,90 × 0,80 m XYZ Godot. Un cubo non rivelerebbe uno scambio delle lunghezze.
4. Ispeziona luce, ambiente e materiali nel renderer effettivo. Il sole di anteprima dell'editor non prova l'illuminazione runtime. Istanze con colori diversi non devono modificare la risorsa condivisa di tutte le altre.

## C. Interazione e collisioni

- **Elementi statici:** preferisci poche forme primitive quando descrivono bene la superficie. Per un portale usa due montanti e architrave: una sola scatola chiuderebbe il passaggio. Mesh concava dettagliata solo dove necessaria per geometria statica e con prove di costo.
- **Corpi mobili:** privilegia primitive o proxy convessi adatti alla dinamica; `CollisionShape3D` come figlio diretto del corpo. Adatta dimensioni della risorsa e offset, non scale non uniformi sul corpo. Per zone di interazione usa una forma separata dalla barriera fisica, se il design lo richiede.
- **Porta:** `Cardine` deve restare fisso in posizione durante la rotazione Y; pomolo e piastra seguono l'anta, telaio e parete no. Se usi un `AnimatableBody3D`, scegli un solo proprietario del moto e fai seguire visivo e proxy allo stesso riferimento. Non ruotare indipendentemente genitore e figlio. Verifica posizioni 0°, 45°, 90° in entrambi i versi e l'intero arco contro pareti e giocatore. Prova apertura, arresto, ritorno e caricamento di nuova istanza.
- **Suffissi di import:** controlla la pagina della versione di Godot su `-col`, `-convcol` e varianti se usi automazione. Non assegnare questi suffissi a normali mesh visive senza intenzione: la gerarchia e i controlli sui nomi possono cambiare. Non presumere che convenzioni di altri motori siano equivalenti.

## D. Firma della revisione

Ripeti il test dopo reimport su una copia autorizzata. Verifica percorsi dei nodi, materiali esterni e stato a riposo. Prova camera di gioco, schermata affollata e collisioni visibili. Salva separatamente l'esito di **import isolato**, **integrazione nel progetto**, **prova visiva** e **giocabilità**. Un solo PASS non copre gli altri.
