# Diagnosi per sintomo

Conserva il primo messaggio di errore, la versione, il sorgente e la revisione. Non consegnare output parziali anche se esistono. I codici sotto sono quelli della CLI nativa 0.4.7, non codici di PowerShell o del runner Godot. Vedi [S3, S4, S5](sources.md).

## Comandi e file

| Sintomo | Controllo minimo | Azione |
|---|---|---|
| PowerShell o Sculta non disponibile | Eseguibile locale approvato? versione? | Indica cosa manca; nessuna modifica PATH, policy o download automatico. Non sostituire con altro motore. |
| Codice 1 | Primo errore di sintassi, export, permesso o file | Riduci a una primitiva; esamina UTF-8 senza BOM, path e destinazione nuova. |
| Codice 2 | `help eval`, `help inspect` | Correggi flag, valori mancanti, versione o argomenti duplicati. |
| Codice 3 | Ultima operazione e validazione strict | Ripristina l'ultima revisione sana, isola il taglio o la deformazione, correggi. Non disabilitare strict. |
| La cartella esiste ma manca il riepilogo | Leggi l'eccezione e i file lasciati | Il wrapper non è una transazione del filesystem. Non pubblicare. Riprova in una directory nuova. |
| Nomi con accenti alterati | Console, decodifica JSON nativa e versioni PS | I campioni usano nomi ASCII. Mantieni il sorgente in UTF-8; verifica i nomi reali senza rinominare asset di produzione a caso. |
| `inspect` non restituisce `parts` | C'è un solo nodo visuale? | Normale per una sola mesh 0.4.7. Il campo `part` può essere lo stem del GLB, non il nome del nodo. Verificalo in Godot. |

## Geometria e lint

`inspect.ok=true` significa che si è ottenuto un rapporto, **non** che la mesh abbia superato tutti i requisiti. Il validatore controlla `watertight`, winding, non-manifold (vertici e spigoli), bordi aperti, facce degeneri, vertici non finiti, volume e triangoli positivi. Non ricostruisce il test strict della scena sorgente.

| Riscontro | Ipotesi da discriminare | Correzione / evidenza |
|---|---|---|
| `INVALID_SOLID`, `SELF_INTERSECTION`, `OVERLAPPING_SHELLS` | Profilo che si ripiega, pezzi sovrapposti nello stesso solido, taglio tangente | Ferma la consegna. Isola componente, verifica profilo e sezione; ripara il sorgente, non la foto. |
| `SCULTA_BOOLEAN_APPROXIMATE` | Storia con utensile spostato | Riparti da una revisione pulita. Allunga il cutter o ridisegna il profilo. Non considerare lo spostamento una tolleranza garantita. |
| `FLOATING_SHELL` | Copie intenzionali o detriti CSG? | Conta componenti, controlla vista laterale, separa in parti nominali se mobili. |
| `THIN_WALL`, `EXTREME_ASPECT` | Spessore stimato o forma davvero sottile | Verifica sezione e quota; non confondere una stima globale con lo spessore locale minimo. |
| `PART_INTERSECTION` | Inserto intenzionale o collisione errata? | Giustifica contatto col brief. Se mobile, controlla l'intera corsa. |
| `GRAZING_GAP` | Gioco funzionale o elemento sospeso | Usa `clearance` ed esamina i riferimenti; distanza zero non distingue contatto da penetrazione. |
| `CONTACT_CHECK_INCOMPLETE` | Troppe coppie da esaminare | Non assegnare PASS ai contatti. Dividi in sottoassiemi includendo le interfacce tra gruppi. |

Se l'import supera i limiti documentati della 0.4.7 (tra cui 32 MB, 200.000 facce per import), suddividi per moduli e segnala quale verifica globale manca. I limiti del parser non sono budget consigliati per il gioco.

## In gioco

- **Manca un pezzo:** controlla `--scene`, prefissi `_`, nome dell'istanza, nodi con suffissi interpretati dall'importatore, visibilità, culling e normali. Non fondere tutto prima della diagnosi.
- **Oggetto 1000 volte troppo grande:** verifica `units`, AABB in metri e trasformazione della scena contenitore. Non compensare in tre punti diversi.
- **L'anta trasla invece di ruotare:** distingue origine del gruppo, pivot della mesh e trasformazione del genitore. Controlla asse Y locale e posizione prima/dopo.
- **Metallo nero:** controlla riflessi ambientali e luce effettiva nella scena, poi esposizione e roughness. **Bordi che sfarfallano:** cerca superfici sovrapposte, z-fighting e salto LOD. **Foglie costose:** isola trasparenza e passaggi ombra.
- **Godot esce 0 ma manca il marcatore:** stato NON VERIFICATO. Rileggi log stdout/stderr, errori di parsing, versione e argomenti dopo `--`. Se il progetto o i plugin non sono attendibili, non avviarli.
