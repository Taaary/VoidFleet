# Architettura tecnica

## Stato e piattaforma

Piattaforma prevista: Windows, LÖVE2D 11.5 e LuaJIT, con codice compatibile con Lua 5.1/LuaJIT.

Sono implementati infrastruttura, dati, simulazione, controller temporale e prototipo LÖVE giocabile con input ed effetti placeholder. Lo Step 8 di revisione finale è eseguito: pronto tecnicamente per la revisione del proprietario, senza approvazione formale della milestone.

## API implementate nello Step 2

- [grid.lua](../src/sim/grid.lua): costanti columns=8, rows=6, maxUnitsPerTeam=8; isValidCoordinate(column,row), isValidTeam(team), isInZone(team,column,row); manhattan(c1,r1,c2,r2); new(), get(board,column,row), place(board,team,column,row,occupant).
- [unit.lua](../src/sim/unit.lua): validateDefinition(definition), createDeployment(definitions,deployment), che restituisce array di istanze e griglia occupata. Le operazioni invalide generano errori Lua; i predicati della griglia restituiscono booleani. Un inserimento rifiutato non modifica la griglia.
- [units.lua](../src/data/units.lua): catalogo indicizzato per ID testuale, uguale al campo id della definizione. HP e attacchi al secondo devono essere positivi; danno e gittata non negativi. Tutti finiti. Non è imposta integralità alle statistiche, soltanto alle coordinate.
- [demo.lua](../src/data/demo.lua): array denso di schieramenti con definitionId, team, column e row. Squadre interne enemy e player.

Ogni istanza contiene id numerico progressivo da 1 nell'ordine dello schieramento,
definition (riferimento condiviso), team, column, row, hp e attackElapsed=0.
Gli ID sono univoci all'interno dello scenario, riproducibili e privi di contatori
globali. Nello Step 4 attackElapsed viene usato come progresso adimensionale dell'attacco, non come secondi trascorsi.
Definizioni e schieramento non vengono mutati. Le tabelle condivise devono essere
trattate come dati di sola lettura dai chiamanti; non sono protette da proxy.

Valori interamente provvisori, incluse classi e fazioni:

| Unità | Classe | Fazione | HP | Danno | Attacchi/s | Gittata |
| --- | --- | --- | --- | --- | --- | --- |
| Bastion | VANGUARD | TITAN | 120 | 10 | 1 | 1 |
| Ripper | STRIKER | SWARM | 70 | 8 | 2 | 1 |
| Longshot | ARTILLERY | LEGION | 60 | 15 | 1 | 5 |
| Medic | SUPPORT | NEXUS | 65 | 5 | 1 | 3 |

Schieramento (colonna,riga): nemici ID 1–4 Bastion (3,3), Ripper (5,3),
Longshot (2,1), Medic (4,2); giocatore ID 5–8 Bastion (3,4), Ripper (5,4),
Longshot (2,6), Medic (4,5). Le coppie Bastion e Ripper contrapposte sono a
distanza 1 e reciprocamente in gittata. Lo scenario resta un insieme di dati; il targeting viene invocato separatamente.

## API implementata nello Step 3

[targeting.lua](../src/sim/targeting.lua) espone selectTarget(attacker, units):
restituisce il riferimento all'istanza selezionata oppure nil. Usa grid.manhattan,
esclude sé stessa, alleati e candidati con hp <= 0; seleziona il nemico più vicino
con distanza <= attacker.definition.range, con spareggio per ID numerico minore.
Un attaccante con hp <= 0 o gittata <= 0 restituisce nil. Lo zero resta ammesso
dalla validazione delle definizioni dello Step 2, senza permettere selezioni.

Precondizione: istanze valide dello stesso createDeployment, con squadre enemy/player,
coordinate valide e ID numerici univoci e stabili; units è una tabella delle istanze,
anche riordinata o con chiavi non sequenziali. Non si ripetono le validazioni del
costruttore. Non si ordinano né si modificano input, definizioni, HP o stato temporale.
Il confronto esplicito distanza/ID rende il risultato indipendente dall'ordine di pairs.
Non sono implementati ostacoli, coperture, linea di vista o strategie configurabili.

La suite [test_targeting.lua](../tests/test_targeting.lua) copre i 14 casi richiesti,
più gittata zero e caricamento del modulo senza API love. Verifica dello Step 3:
41 test complessivi superati, 0 falliti, exit code 0 tramite lovec .\\tests.

## API implementata nello Step 4

