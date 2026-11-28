# Game design

## Stato e visione

Questo documento descrive il design previsto di VOIDFLEET. Negli Step 2–7 sono implementati dati, targeting, simulazione, controller e applicazione giocabile: combattimento automatico a 1x, pausa, velocità 0.5x/1x/2x, riavvio e feedback placeholder. Il motore produce WIN, LOSS, DRAW, STALEMATE e TIMEOUT; la demo attuale termina in DRAW al tick 1020. Nessuna meccanica delle milestone successive è implementata. Lo stato tecnico effettivo è riportato nel [README](../README.md); i dettagli non definiti sono nelle [questioni aperte](DECISIONS.md#questioni-ancora-aperte).

VOIDFLEET è un videogioco indie sci-fi roguelike auto-battler single-player per Windows. L'ambientazione parte dal collasso della rete AI delle colonie e dall'abbandono del Sistema Solare. Una nave militare di recupero costituisce il riferimento narrativo; trama, personaggi e dettagli della missione restano da definire.

## Combattimento e posizionamento

- Combattimento automatico in tempo reale, con pausa e velocità 0.5x, 1x e 2x.
- Griglia 8×6: prime tre righe riservate ai nemici, ultime tre al giocatore.
- Massimo 8 unità per squadra.
- Unità immobili durante il combattimento, inizialmente con occupazione di una casella ciascuna.
- Il posizionamento influenza targeting, gittata e sinergie.

Il targeting approvato e implementato seleziona il nemico vivo più vicino entro la gittata inclusiva, usando Manhattan e, a pari distanza, l'ID numerico minore. Un attaccante morto non seleziona bersagli. Non sono previsti ostacoli, coperture o linea di vista nella Milestone 1. Lo Step 4 applica il danno fisso della definizione, aggregato per bersaglio; gli attacchi raccolti nello stesso tick si completano anche se l'attaccante viene eliminato. Il limite è 10800 tick simulati, pari a 180 secondi di combattimento; non è la durata della run roguelike. Non sono definite conseguenze roguelike degli esiti.

## Unità

Classi previste: VANGUARD, STRIKER, ARTILLERY e SUPPORT.

Fazioni previste: TITAN, PHANTOM, NEXUS, SWARM e LEGION.

Le statistiche e proprietà previste comprendono HP, armatura, danno, velocità d'attacco, gittata, energia, abilità, fazione, classe e protocollo. La loro presenza nel design non implica implementazione anticipata di tutti i sistemi.

Unità di esempio: Bastion, Ripper, Longshot, Medic, Hacker e Phantom. Lo Step 2 assegna dati provvisori a Bastion, Ripper, Longshot e Medic per verificare le istanze e lo scenario; classi, fazioni e numeri non rappresentano il bilanciamento definitivo. Medic non cura. Hacker e Phantom restano nomi senza definizioni. Il nome dell'unità Phantom non determina automaticamente un'appartenenza alla fazione PHANTOM.

Il giocatore può mantenere separati i duplicati o fonderli facoltativamente. Costi, requisiti e risultati delle fusioni restano aperti.

## Reclutamento ed economia

Il reclutamento avverrà tramite shop casuale e ricompense. Lo shop futuro prevede 5 slot, refresh a pagamento ed equipaggiamento.

Credits è la valuta iniziale prevista; Scrap e Data sono valute future. Prezzi, guadagni e impieghi specifici non sono ancora definiti.

Combat protocols, Command Bandwidth, equipaggiamento e rarità sono meccaniche future. Non sono fissati effetti, limiti, categorie o algoritmi; non fanno parte dell'infrastruttura attualmente implementata.

## Struttura roguelike

La mappa prevista è ramificata e comprende i tipi di nodo Combat, Elite, Shop, Laboratory, Wreckage, Event e Boss.

La run prevede tre settori più un boss finale e una durata obiettivo di circa 30–45 minuti. Distribuzione dei nodi, numero di incontri e contenuti dei settori restano da progettare.

The Ark è il sistema previsto di meta progression. Sblocchi, risorse persistenti, modalità di avanzamento e salvataggi non sono ancora definiti.

## Direzione artistica

Pixel art sci-fi con palette blu, ciano, rosso, viola e bianco freddo. Risoluzione, scala dei pixel, asset, animazioni e direzione audio restano aperti. Il Combat Prototype prevede rendering placeholder, non asset definitivi.

## Perimetro di sviluppo

Lo Step 8 ha verificato il Combat Prototype esistente senza introdurre meccaniche:
104 test superati, zero fallimenti; 20 riavvii e battaglie riproducibili. La demo
simmetrica termina in DRAW al tick 1020, mentre WIN e LOSS sono verificati nei test.
L'approvazione formale della Milestone 1 resta al proprietario del progetto.

L'ordine delle milestone è vincolato dalla [roadmap](ROADMAP.md). Le meccaniche future non autorizzano l'implementazione anticipata. Ogni nuovo dettaglio di design richiede discussione e approvazione prima di diventare una decisione definitiva.
