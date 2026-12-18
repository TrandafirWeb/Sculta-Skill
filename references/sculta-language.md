# Sculta-Pipe 0.4.7 · promemoria per asset

Riferimenti [S1–S5](sources.md). In caso di dubbio confronta il binario locale con la documentazione della **stessa** versione. Le istruzioni per WASM, sessioni persistenti e servizi non si trasferiscono alla CLI nativa. Ogni esecuzione riparte dal sorgente.

## Consultare il binario

In PowerShell con `$cli` già verificato usa `& $cli spec` o `& $cli spec --topic scene`. Controlla `$LASTEXITCODE` immediatamente. `--help` elenca le opzioni generali; `help eval` la sintassi. Per un file attendibile senza import: `& $cli lint --strict --no-fs --json $src` produce diagnostica senza esportare. La CLI in 0.4.7 compone `eval --strict --critique --scene --json --out ... --render ... --view quad ...`. Il wrapper lo fa e controlla che i file non siano vuoti. `--out` separa percorsi anche per virgola.

**Perché `--scene`:** una scena con due variabili mesh finali ma senza il flag può esportare solo la seconda. Una lista di mesh usata al posto di un solido equivale a un'unione, non a una gerarchia di nodi. Usa `inst` per repliche e gruppi per movimenti comuni. I percorsi di gruppo non sono nomi di mesh da includere in `ExpectedParts`.

## Coordinate che evitano errori

- Sculta: sistema destro, Z in alto; qui si sceglie −Y come fronte. In `.glb` il punto `(x,y,z)` diventa `(x,z,-y)` in metri. Le lunghezze XYZ diventano `(sx,sz,sy)`; il segno riguarda le coordinate e le direzioni, non le dimensioni. Il minimo su Z in Godot viene dal **massimo** su Y in Sculta cambiato di segno. Non ruotare due volte.
- `units("m")` è esplicito, non obbligatorio. Con `units("mm")`, `box(1200,800,900)` misura 1,20 × 0,80 × 0,90 m in assi Sculta; il validatore rilegge il GLB Y-up con `--yup --unit m` tornando agli assi di modellazione. Non passare 1200 al validatore.
- Le primitive sono centrate salvo posizionamento. `at=(x,y,z)` pone il centro; `z0=` fissa la quota inferiore, con precedenza su Z. `align_z0(v)` agisce sul solido già costruito. `on(base,gap=...)` corregge Z, **non** centra XY. `rot` è in gradi: ruotare un pezzo traslato può farlo orbitare. Modella attorno all'origine, ruota, poi trasla e assegna il pivot.

## Sorgente minimo autonomo

```sculta
units("m")
w = 0.84
t = 0.06
_hole = cyl(0.038,t+0.04,segs=12)
plate = box(w,0.24,t,z0=0)
  | bevel(vertical,0.025,segs=1)
  | cut(_hole,at=[(i*0.26,0,t/2) for i in range(-1,2)])
  | mat("lacca",color=(0.12,0.40,0.46),roughness=0.62)
section(plate,t/2)
```

La piastra ha tre fori passanti. A metà quota cerca il contorno esterno e tre anelli interni; un unico anello non dimostra i fori. Sintassi proposta, da eseguire in strict. Commenta con `#`; `//` è divisione intera. Riassegna `plate = plate | ...` per modificare un oggetto. `_hole` resta locale. Usa `del("nome")` solo per parti della scena, non come operazione sui file.

## Scelta della costruzione

| Risultato | Strumento e osservazione |
|---|---|
| Massa, tubo, pneumatico | `box(sx,sy,sz)`, `cyl(r,h,axis=x)`, `pipe(ro,ri,h)`. Asse senza virgolette. Più segmenti non cambiano il raggio nominale ma cambiano il profilo inscritto. |
| Silhouette estrusa | `extrude2d([(x,y),...],z0,z1,holes=...)`; evita autointersezioni e punti doppi. Vedi [arco](../examples/arch.sculta). |
| Vaso, colonna, botte | `revolve([(r,z),...],segs=...)` attorno a Z. Profilo aperto chiuso verso l'asse; per un anello ripeti il primo punto alla fine. |
| Cabina, scafo, gemma | `loft([(z,[(x,y),...]),...])`. Stesso numero e ordine di vertici, stesso primo angolo per anello. Con numeri diversi può ricampionare. |
| Maniglia, cordone | `tube([(x,y,z),...],r=...)`, `arc_tube(center=...,rx=...,rz=...,start=...,end=...,r=...)`; curva e sezione non circolare: `sweep(profile,path)`. |
| Roccia e chioma | `icosphere(r,subdiv=1)` → 80 facce; `sphere(r,segs=8,rings=4)` ha poli. Scegli per lettura dei piani, non per abitudine. |
| Lamiera e spessore | `shell(t,open_top=true)` su un solido adatto. `sheet` e `solidify` richiedono controllo di spessore e autointersezioni. |
| Ritmo | `array(n,step=(dx,dy,dz))`, `radial(n,r=...,axis=z)` per geometria ripetuta; `inst` per nodi che condividono mesh. |
| Finitura | `bevel(vertical,w,segs=1)`, `inset(top,amt,depth=...)`, `extrude(top,d)` con `d` non nullo. Non indovinare indici. Seleziona dopo aver valutato com'è cambiata la topologia. |

### Gruppi, assi e copie

```sculta
def tassello(w=0.1) = box(w,0.08,0.20,z0=0) | mat("pietra",color=(0.47,0.50,0.54))
_blocco = tassello(0.14)
inst(_blocco,at=[(0.2*i,0,0) for i in range(5)],name="dente",group="Muro/Cresta")
```

Riserva `dente_0` … `dente_4`; controlla i nomi effettivi. Per tre copie con scale diverse preferisci un elenco di tre triple. `rand(i,seed=7)` è deterministico con indici interi; salvare il seme aiuta il confronto fra revisioni. Evita varianti casuali sui punti di snap.

- `| pivot("center")` sposta l'origine esportata di un pezzo lasciandolo in posizione; non serve a traslare l'asset. Un pivot per parte può impedire il riuso della mesh. `--pivot base` cambia il predefinito per **ogni** parte.
- `| group("Cardine",pivot=(-0.54,0,0))` fissa l'origine del genitore in coordinate mondo Sculta. Gli altri pezzi usano `| group("Cardine")` senza sovrascriverla. Il gruppo conserva le posizioni nel mondo, anche con pivot figlio separato. Per perni in cascata usa percorsi distinti. Esempio: [porta](../examples/door.sculta).

### Quando aprire le specifiche

`scene`: origini, gruppi e istanze. `uv` o `normals`: `smooth`, `flat`, `unwrap`, tangenti e `decimate`. `curves`: Bézier, NURBS e sweep. `deform`: bend, twist, taper e lattice. `remesh`: ricostruzione voxel, bisezione e import. Riduci il problema a una funzione per volta se la firma non è accettata. I wrapper usano `--no-fs`: per progetti con `load` fermati e richiedi una directory di import autorizzata; non ampliare l'accesso di default.
