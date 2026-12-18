# Sculta CLI per Godot · Manuale d'uso

Distribuzione in italiano per chi costruisce asset di gioco parametrici su Windows. **Non è un plugin Godot**. L'istruzione per l'agente è [SKILL.md](SKILL.md). Mantieni l'intera cartella con quel nome, fuori dal progetto Godot. Se importi la skill nel tuo gestore, seleziona la cartella che contiene `SKILL.md`, non il solo file. Prima confronta l'eventuale versione omonima installata e conservane una copia; non caricarne due con lo stesso identificatore. Per annullare una sostituzione ripristina la copia. Nessun programma, installer, chiave o binario incluso.

![Stesso faro, sei direzioni artistiche](assets/style-atlas.png)

*Tavola concettuale disegnata per questa guida. Non è un render di Sculta né uno screenshot Godot.*

## Da dove iniziare

- **Artista:** [direzioni artistiche](references/game-art-styles.md) → [tecniche](references/modeling-techniques.md) → [prova alla camera di gioco](references/visual-review.md).
- **Level designer:** [kit modulari](recipes/modular-assets.md) → [passaggi](recipes/architecture.md) → [integrazione](references/godot-integration.md).
- **Technical artist:** [sintassi](references/sculta-language.md) → [materiali](references/materials-pbr.md) → [prestazioni](references/mesh-optimization.md) → [diagnosi](references/troubleshooting.md).
- **Verifica:** [fonti e versioni](references/sources.md), [matrice dei test](tests/README.md), [controlli di confezionamento](tests/packaging.md).

## Prima esecuzione

Richiede Windows, PowerShell (script scritti per 5.1/7, compatibilità pratica da verificare) e CLI **nativa 0.4.7**. Per Godot serve l'editor 4.x con `--headless --import`, non un gioco esportato. Usa l'eseguibile console per Windows. Nessuna installazione o modifica delle policy è necessaria da parte della skill. Se l'ambiente impedisce gli script, non aggirare le restrizioni. Ispeziona i file prima dell'uso. Le prove creano cartelle nuove; scegli destinazioni private e scrivibili, esterne sia alla skill sia al gioco.

Esempi PowerShell dalla radice di questa cartella. Se `sculta.exe` non è già visibile, sostituisci **solo** l'assegnazione di `$cli` con il percorso locale confermato. I wrapper rifiutano altre versioni per non interpretare uno schema diverso come un successo.

```powershell
$cli = (Get-Command sculta.exe -CommandType Application -ErrorAction Stop).Source
& $cli --version
if ($LASTEXITCODE -ne 0) { throw 'Sculta non disponibile' }
.\tests\test-examples.ps1 -Sculta $cli -Workspace '..\prove-r01' -Only crate,door
```

Per tutti i modelli, senza `-Only`. Per aggiungere la verifica Godot, dopo aver scelto l'eseguibile locale:

```powershell
$engine = Read-Host 'Percorso editor Godot 4 console.exe, senza virgolette'
.\tests\test-examples.ps1 -Sculta $cli -Godot $engine -Workspace '..\prove-r02'
```

La suite genera, solo se richiesto, un progetto minimo isolato. Non riusa la cartella precedente. Può scrivere cache e log standard di Godot. Esegui in un percorso attendibile e controlla l'output, non soltanto l'ultimo file generato. Se la prima prova fallisce, consulta la [diagnostica](references/troubleshooting.md).

### Un asset per volta

```powershell
$p = @{
    Source='.\examples\door.sculta'; OutDir='..\porta-r01'; Sculta=$cli
    SizeXYZ=@(1.08,0.19,2.10); ExpectedParts=@('anta','piastra','pomolo')
    View='quad'; Pixels=1024; Tolerance=0.002
}
$r = .\scripts\export-glb.ps1 @p
$r | Format-List
$obs = Get-Content -Raw -Encoding UTF8 (Join-Path $r.Folder 'eval.json') | ConvertFrom-Json
$obs.warnings
$obs.lint | ConvertTo-Json -Depth 12
```

Leggi anche il JSON originale se l'output è troncato. L'esempio della porta controlla **l'anta e i suoi accessori**, non il telaio e non il varco utile. `Cardine` è un gruppo e non una quarta mesh. Per la sola ispezione di un GLB in metri Y-up, senza scritture:

```powershell
.\scripts\validate-glb.ps1 -Glb '..\porta-r01\door.glb' -Sculta $cli -ExpectedCount 3 -SizeXYZ 1.08,0.19,2.10 | Format-List -Property GLB,Parts,Names,SizeXYZ,Triangles,Closed
```

### Contratto dei wrapper

| Parametro | Significato |
|---|---|
| `-Source`, `-OutDir` | File `.sculta` leggibile, nome semplice ASCII senza spazi; cartella **nuova** senza virgole né wildcard. Spazi nelle directory ammessi. |
| `-Glb` | Solo validatore: GLB chiuso, assi standard glTF. Per foglie su piani o mesh aperte il validatore dei solidi non è appropriato. |
| `-Sculta` | Percorso esatto di `sculta.exe`; se assente cerca il binario nativo. Nessuna persistenza. |
| `-ExpectedParts`, `-ExpectedCount` | Elenco esatto delle mesh visuali (da due in su), oppure solo numero. Senza valori non c'è verifica di completezza. |
| `-SizeXYZ`, `-Tolerance` | Misure Sculta X/Y/Z in **metri**, dopo reimport; tolleranza assoluta per asse (predefinita 0,001 m). Omettere le misure non equivale a verificarle. |
| `-MaxTriangles` | Limite sul conteggio `inspect.invariants.tris` dell'insieme, non sul tempo GPU. Omettere o 0 = limite non definito. |
| `-Pixels`, `-View`, `-Camera` | Anteprima standard; opzionale JSON per seconda inquadratura Sculta in `gameplay-view.png`. Esempio: [camera cassa](examples/camera-crate.json). |

I comandi `.ps1` generano un errore terminante in caso di fallimento. Non riutilizzare i file residui di un'operazione interrotta. Ogni export riuscito lascia copia sorgente, GLB, PNG, rapporto `eval.json` e `inspect.json`; il verdetto visivo è **da completare**. Prima di pubblicare conserva una revisione controllata, non copiare nel gioco log o sorgenti non necessari. Non includere percorsi privati nei rapporti condivisi.

## Esempi di richieste all'agente

- «Usa `sculta-cli-godot` per un faro d'interazione. Voglio vedere la differenza tra inattivo e attivo anche in scala di grigi. Proponi prima due sagome senza cambiare l'ingombro.»
- «Parti da `door.sculta`, sposta il cardine a destra e mantieni il verso del fronte. Aggiorna il contratto di prova. Non modificare la scena principale.»
- «Controlla questo GLB senza rigenerarlo. Dammi i nomi delle mesh, le dimensioni e i limiti di ciò che puoi verificare.»

Le guide distinguono indicazioni dei produttori, calcoli e scelte di direzione artistica. I valori dei dieci campioni sono proposte dimostrative, non vincoli del tuo gioco. Versioni, esecuzione locale e limiti sono riportati nella [matrice dei test](tests/README.md).