[combat.lua](../src/sim/combat.lua) espone combat.new(definitions, deployment)
e combat.tick(battle). new usa createDeployment e restituisce nuove istanze:
battle.units, tickCount (inizialmente 0), outcome (nil mentre attiva) ed events.
Questi campi sono consultabili ma il chiamante deve trattarli come sola lettura.
Le definizioni restano condivise; non si possono modificare durante una battaglia.
Velocità superiori a 60 attacchi/s sono rifiutate dal costruttore del combattimento.

tick avanza un singolo passo da 1/60 di secondo senza leggere tempo reale.
Ogni vivo incrementa attackElapsed di attacksPerSecond/60; pronto da 1 con
tolleranza assoluta 1e-12 per gli errori floating point. Attacca al massimo una
volta per tick, sottraendo 1 e limitando a zero eventuali residui negativi numerici.
Senza bersaglio, il progresso pronto viene limitato a 1. Non esiste quantizzazione
dell'intervallo tramite ceil: è mantenuto il progresso frazionario approvato.

Gli attacchi sono raccolti per ID crescente prima di modificare HP, usando
targeting.selectTarget. I danni fissi sono aggregati per bersaglio e applicati
centralmente per ID crescente, con HP limitati a zero. Ogni transizione a zero
produce una sola morte. Gli attacchi già raccolti restano validi se l'attaccante
muore nello stesso tick. La lista di istanze del chiamante non viene ordinata in loco.

Ordine eventi: ATTACK per ID attaccante, poi DAMAGE per ID bersaglio con DEATH
immediatamente dopo il relativo danno letale, infine eventuale BATTLE_END.
Ogni evento ha tick e type. ATTACK: attackerId, targetId, damage. DAMAGE:
targetId, amount (totale richiesto), applied (perdita HP effettiva), hpBefore,
hpAfter. DEATH: unitId. BATTLE_END: outcome.

Precedenza degli esiti: eliminazione (WIN, LOSS, DRAW), STALEMATE, TIMEOUT.
STALEMATE significa che nessun vivo può selezionare un avversario: basta una
direzione attaccabile per proseguire. Il danno zero non è uno stallo di gittata.
TIMEOUT scatta al tick 10800 se non esiste altro esito, dopo la sua risoluzione.
Alla creazione, zero unità per entrambe dà DRAW, solo giocatore dà WIN, solo
nemici dà LOSS; l'assenza iniziale di coppie attaccabili dà STALEMATE.
Questi esiti producono BATTLE_END al tick 0 in battle.events.

tick restituisce la lista degli eventi e la conserva come battle.events,
sostituendo soltanto gli eventi del tick precedente: nessuno storico.
Dopo la conclusione tick restituisce una nuova lista vuota e non modifica nulla,
neppure battle.events, che conserva l'ultimo tick. Il consumatore deve usare la
lista restituita per distinguere eventi nuovi da quelli già osservati.

Verifica Step 4: [test_combat.lua](../tests/test_combat.lua), 28 nuovi test;
suite completa 69 successi, zero fallimenti, exit code 0. La demo completa
termina in DRAW al tick 1020. Nessun uso delle API love nei moduli di simulazione.

## Controller temporale — Step 5

[fixed_step.lua](../src/core/fixed_step.lua) espone:

- new(battle): controller con battle, accumulator=0, speed=1 e paused=false.
- setSpeed(controller, speed): accetta soltanto 0.5, 1 o 2.
- setPaused(controller, paused): richiede un booleano.
- update(controller, dt): restituisce tutti gli eventi nuovi in ordine di tick.

Precondizione: battle creata da combat.new; campi del controller consultabili
senza modificarli direttamente. update valida sempre dt finito e non negativo,
anche in pausa o dopo la conclusione. Errori di input generano errori Lua.
Accetta min(dt,0.25) secondi reali, scarta l'eccedenza, moltiplica per speed
e conserva il residuo. Ogni passo completo 1/60 invoca soltanto combat.tick.
Una tolleranza assoluta di 1e-12 secondi evita la perdita numerica di tick;
residui negativi entro la tolleranza sono limitati a zero.

La pausa non aggiunge né consuma tempo; il cambio di velocità mantiene il residuo.
A conclusione si interrompe immediatamente il ciclo: il tempo già accumulato
rimanente resta congelato. Gli update successivi restituiscono una lista vuota
senza alterare battaglia o accumulatore. Gli eventi iniziali al tick 0 restano in
battle.events e non vengono riemessi dal controller. Gli eventi restituiti non
sono conservati in uno storico: il consumatore li deve elaborare a ogni update.

