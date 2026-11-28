# Registro delle decisioni

## Come leggere il registro

Le decisioni approvate descrivono vincoli e intenzioni del progetto; non implicano che il gioco sia implementato. La seconda sezione elenca soltanto configurazioni effettivamente realizzate e verificate. Proposte e questioni aperte non diventano definitive senza approvazione.

## Decisioni già approvate

### Prodotto e design

- Windows, single-player, genere sci-fi roguelike auto-battler.
- Ambientazione: collasso della rete AI delle colonie, abbandono del Sistema Solare, nave militare di recupero.
- Combattimento automatico in tempo reale con pausa e velocità 0.5x, 1x e 2x.
- Griglia 8×6, prime tre righe nemiche e ultime tre del giocatore, massimo 8 unità per squadra; unità immobili e inizialmente una casella per unità.
- Posizionamento rilevante per targeting, gittata e sinergie.
- Classi VANGUARD, STRIKER, ARTILLERY, SUPPORT e fazioni TITAN, PHANTOM, NEXUS, SWARM, LEGION.
- Proprietà previste: HP, armatura, danno, velocità d'attacco, gittata, energia, abilità, fazione, classe e protocollo.
- Bastion, Ripper, Longshot, Medic, Hacker e Phantom come nomi di unità di esempio, senza statistiche o ruoli definitivi.
- Fusioni facoltative dei duplicati; reclutamento tramite shop casuale e ricompense.
- Shop futuro con 5 slot, refresh a pagamento ed equipaggiamento.
- Combat protocols, Command Bandwidth, equipaggiamento e rarità come meccaniche future, senza regole operative definite.
- Credits iniziali; Scrap e Data futuri.
- Mappa ramificata con Combat, Elite, Shop, Laboratory, Wreckage, Event e Boss; tre settori più boss finale; durata obiettivo 30–45 minuti.
- The Ark come meta progression.
- Pixel art sci-fi con blu, ciano, rosso, viola e bianco freddo.

### Architettura e processo

- LÖVE2D 11.5 e LuaJIT; codice modulare e data-driven.
- Simulazione indipendente da rendering e API LÖVE, fixed timestep e risoluzione deterministica degli eventi.
- Gestione centralizzata di danni, cure, morte e abilità; eventi osservabili dall'interfaccia.
- Separazione delle responsabilità elencate nell'[architettura](TECHNICAL_ARCHITECTURE.md).
- Preparazione alle estensioni future senza implementarle anticipatamente; evitare dipendenze circolari, globali inutili, duplicazioni, monoliti e astrazioni premature.
- LuaUnit 3.5 per i test, senza LuaRocks o dipendenze superflue.
- Ordine delle sei milestone e approvazione necessaria prima del passaggio alla successiva.
- Piani prima di milestone e modifiche architetturali significative; documentazione e comunicazione in italiano.
- Test e risultati reali da riportare; commit, push, nuovi branch e operazioni Git distruttive soggetti alle autorizzazioni previste dalle istruzioni permanenti.
- Claude Code e Codex non modificano contemporaneamente gli stessi file.

## Decisioni tecniche implementate e verificate

| Elemento | Stato verificato |
| --- | --- |
| Repository locale | Inizializzato sul branch main; nessun commit al momento della documentazione. |
| Ambiente LÖVE | Installazione 11.5 accessibile tramite lovec nel PATH; comando di versione eseguito. |
| Lua Language Server | Configurazione locale presente; validità del JSON, riconoscimento delle impostazioni e disponibilità della libreria LÖVE2D verificati durante la configurazione. |
| Dipendenza LuaUnit | Versione 3.5, tag LUAUNIT_V3_5, commit 9678c933e71cb26adcdfa6cf1baceb926398eb48; sorgente originale e licenza inclusi. |
| Runner | Separato dal gioco, ingresso tramite tests/conf.lua senza main.lua o finestra, registrazione esplicita della suite e uscita automatica. |
| Verifica iniziale dei codici di uscita | Test corretto: 0; fallimento intenzionale: 1; test ripristinato: 0. |
| Verifica durante la documentazione | Un test dimostrativo superato, exit code 0; LuaJIT 2.1.1700008891 e LuaUnit 3.5 rilevati. |

Step 1 completato: importazione portabile dei moduli reali tramite package.path.
Step 2 implementato: griglia 8×6, zone, occupazione, limite per squadra, distanza
Manhattan, definizioni validate, istanze con ID nell'ordine dello schieramento e
scenario riproducibile. Le API e i dati provvisori sono descritti
nell'[architettura](TECHNICAL_ARCHITECTURE.md).

Step 3 approvato, implementato e verificato: targeting del nemico vivo più vicino
entro gittata Manhattan inclusiva, spareggio per ID numerico minore, nessuna
mutazione e nessuna dipendenza da API LÖVE. Nessun ostacolo, copertura o linea di
vista nella Milestone 1. Attaccanti morti e gittata non positiva restituiscono nil;
rimane valida la convenzione dello Step 2 che ammette gittata zero nei dati.
Suite completa: 41 test superati, 0 falliti, exit code 0.

