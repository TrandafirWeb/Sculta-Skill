# Modellazione per la camera, non per il turntable

Prassi proposta per asset rigidi. La sintassi è documentata in [S2–S4](sources.md); il razionale della gerarchia visiva viene da [A1](sources.md). Le dimensioni che seguono sono esempi, non standard ergonomici.

## 1. Analisi della forma

Prima di scrivere geometria descrivi il soggetto senza nominarlo. «Massa bassa, due fermi luminosi sul lato lungo, coperchio che sporge» consente un test più preciso di «cassa bella». Per un oggetto a distanza servono anche indizi verso l'alto, per uno in prima persona contano il bordo vicino e il profilo laterale.

| Livello | Responsabilità | Test di sottrazione |
|---|---|---|
| Primario | Ingombro, posa e impronta; identifica la famiglia | Togli materiali e particolari: cosa rimane riconoscibile? |
| Secondario | Funzione, articolazione, apertura, impugnatura | Nascondilo: si capisce ancora da dove interagire? |
| Terziario | Scala, storia, usura, costruzione | Se sparisce alla camera reale e non influenza il gioco, evita geometria dedicata. |

Esegui questo test due volte: con silhouette uniforme su sfondo chiaro e poi con tre masse di valore su sfondo di gioco. La silhouette non può rivelare i dettagli interni: se due stati differiscono solo su una faccia, rendi verificabile quell'indizio con la camera prevista. Mantieni una zona di riposo attorno al punto d'interazione. Evita tangenze fra sagome importanti, come maniglie allineate esattamente a uno spigolo.

## 2. Quanto dettaglio è visibile?

Per camera ortografica con altezza di campo `H` al piano d'immagine e viewport verticale `P`: `pixel ≈ lunghezza_proiettata × P / H`. Per prospettiva, segmento parallelo al piano, vicino al centro e a profondità ottica positiva `d`: `pixel ≈ lunghezza × P / (2 d tan(FOV_verticale/2))`. Converti gradi in radianti nella funzione matematica. Non usare indiscriminatamente distanza euclidea o FOV orizzontale. Con camera obliqua misura gli estremi proiettati o usa lo screenshot.

Esempio: nella [camera ortografica della cassa](../examples/camera-crate.json), 540/5,4 = **100 px/m**. Un bordo parallelo all'immagine largo 8 mm occupa 0,8 px prima dell'antialiasing. Se è l'unico indizio di apertura, non limitarti a suddividerlo: allarga la massa o cambia contrasto. Per un first-person il medesimo dettaglio può invece meritare un bevel.

Per una sezione circolare regolare inscritta di raggio `R` pixel e `n` lati, la massima freccia geometrica è `e = R × (1 − cos(π/n))`. Per `0 < e_lim < R`, scegli almeno `ceil(π / acos(1 − e_lim/R))`, mai meno di tre. Esempio `R=40`, `e_lim=0,5` implica 20 lati. È un criterio di progettazione, non una garanzia contro aliasing, prospettiva o riflessi. Verifica il profilo nel frame più vicino e arrotonda a un multiplo di quattro solo se aiuta l'allineamento.

## 3. Scegli una topologia di costruzione

1. **Profilo prima dei tagli.** Una forma prevalentemente costante lungo un asse è candidata a `extrude2d` (arco). Se ruota attorno a un asse, traccia il mezzo profilo e usa `revolve` (botte). Per una cabina che si restringe, usa `loft` e fai corrispondere gli angoli. Evita decine di box sottrattivi per descrivere una singola curva.
2. **Vuoto funzionale.** Progetta prima il corridoio o il volume occupato da mano, personaggio o pneumatico. Se deve essere visibile attraverso una fessura o sporgere dal profilo, una normal map non basta. Se il vuoto serve solo al movimento, verifica anche il proxy fisico.
3. **Vero assieme o solido unico?** Una cerniera resta separata. In un solido unico due parti da unire devono sovrapporsi di un margine controllato rispetto alla scala. Evita contatto puntiforme o complanare ambiguo. Per tagli passanti il cutter supera entrambe le facce; per una tasca lascia fondo misurabile. Usa `at=[...]` per pattern di foratura. Ricontrolla `section` a quote che non coincidano con spigoli.
4. **Raccordi con funzione.** Disegna una gerarchia: bordi portanti più larghi, dettagli secondari più stretti, contatti modulari piani. `bevel(vertical,...)` prima di `shell` per una scatola cava; mantieni il raggio compatibile con pareti e fessure. Se il risultato perde spessore o chiude un varco, torna al profilo, non nascondere la falla con lo smoothing.
5. **Normali.** `flat` per piani grafici. Uno smoothing che fonde due facce ortogonali può incurvare visivamente la parete. Valuta il pezzo con luce radente: se il riflesso si piega sul pannello, rivedi angoli, larghezza e normali prima di modificare la roughness. Le normali pesate non aggiungono silhouette. Se il profilo non è tondo, servono più segmenti o una scelta più grafica.

## 4. Esempio: cassa a confronto

La [cassa](../examples/crate.sculta) ha una slitta rientrante, corpo, coperchio e due fermi. La slitta crea un'ombra di contatto, il labbro separa l'apertura, i fermi indicano il fronte. Per una top-down verticale i fermi anteriori possono sparire: prova una linguetta sulla faccia superiore, riducendo lo spessore del coperchio della stessa quota se il volume totale è bloccato. Ricontrolla misure e nomi. In un gioco dove la cassa si apre, progetta il gruppo rotante **prima** della linguetta: non far seguire alla slitta il movimento del coperchio.

## 5. Confini della procedura

Una mesh chiusa triangolata non è una retopologia per deformazione. Per personaggi morbidi: separa uno studio dei volumi da retopologia, loop di deformazione, UV finali, pesi e rig in DCC. Esamina pose estreme di spalla, gomito e bocca nel software adatto. Per capi sottili evita spessori casuali solo per superare strict. Per texture e bake prosegui con [materiali](materials-pbr.md). Per una ripetizione fitta controlla prima il [costo della scena](mesh-optimization.md).