L'equivalenza tra frame rate vale a parità di tempo accettato e comandi applicati
agli stessi confini simulati, entro la tolleranza floating point. Frame oltre il
limite rallentano intenzionalmente la simulazione rispetto al tempo reale.
Con residuo inferiore al passo e velocità 2x si eseguono al massimo 30 tick/update.
Il controller non contiene input, rendering, macchine a stati o dipendenze dalle API love.

Verifica: [test_fixed_step.lua](../tests/test_fixed_step.lua), 22 nuovi test;
suite completa 91 successi, zero fallimenti, exit code 0. Demo integrata DRAW
al tick 1020 anche usando aggiornamenti reali sintetici da 1/120 secondo.

## Applicazione e renderer — Step 6

- [conf.lua](../conf.lua): LÖVE 11.5, titolo VOIDFLEET, finestra 1280×720 ridimensionabile con minimo 960×640; audio e fisica disabilitati perché inutilizzati.
- [main.lua](../main.lua): love.load crea la scena e prepara i font incorporati; love.update delega allo stato e love.draw al renderer. love.keypressed inoltra i tasti allo stato ignorando isrepeat; solo main gestisce love.event.quit per Esc. Non chiama combat.tick.
- [src/states/combat.lua](../src/states/combat.lua): new() crea battaglia e controller a 1x; update(scene,dt) delega esclusivamente a fixed_step.update e restituisce tutti gli eventi; keypressed(scene,key) gestisce i controlli; restart(scene) ricrea battaglia, controller e presentazione. Lo stato non usa API love e non modifica direttamente la simulazione.
- [src/render/combat.lua](../src/render/combat.lua): load() prepara font incorporati; draw(scene) legge battaglia, controller ed effetti senza modificarli. Disegna griglia, unità, HP, conteggi, pausa, velocità, tick, esito e legenda; nessuna copia delle definizioni o logica di simulazione.

Layout logico 960×640, scala uniforme e centratura ricalcolate a ogni draw dalle
dimensioni correnti. Le 48 celle sono 88×68 nello spazio logico. Prime tre righe
con fondo rosso/viola, ultime tre blu; unità nemiche rosse e giocatore ciano,
separatore viola, accenti blu elettrico e testo bianco freddo su blu notte.
Nessun asset esterno, shader o libreria UI. La simulazione e il core
restano invariati e non importano il renderer.

Verifica reale: love . ha aperto la finestra VOIDFLEET rispondente. Ispezionate
catture della sola finestra a 1280×720 e dopo ridimensionamento a 960×640:
griglia 8×6, otto unità nelle coordinate demo, nomi e HP leggibili e nessuna
sovrapposizione visibile. Entrambe mostrano tick 0 e contatori 4/8 per squadra.
Suite automatica esistente: 91 test superati, 0 falliti, exit code 0.
La prova visiva non equivale a test automatici del renderer né verifica altri
rapporti di schermo o configurazioni DPI. Il collegamento alla simulazione
attiva e ai controlli è stato successivamente realizzato nello Step 7.

## Integrazione giocabile — Step 7

scene contiene battle, controller, effects e result. ATTACK produce una linea
temporanea, DAMAGE un flash, DEATH un indicatore viola transitorio; l'aspetto
grigio con bordo esterno e la scritta ELIMINATA restano leggendo hp=0. BATTLE_END aggiorna
result, senza inventare un esito. Gli HP e i conteggi provengono dalla battaglia.

Tutti gli eventi restituiti dal controller, anche da tick diversi nello stesso
update, sono elaborati nell'ordine ricevuto. Ogni effetto contiene l'evento e un
tempo residuo: 0.18 secondi per attacco/danno, 0.35 per morte. Gli effetti scadono
in tempo reale anche durante la pausa o dopo l'esito; non esiste uno storico
illimitato e non vengono riutilizzati gli ultimi battle.events come eventi nuovi.

Spazio alterna la pausa, 1/2/3 impostano 0.5x/1x/2x. Dopo l'esito questi comandi
sono ignorati. R resta valido e ricrea lo scenario senza modificare le vecchie
istanze: nuova battaglia, velocità 1x, pausa false, accumulatore zero ed effetti
vuoti. Esc restituisce quit a main. Tasti sconosciuti e ripetizioni sono ignorati.

