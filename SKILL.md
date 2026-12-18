---
name: sculta-cli-godot
description: "Progetta, modella, esporta e controlla asset 3D originali per Godot 4 con Sculta-Pipe e la CLI nativa Windows. Usala per file .sculta e GLB, prop, kit modulari, parti mobili, varianti stilistiche, PBR, budget e verifica dell'import. Solo PowerShell, senza MCP."
compatibility: "Windows; PowerShell; Sculta nativo 0.4.7. Per i test opzionali: editor Godot 4 con --headless e --import."
---

# Sculta CLI → Godot · Asset di gioco

Obiettivo: produrre un sorgente ripetibile, un GLB delle dimensioni e parti richieste e prove separate di geometria, aspetto e comportamento. Non confondere un file chiuso con un asset giocabile.

## Vincoli

- Per Sculta usa solo la CLI nativa da PowerShell. Niente MCP, npm, modifiche al PATH, policy o configurazione dell'utente. Se manca un prerequisito, segnala quale e fermati su quel passaggio. Puoi consegnare sorgente e istruzioni, non risultati simulati.
- Esegui solo binari conosciuti, su input attendibili; non installare nulla. Nessuna sovrascrittura senza conferma. Lavora fuori da `res://`, in una cartella nuova per revisione. Non avviare il progetto reale, non pubblicare e non generare collisioni senza autorizzazione.
- Per ispezionare un GLB usa direttamente il validatore, mai un ciclo di reimport/export. Per modifiche parti dal `.sculta`. La reimportazione in Sculta può perdere mappe, skin e animazioni. Se servono scultura organica, rig o bake, delimita l'intervento; non prometterli con Sculta.

## Caricamento mirato

Risolvi riferimenti e script dalla directory di questa skill, non dal progetto. Leggi solo ciò che serve, con `read_skill` quando disponibile. Non trattare gli esempi come asset già collaudati.

| Decisione | Risorsa |
|---|---|
| Nuova famiglia, stile, palette, varianti | [Stili](references/game-art-styles.md) · [tavola](assets/style-atlas.png) · [brief](templates/asset-brief.md) |
| Sintassi e assi, UV, gruppi | [Linguaggio](references/sculta-language.md) |
| Sagoma, proporzioni, CSG, dettagli | [Modellazione](references/modeling-techniques.md) |
| Superfici e texture | [PBR](references/materials-pbr.md) |
| Budget, LOD, numero di istanze | [Ottimizzazione](references/mesh-optimization.md) |
| Origine, collisioni, staging, import | [Godot](references/godot-integration.md) |
| Errore o controllo finale | [Diagnosi](references/troubleshooting.md) · [revisione visiva](references/visual-review.md) · [rapporto](templates/review.md) |
| Motivazioni e compatibilità | [Fonti](references/sources.md) · [uso e test](README.md) |

Scegli una ricetta pertinente: [architettura](recipes/architecture.md), [kit modulari](recipes/modular-assets.md), [arredi](recipes/furniture.md), [veicoli](recipes/vehicles.md), [vegetazione](recipes/vegetation.md), [equipaggiamento di fantasia](recipes/weapons.md), [oggetti e segnali di gioco](recipes/gameplay-props.md).

## Procedura

1. **Definisci il risultato.** Cerca prima riferimenti, convenzioni, camera e renderer del progetto. Distingui sfondo, interattivo, prop in mano e protagonista. Fissa misure XYZ, fronte, punto d'appoggio, parti indipendenti, stati e vincoli irrinunciabili. Chiedi solo dati decisivi mancanti. Se lo stile è libero proponi una direzione esplicita, senza inventare budget. Per una serie approva un campione prima di moltiplicarlo.
2. **Prova le masse.** Disponi volumi primari in metri, poi forme secondarie che spiegano la funzione. Valuta sagoma nera, vuoti e scala alla camera di gioco. Non decorare una forma illeggibile. Se il riferimento è un gioco, ricava proprietà generali e crea una soluzione originale.
3. **Modella.** Sorgente autonomo UTF-8 senza BOM. Z alto, fronte consigliato −Y → +Z in Godot. Usa nomi stabili, parametri, `_ausiliari`, `group` con perno esplicito per più pezzi mobili. `--scene` include tutte le parti pubbliche; non fare unioni solo per esportarle. Scegli bevel, normali e materiali in funzione della distanza. `--strict` è obbligatorio.
4. **Esporta e controlla.** I wrapper fissano versione e binario, vietano import da script e scrivono in una directory nuova. Adatta l'esempio al contratto reale. `$skill` indica il percorso risolto della skill; esempio eseguito dalla sua radice, con cartella di lavoro esterna libera.

```powershell
$skill = (Get-Location).Path
$cli = (Get-Command sculta.exe -CommandType Application -ErrorAction Stop).Source
$p = @{
    Sculta=$cli; Source=(Join-Path $skill 'examples\crate.sculta')
    OutDir='..\studio-crate-r01'; SizeXYZ=@(1.2,0.8,0.9)
    ExpectedParts=@('slitta','cassa','coperta','fermo_sx','fermo_dx')
    Camera=(Join-Path $skill 'examples\camera-crate.json')
}
& (Join-Path $skill 'scripts\export-glb.ps1') @p
```

Per la sola lettura: `& (Join-Path $skill 'scripts\validate-glb.ps1') -Glb $file -Sculta $cli`. Controlla `$LASTEXITCODE` subito dopo eventuali comandi nativi manuali. Gli script PowerShell propagano errori con `throw`. Mai usare `--no-strict`. Leggi `eval.json` (inclusi `warnings` e `lint`) e `inspect.json`: ferma la consegna su errori, parti mancanti, intersezioni non motivate o controlli essenziali assenti. Verifica le dimensioni in metri **Sculta XYZ**, non Godot XYZ. Per una sola mesh usa `-ExpectedCount 1` e verifica il nome in Godot.

5. **Correggi osservando.** Apri davvero i PNG. Confronta quad e camera reale o equivalente con il brief. Annota il difetto, cambia una sola famiglia di parametri e ripeti con revisione nuova, stessa camera e stessi vincoli. Se non puoi vedere il risultato, chiedi lo screenshot; non dichiarare l'approvazione estetica. Non continuare a iterare senza evidenza di miglioramento.
6. **Importa se autorizzato.** Prova prima in un progetto isolato secondo la guida Godot. I controlli headless non verificano il rendering né il gameplay. In gioco testa pivot in movimento, ingombro, transizioni di stato, collisioni richieste e leggibilità; misura le prestazioni sul target se richiesto.
7. **Consegna.** Elenca file, versione, dimensioni misurate, nodi, triangoli, avvisi e controlli separati: superato, fallito, non eseguito con motivo, non applicabile. Distingui sempre la proposta dal dato misurato e indica l'azione mancante più importante.
