# Strategia di test · cosa dimostra ogni livello

Le attese in [targets.json](targets.json) sono derivate dal progetto dei campioni, non da un export già eseguito. Nessun test automatico giudica la qualità artistica. Esegui i comandi dalla radice della skill, vedi [README](../README.md). Usa una cartella nuova a ogni esecuzione. Non confondere `tests/packaging.md` con risultati runtime.

## Copertura dei campioni

| File | Attesa Sculta XYZ in metri | Cosa cerca la prova |
|---|---|---|
| [crate](../examples/crate.sculta) | 1,20 × 0,80 × 0,90 | Cinque parti, helper escluso, camera ortografica aggiuntiva. |
| [door](../examples/door.sculta) | 1,08 × 0,19 × 2,10 | Piastra e pomolo distinti, origine `Cardine` sul bordo sinistro. |
| [barrel](../examples/barrel.sculta) | 0,71 × 0,71 × 0,96 | Due anelli e solido di rivoluzione; la pancia domina il diametro. |
| [arch](../examples/arch.sculta) | 2,40 × 0,32 × 2,80 | Estrusione ruotata in verticale. Confermare a vista il vano libero. |
| [bench](../examples/bench.sculta) | 1,60 × 0,50 × 0,46 | Due copie dello stesso supporto e una seduta. |
| [rover](../examples/rover.sculta) | 1,52 × 1,70 × 1,04 | Assi ruote, loft e origine di `ruota_as`, con segno della coordinata verificabile. |
| [pine](../examples/pine.sculta) | 1,80 × 1,80 × 3,00 | Tronco e tre chiome, quote cumulative. |
| [beacon](../examples/beacon.sculta) | 0,72 × 0,72 × 1,22 | Quattro nodi; confermare emissione a vista, non dal test strutturale. |
| [relic](../examples/relic.sculta) | 0,60 × 0,24 × 1,06 | Origine gruppo `Presa` distinta dalla base. |
| [wall](../examples/wall.sculta) | 2,00 × 0,24 × 3,00 | Tagli multipli; verificare visivamente il numero di asole e lo snap. |

## Controllo preliminare PowerShell

Dalla radice della skill, questo frammento usa il parser locale senza avviare gli script. Non sostituisce le prove con i binari.

```powershell
Get-ChildItem -LiteralPath .\scripts,.\tests -Filter *.ps1 | ForEach-Object {
    $tokens = $null; $issues = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($_.FullName,[ref]$tokens,[ref]$issues)
    if ($issues.Count) { throw ($issues -join "`n") }
    Write-Host "Sintassi accettata: $($_.Name)"
}
```

## Suite eseguibile

1. `tests/test-examples.ps1 -Workspace ... -Sculta ... [-Only crate,door]` verifica la versione, chiama l'exporter e il validatore per ogni asset, poi prova il rifiuto di quote deliberatamente errate e di una cartella già esistente. Interrompe al primo errore; i casi successivi restano non eseguiti. Per riprodurre scegli `-Only` e una cartella diversa. Nessun input esterno da `load()`.
2. Aggiungendo `-Godot` il runner prepara un progetto isolato, importa con l'editor console, raccoglie i log e richiede marker di successo, assenza di errori riconosciuti e codice zero. Usa un timeout esterno in automazione. Non lancia la scena principale di un progetto esistente. Esamina anche gli avvisi del motore.
3. L'import confronta nomi, misure trasformate, quota della base e presenza di materiali, più un'origine dove specificata. I gruppi non sono contati come mesh. `-Only door` consente di controllare l'asset più sensibile ai pivot. Se il motore rinomina gli elementi non indebolire automaticamente il test.
4. Apri **tutti** i report `eval.json` incluse le sezioni `warnings` e `lint`. Una verifica di contatto incompleta non è un via libera. Apri i PNG e registra il [rapporto](../templates/review.md). Solo dopo prova gameplay e renderer del progetto finale.

## Controprove manuali in copie di test

| Modifica | Risultato che deve impedire un falso positivo |
|---|---|
| `-ExpectedParts anta,piastra,falso` su `door.glb` | Fallimento del confronto nomi, a parità di numero. |
| `-MaxTriangles 1` su un campione valido | Rifiuto del budget, non di lettura. |
| In una copia del manifesto porta `pivot.xyz[0]` a 0 e passala a `check-import.gd` | Marker di fallimento o errore non zero; non accettare codici zero privi del marker OK. |
| Togli l'ultimo argomento del runner | Caricamento base, messaggio esplicito di contratto non verificato. |
| Copia `door.sculta` e rendi privato `pomolo` con prefisso `_` | La scena può essere chiusa ma va respinta per nodo mancante. |
| Modifica solo il colore del coperchio della cassa | È possibile che il test strutturale resti verde: la difformità deve emergere nella revisione visiva. |

## Manutenzione

Per migrare da 0.4.7 confronta prima `--help`, `spec`, schema JSON di `eval` e `inspect` per uno e più nodi, inclusi assi e gruppi. Ripeti i casi positivi e negativi in isolamento prima di cambiare il controllo di versione in `scripts/common.ps1`. Non allargare automaticamente la lista delle versioni accettate. Se approvi una nuova sagoma aggiorna insieme sorgente, contratto e prove e conserva la revisione precedente. Rimuovi solo cartelle di prova identificate e autorizzate.