Verifica: 102 test superati, zero fallimenti, exit code 0. La nuova suite
[test_combat_state.lua](../tests/test_combat_state.lua) copre integrazione, pausa,
velocità, riavvio, esito, eventi multipli, scadenza, riproducibilità e stato senza
API love. Nella finestra controllata tramite messaggi tastiera Windows sono stati
osservati pausa stabile al tick 5, tre velocità selezionabili, ripresa a 2x,
HP ridotti e linee/flash al tick 139, DRAW al tick 1020, riavvio a 1x e layout
a 960×640. La velocità effettiva 0.5x/1x è coperta dai test; nella prova visiva
è stata osservata la sua selezione in pausa. Esc non provato nella finestra.

## Revisione finale — Step 8

Revisione del codice e delle dipendenze: simulazione e core non usano API LÖVE,
non importano stato o renderer, e non presentano dipendenze circolari. Le globali
applicative sono limitate alle callback love; dati e moduli restano locali.
Targeting e danni non sono duplicati: unico punto di applicazione HP/morte nel
motore, avanzamento soltanto tramite controller e feedback nel livello di presentazione.
Validazione di coordinate, zone, occupazione, numeri finiti, classi e fazioni
coperta dalle suite. Le precondizioni sui dati già validati restano documentate.

Risultati effettivi:

| Verifica | Esito |
| --- | --- |
| Suite finale lovec .\tests | 104 superati, 0 falliti, exit code 0 |
| 20 riavvii consecutivi, ciascuno con battaglia completa | DRAW al tick 1020, stessi 145 eventi/run e stessi HP finali |
| Pausa in tre momenti per run, cambio velocità durante lo scontro | Tick e residuo congelati in pausa, ripresa corretta |
| Frame sintetici misti, incluso dt=100 | Limite rispettato, nessuna perdita di eventi rispetto ai tick diretti |
| Aggiornamenti dopo l'esito | Nessun tick o evento nuovo |
| Effetti transitori | Picco osservato 16 nella prova, lista vuota dopo la scadenza in ogni run |
| Verifica reale finestra | 1280×720 e 960×640 leggibili; HP, attacchi, pausa, velocità, esito e riavvio osservati |
| Esc nella finestra | Processo terminato dopo il tasto; codice di uscita GUI non acquisito |

Lo stress test è stato eseguito con script temporaneo fuori dal repository,
senza aggiungere suite permanenti per comportamenti già coperti. Il confronto
copre tutti gli eventi, non soltanto l'esito. La scadenza delle liste e la loro
dimensione osservata non sostituiscono un profiling prolungato della memoria.

Unico difetto corretto: il renderer disegnava due diagonali sopra nome e stato
delle unità eliminate. Sostituite da un bordo esterno, mantenendo la distinzione
dei morti e il feedback DEATH. Verificato visivamente sullo stato finale a
960×640. [test_render.lua](../tests/test_render.lua) aggiunge due controlli con
backend registrante: nessuna linea successiva attraversa le etichette eliminate
e il disegno non modifica lo stato. Il backend non sostituisce la prova GPU reale.
Durante la preparazione del test il primo controllo non distingueva le linee
d'attacco dietro le schede: corretto il test per rispettare l'ordine di disegno.

Limiti: dati e bilanciamento provvisori, una sola demo simmetrica, assenza di
asset definitivi, nessuna CI o verifica di distribuzione, altre configurazioni
DPI non provate. Stato e definizioni non sono protetti da mutazioni esterne:
sono contratti di sola lettura. Nessun difetto funzionale bloccante riscontrato
nelle prove effettuate. Milestone pronta per revisione, non formalmente approvata;
Advanced Combat non avviato.

Diagnostiche residue dell'analisi globale Lua Language Server: nel vendor
LuaUnit sono segnalati inizializzazioni nil, una globale opzionale, un argomento
aggiuntivo e un ramo per math.tointeger di altre versioni Lua. Nella conf.lua
del gioco sono segnalate la callback conf duplicata rispetto al runner e
l'inferenza di config.window come booleano. Gioco e runner caricano configurazioni
separate a runtime; entrambi sono stati eseguiti con successo. Non è dichiarata
un'analisi statica globale pulita. Nessuna modifica al vendor né soppressione
globale introdotta; eventuale affinamento dell'analisi editor resta separato.

## Criteri architetturali

- Architettura modulare e data-driven, con definizioni tramite moduli Lua.
- Simulazione indipendente dal rendering e dalle API LÖVE.
- Fixed timestep e risoluzione deterministica degli eventi.
- Gestione centralizzata di danni, cure, morte e abilità.
- Sistema di eventi osservabile dall'interfaccia.
- Nessun file monolitico, dipendenza circolare, globale inutile o duplicazione.
- Nessuna astrazione prematura o overengineering.

