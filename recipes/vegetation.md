# Vegetazione · forma, habitat e costo di un bosco

Campione: [pine.sculta](../examples/pine.sculta). Quattro solidi opachi, tronco e tre masse di chioma. L'eliminazione dei piani trasparenti è una scelta per questo stile, non una regola su ogni albero.

## Progetta prima il bordo del gruppo

1. Disegna l'albero su un asse di crescita. Il campione ha diametro massimo 1,80 m e altezza 3,00 m. Leggi il contorno fra strati: riducendo troppo la differenza di raggio fra livelli il profilo diventa una colonna. Controlla la vista dal basso se il giocatore può avvicinarsi.
2. Crea varianti per masse, non rumore per vertice: una alta e stretta, una più larga a metà, una con cima spostata ma tronco ancora sul punto di ancoraggio. Modifica altezze ricalcolando le quote di partenza; evita spazi fra fronde e tronco. Per scale diverse mantieni rapporti di chioma compatibili con le distanze di attraversamento.
3. Per la top-down separa direzione del percorso e copertura delle chiome. Verifica se l'albero nasconde il giocatore nel punto di interazione. Prima di pensare a una dissolvenza trasparente prova disposizione e potatura del profilo.

## Esempio: gruppo deterministico

```sculta
_cespuglio = icosphere(0.35,subdiv=1) | scale(1.0,0.82,0.74) | align_z0(0) | flat()
  | mat("foglia",color=(0.19,0.42,0.25),roughness=0.9)
inst(_cespuglio,at=[((i%4)*1.3+0.2*rand(i,2),(i//4)*1.4+0.2*rand(i,3),0) for i in range(12)],name="cespuglio",group="Radura")
```

Il seme rende confrontabili le prove. Qui la griglia limita la sovrapposizione; non conosce pendii, pendenze massime, terreno o corridoi. Per una mappa finale escludi sentieri, separa zone umide e asciutte, alterna masse dense e radure. Disponi sul terreno in Godot o in uno strumento dedicato se occorre campionare altezze.

## Dal singolo al bosco

- Conserva collisione dove conta (spesso tronco), con chioma visiva distinta. Un cilindro sull'intera chioma può creare una barriera invisibile.
- Per vento da shader mantieni ferma la radice con una maschera verificata. Prova sull'ampiezza massima: l'AABB a riposo del runner non tiene conto dello spostamento dei vertici.
- Confronta chiome opache e fogliame ritagliato sulla stessa scena e GPU. Controlla overdraw, ombre, frange e shimmer alla distanza critica. Dividi MultiMesh per aree se la visibilità è locale.

**Prova:** attraversare il limite del bosco di giorno e al controluce; verificare il corridoio da entrambi i versi e la stabilità del profilo nel cambio di LOD. [Prestazioni](../references/mesh-optimization.md).
