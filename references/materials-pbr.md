# Materiali, normali e texture

Separa quanto Sculta scrive nel GLB da quanto lo shader deve fare in gioco. Riferimenti: [S2, K1, G3, B1–B3](sources.md). Indicazioni artistiche ed esempi numerici sono scelte di prova.

## 1. Un dizionario minimo per famiglia

| Ruolo | Nome | Colore sRGB 0..1 | Metallic / roughness iniziali |
|---|---|---|---|
| Supporto opaco | `basalto` | 0.13, 0.18, 0.23 | 0 / 0.76 |
| Lamiera verniciata | `oceano` | 0.12, 0.40, 0.46 | 0 / 0.62 |
| Comando verniciato | `segnale` | 1.00, 0.61, 0.12 | 0 / 0.43 |
| Metallo esposto | `ottone` | 0.84, 0.60, 0.25 | 1 / 0.38 |

Non sono misure di laboratorio. Parti dal materiale **esposto**, non dal materiale interno: la vernice non diventa metallica solo perché il supporto lo è. La roughness controlla la distribuzione del riflesso; non correggere in albedo un problema di riflessioni ambientali. Valori intermedi di metallic possono rappresentare transizioni o miscele, non un cursore generico della brillantezza.

```sculta
def blocco(d) = box(d,d,d,z0=0) | bevel(vertical,d*0.06,segs=2)
vernice = blocco(0.30) | mat("oceano",color=(0.12,0.40,0.46),roughness=0.62)
metallo = blocco(0.30) | move(0.40,0,0) | mat("ottone",color=(0.84,0.60,0.25),metallic=1,roughness=0.38)
```

Sculta interpreta i colori come sRGB e converte i fattori del GLB. Non linearizzare due volte. `mat("oceano")` **non** richiama automaticamente i parametri della definizione precedente. Ripeti la definizione completa o usa una macro coerente. Per variazioni reali usa nomi distinti. Se ti servono molti colori sullo stesso shader valuta `vcolor` e la lettura del colore vertice in Godot invece di produrre una superficie per tinta.

## 2. Scelta della tecnica

| Fenomeno | Geometria quando… | Superficie quando… |
|---|---|---|
| Scanalatura | apre un vuoto o cambia ombra e profilo | è un'incisione piatta, limitata a riflessi e normali |
| Cerniera | muove pezzi, serve una sede | è stampata su un oggetto distante |
| Segnale luminoso | deve leggersi come volume anche da spento | è una scritta, maschera o spia senza spessore |
| Sporco | altera il contorno, es. muschio a ciuffi | colora cavità o modifica ruvidità |

`emissive` e `emissive_strength` non garantiscono alone, illuminazione indiretta né una luce proiettata sull'ambiente. Configura tali effetti nel renderer e controlla la leggibilità a effetto disattivato. Per vetri confronta un sostituto opaco stilizzato, alpha e transmission. `alpha<1` produce BLEND nel GLB, non una garanzia sull'ordinamento di superfici sovrapposte. Le estensioni `KHR_materials_*` vanno controllate dopo import. Non abilitare double-sided per nascondere normali invertite.

## 3. UV, bake e dettaglio vicino

1. Blocca sagoma e triangolazione di destinazione. Valuta spigoli duri e posiziona le cuciture su bordi e zone meno visibili. `unwrap(angle=45,margin=0.01)` è un punto di partenza, non garanzia di UV da consegna. Per un faceted valuta `flat()`; per superfici continue `smooth(angle=35)` da adattare. Gli angoli fra settori di un cilindro regolare sono `360/n`: a 8 settori sono 45°, a 16 sono 22,5°. Valuta la soglia anche rispetto ai bordi delle calotte.
2. Applica una griglia con numeri e frecce. Confronta dimensione dei quadrati su pezzi adiacenti, distorsione e specchiature. **Esempio:** faccia di 0,8 m con obiettivo progettuale 256 texel/m → circa 205 texel utili, non l'intera risoluzione dell'atlante. Prevedi dilatazione dei bordi per le mip effettive e verifica da lontano. Non confondere UV di colore e seconda UV per lightmap senza sovrapposizioni.
3. Per un bake high→low downstream allinea entrambe le versioni, conserva la triangolazione low, separa parti ravvicinate che proietterebbero raggi sul vicino, regola cage o distanza di proiezione. Ispeziona bordi, viti e specchiature con luce radente. Un bake di normal map non cambia il profilo. Se cambi triangolazione o tangenti dopo il bake, riesamina le cuciture.
4. Nei materiali Godot: albedo ed emissione come colori; normal, roughness, AO e metallic come dati. Normal map in convenzione OpenGL (+Y): se i rilievi risultano scavati verifica il canale verde, non invertirlo alla cieca. ORM è **R** occlusione, **G** roughness, **B** metallic. In glTF, occlusion e metallicRoughness possono riferirsi alla stessa immagine ma sono riferimenti distinti.
5. Verifica le superfici reali in Godot. Usa override di superficie se devi cambiare solo una parte, non `material_override` globale per errore. Per stati per istanza evita di modificare una risorsa condivisa da tutte le copie; progetta varianti o parametri per istanza compatibili con lo shader.

## 4. Limite pratico di Sculta 0.4.7

Il percorso GLB → Sculta → GLB può mantenere determinate immagini colore ed emissione su `TEXCOORD_0`, ma scarta mappe normal, occlusion e metallic-roughness e ricalcola normali/tangenti. Non conserva rig, animazioni o camere. Mantieni sorgenti e materiali finali separati. Esegui i ritocchi di texture dopo il congelamento della geometria, senza sovrascrivere l'originale. Consegna un registro di ciò che è effettivamente nel file e di ciò che richiede la scena Godot.