La simulazione deve poter essere verificata senza usare API LÖVE. Il runner attuale usa LÖVE come host LuaJIT: questo non introduce una dipendenza della futura simulazione dal framework.

## Responsabilità previste

| Area | Responsabilità |
| --- | --- |
| Simulazione | Evoluzione del combattimento e risoluzione degli eventi con passo fisso. |
| Rendering | Visualizzazione dello stato e degli eventi tramite LÖVE, senza determinare gli esiti del combattimento. |
| Stati | Gestione degli stati applicativi e del loro ciclo di vita. |
| Unità | Definizioni data-driven e creazione delle istanze con stato individuale. |
| Targeting | Selezione dei bersagli e verifica della gittata in relazione al posizionamento. |
| Abilità | Gestione centralizzata dell'attivazione e risoluzione delle abilità quando previste dalla milestone. |
| Economia | Valute, costi, ricompense e operazioni economiche autorizzate. |
| Roguelike | Mappa ramificata, nodi e avanzamento della run. |
| Progressione | Meta progression tramite The Ark. |
| UI | Comandi del giocatore, presentazione delle informazioni e osservazione degli eventi. |
| Salvataggi | Persistenza dei dati quando introdotta nel piano approvato. |

La tabella separa responsabilità senza imporre un modulo per riga, una gerarchia di classi o dipendenze concrete.

## Tempo ed eventi

Fixed timestep, pausa e velocità sono collegati all'applicazione e ai tasti nello Step 7.

Il passo 1/60 è gestito dal controller dello Step 5 e dal motore a tick espliciti. Ordine degli eventi e risoluzione simultanea sono implementati nello Step 4. Eventuale casualità e strategia dei seed restano da definire.

Gli eventi sono esposti come lista ordinata per tick, senza event bus o sottoscrizioni. Lo stato li consuma per il feedback visivo senza determinare gli esiti.

## Estensioni future

Preparare il disegno per armatura, scudi, abilità, status effect, equipaggiamento, sinergie e proiettili, senza implementarli prima del momento autorizzato. Formule dei danni, stacking degli effetti e interazioni richiedono decisioni ulteriori.

## Testing disponibile

Le suite [test_grid.lua](../tests/test_grid.lua) e [test_unit.lua](../tests/test_unit.lua) verificano i moduli reali importati tramite package.path, inclusa l'esecuzione senza globale love. Il modulo temporaneo dello Step 1 e il relativo test sono stati rimossi dopo il successo delle nuove suite. Il test dimostrativo originale resta presente.

LuaUnit 3.5 è incluso come singolo file originale in [tests/vendor/luaunit.lua](../tests/vendor/luaunit.lua), con [licenza BSD](../tests/vendor/LICENSE.txt). Il tag ufficiale è `LUAUNIT_V3_5`, commit `9678c933e71cb26adcdfa6cf1baceb926398eb48`. Provenienza e SHA-256 sono conservati nelle [istruzioni del runner](../tests/README.md).

Il runner separato comprende:

- [conf.lua](../tests/conf.lua): configurazione senza finestra, moduli opzionali disabilitati e ciclo di test con gestione degli errori.
- [runner.lua](../tests/runner.lua): registrazione esplicita della suite senza parsing degli argomenti LÖVE da parte di LuaUnit.
- [test_demo.lua](../tests/test_demo.lua): un solo test aritmetico dimostrativo, senza logica di gioco.

Da PowerShell nella root, `lovec .\tests` termina con `0` per successo e `1` per fallimenti o errori del runner. La verifica iniziale ha coperto successo, fallimento intenzionale e ripristino. Durante la documentazione è stato rieseguito soltanto il caso corretto: un successo ed exit code `0`.

Non servono LuaRocks o un interprete autonomo. I test del combattimento includono l'esecuzione in un ambiente che rifiuta l'accesso a love; non esiste un'integrazione CI.

## Configurazione editor

[settings.json](../.vscode/settings.json) configura Lua Language Server per LuaJIT, libreria `${3rd}/love2d/library`, controllo delle librerie di terze parti disabilitato e globale `love`. Il JSON e la presenza delle definizioni nell'estensione installata sono stati verificati durante la configurazione. Non vengono modificate impostazioni globali di VS Code.

Le scelte ancora aperte sono raccolte in [DECISIONS.md](DECISIONS.md).
