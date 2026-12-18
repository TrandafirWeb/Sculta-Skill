# Equipaggiamento fantasy · reliquia a martello

Oggetto di scena non funzionale per un personaggio di fantasia. Base: [relic.sculta](../examples/relic.sculta). La ricetta tratta solo forma, impugnatura virtuale, leggibilità e allineamento al rig di gioco.

## Dal gesto alla sagoma

1. Parti dall'animazione o dalla posa di prova. Registra mano dominante, verso del palmo, asse locale del socket, inquadratura e ingombro ammesso nel fotogramma. Non usare il centro del bounding box come riferimento di presa per comodità.
2. Il campione ha manico verticale, testa larga e una gemma che rompe la simmetria verticale. La testa è la caratteristica primaria, l'asta esprime il gesto, la gemma è il segnale di stato. Per una variante rara cambia la parte secondaria senza cancellare la sagoma identificativa.
3. Il gruppo `Presa` ha perno Sculta `(0,0,0.22)` → Godot `(0,0.22,0)`. Se agganci l'intera radice del GLB, non hai automaticamente allineato quel gruppo alla mano. Nella scena contenitore applica la trasformazione inversa dell'aggancio locale affinché `T_mondo_oggetto × T_oggetto_presa = T_mondo_mano`. Non cambiare simultaneamente scala e rotazione per correggere uno scarto di origine.
4. Controlla la forma nello spazio negativo tra braccio e busto. Una gemma invisibile nell'inquadratura principale non può essere l'unica indicazione di carica. Prova una modifica di sagoma o di posizione accompagnata da una variazione luminosa, non solo un cambio di tonalità.

## Tre viste, tre rischi

| Vista | Rischio | Prova |
|---|---|---|
| Prima persona | Ingombro sul centro di puntamento; taglio del near plane | Inquadratura reale, riposo e posa estrema, due FOV previsti dal gioco. |
| Terza persona | Compenetrazione con spalle o terreno | Ruota il personaggio e controlla pose di corsa, attesa e interazione. |
| Inventario | Sagoma piatta letta come un bastone | Profilo a tre quarti, miniatura al pixel target e sfondo del menu. |

Il volume di interazione del gioco è un dato separato dalla mesh. Se serve, confrontane l'estensione con il gesto visualizzato e controlla che un cambio estetico non modifichi regole di gioco. Prova il socket nel rig reale, non dedurne la correttezza da un GLB privo di scheletro.