Step 4 approvato, implementato e verificato: tick espliciti a 60 Hz, progresso
frazionario attacksPerSecond/60, massimo un attacco per tick, primo intervallo
completo, progresso pronto limitato a 1 senza bersaglio, tolleranza numerica 1e-12.
Targeting sullo stato vivo iniziale, attacchi raccolti per ID, danni fissi aggregati
e applicati centralmente per ID bersaglio, morte unica e risoluzione simultanea.
Eventi ATTACK, DAMAGE, DEATH, BATTLE_END ordinati e limitati all'ultimo tick.
Esiti distinti WIN, LOSS, DRAW, STALEMATE e TIMEOUT a 10800 tick; eliminazione
e stallo precedono il timeout. Dettagli e convenzioni iniziali vuote
nell'[architettura](TECHNICAL_ARCHITECTURE.md).
Suite completa: 69 test superati, 0 falliti, exit code 0; demo DRAW al tick 1020.

Step 5 approvato e implementato: controller Lua puro con passo 1/60, velocità
iniziale 1x, valori 0.5x/1x/2x, pausa, residuo conservato e limite di 0.25 secondi
reali per aggiornamento, con eccedenza scartata prima della moltiplicazione.
Delega a combat.tick e raccoglie tutti gli eventi in ordine, fermandosi alla
conclusione. Suite verificata: 91 successi, 0 fallimenti, exit code 0.

Step 6 approvato e implementato: ingresso LÖVE e stato applicativo minimale,
finestra VOIDFLEET 1280×720 ridimensionabile (minimo 960×640), renderer placeholder
in sola lettura della battaglia. love.update vuota: nessun avanzamento automatico.
Verificati love ., finestra rispondente e catture reali alle due dimensioni:
griglia 8×6, otto unità, nomi/HP leggibili, contatori 4/8 e tick 0.
Suite esistente rieseguita: 91 successi, 0 fallimenti, exit code 0.

Step 7 approvato e implementato: avanzamento automatico tramite fixed_step,
controlli Spazio/1/2/3/R/Esc, effetti placeholder basati sugli eventi e indicatori
dinamici di HP, vivi, velocità, pausa, tick ed esito. Lo stato resta Lua puro;
simulazione e core invariati. 102 test superati, 0 falliti, exit code 0.
Prove visive effettive e limiti sono nell'[architettura](TECHNICAL_ARCHITECTURE.md).

Non sono implementati shop, equipaggiamento, abilità, armature, scudi, menu,
audio, mappa, progressione o salvataggi.

Step 8 autorizzato ed eseguito: revisione tecnica, 104 test superati, 0 falliti,
exit code 0, 20 riavvii con battaglie complete ed eventi identici, verifiche
visive alle due risoluzioni e chiusura tramite Esc. Corretto soltanto il bordo
delle unità eliminate che oscurava le etichette con diagonali; nessuna nuova
meccanica o modifica delle regole. Dettagli nell'[architettura](TECHNICAL_ARCHITECTURE.md).
Milestone 1 tecnicamente pronta per revisione: l'approvazione formale del
proprietario non è stata ancora concessa. Milestone 2 non iniziata.

## Proposte non ancora approvate

- Ambiti dettagliati e criteri delle milestone 2–6 nella [roadmap](ROADMAP.md): sono proposte da confermare nei rispettivi piani.
- L'architettura generale della Milestone 1 è stata approvata; sono realizzati soltanto gli Step 1–7. Le proposte sugli step successivi non autorizzano la loro implementazione.

## Questioni ancora aperte

- Diagnostiche Lua Language Server residue nel vendor LuaUnit e nell'analisi congiunta delle due love.conf (callback duplicata e window inferita come booleano). Suite e applicazione funzionano; non introdotte soppressioni globali né modifiche al vendor. Eventuale affinamento editor da valutare separatamente.

- Revisione e approvazione formale del proprietario sul report finale della Milestone 1.
- Distanza Manhattan, bersaglio valido più vicino e spareggio tramite ID minore sono ora approvati e implementati nello Step 3; non sono più questioni aperte.
- Restano aperte armatura, scudi, energia e abilità. Danno fisso, morte simultanea e stallo sono definiti nello Step 4, senza conseguenze roguelike degli esiti.
- Eventuale casualità e gestione dei seed; l'integrazione degli eventi con il feedback placeholder è implementata.
- Struttura concreta delle directory di gioco, API dei moduli e passaggi tra stati.
- Classi, fazioni, statistiche e abilità delle unità di esempio; bilanciamento delle squadre.
- Requisiti ed effetti delle fusioni; costi, ricompense, probabilità dello shop e refresh.
- Regole di combat protocols, Command Bandwidth, rarità, equipaggiamento, sinergie e status effect.
- Impieghi di Scrap e Data e milestone in cui introdurli.
- Generazione e distribuzione dei nodi, contenuti di settori, eventi e boss.
- Dettagli narrativi, missione della nave e personaggi.
- Sblocchi di The Ark, progressione persistente e rapporto con la singola run.
- Formato, ambito e compatibilità dei salvataggi; eventuale ripresa delle run.
- Risoluzione e scala pixel definitive, asset, animazioni, audio e accessibilità. La finestra placeholder dello Step 6 usa 1280×720 e minimo 960×640.
- Soglie prestazionali, copertura dei test, eventuale CI e modalità di distribuzione.
- Eventuale piano e autorizzazione della Milestone 2, che non derivano automaticamente dall'approvazione del prototipo.

Le risposte a queste questioni dovranno essere discusse e registrate prima di essere trattate come decisioni definitive.
