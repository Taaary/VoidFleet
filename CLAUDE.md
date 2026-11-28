# VOIDFLEET — Istruzioni permanenti di sviluppo

## Progetto

VOIDFLEET è un videogioco indie sci-fi roguelike auto-battler single-player per Windows, realizzato con LÖVE2D 11.5 e Lua. Comunicare e documentare in italiano. Usare codice Lua modulare, leggibile e mantenibile.

## Game design confermato

- Combattimento automatico in tempo reale, con pausa e velocità 0.5x, 1x e 2x.
- Griglia 8×6: prime tre righe nemiche, ultime tre del giocatore.
- Massimo 8 unità per squadra.
- Unità immobili durante il combattimento, inizialmente una casella per unità.
- Classi: VANGUARD, STRIKER, ARTILLERY, SUPPORT.
- Fazioni: TITAN, PHANTOM, NEXUS, SWARM, LEGION.
- Statistiche: HP, armatura, danno, velocità d'attacco, gittata, energia, abilità, fazione, classe e protocollo.
- Targeting, gittata e sinergie sono influenzati dal posizionamento.
- Il giocatore può mantenere separati i duplicati oppure fonderli.
- Reclutamento tramite negozio casuale e ricompense.
- Shop futuro con 5 slot, refresh a pagamento ed equipaggiamento.
- Economia iniziale con Credits; Scrap e Data sono previsti per il futuro.
- Mappa roguelike ramificata, 3 settori più boss finale, run da circa 30–45 minuti.
- Meta progression tramite The Ark.

## Architettura

- Separare simulazione, rendering, stati, unità, targeting, abilità, economia, roguelike, progressione, UI e salvataggi.
- Mantenere la simulazione indipendente da LÖVE2D e dal rendering.
- Usare un fixed timestep e una risoluzione deterministica degli eventi.
- Centralizzare la gestione di danni, cure, morte e abilità.
- Esporre un sistema di eventi osservabile dall'interfaccia.
- Usare definizioni data-driven tramite moduli Lua.
- Evitare file monolitici, globali inutili, dipendenze circolari, duplicazioni e overengineering.
- Preparare l'architettura per armatura, scudi, abilità, status effect, sinergie, equipaggiamento e proiettili senza implementarli anticipatamente.

## Roadmap obbligatoria

1. Combat Prototype.
2. Advanced Combat.
3. Preparation Phase.
4. Roguelike.
5. Meta Progression.
6. Polish.

Non passare mai automaticamente alla milestone successiva: serve l'approvazione del proprietario del progetto.

## Milestone 1 — Combat Prototype

Da implementare in futuro, soltanto quando autorizzato:

- Setup LÖVE2D.
- Gestione stati.
- Griglia 8×6.
- Definizione e creazione unità.
- Schieramento iniziale.
- Targeting.
- Attacchi automatici.
- Danni e morte.
- Vittoria e sconfitta.
- Rendering placeholder.
- Pausa e velocità 0.5x, 1x e 2x.
- Test automatici.

Il risultato dovrà essere avviabile tramite `love .`.

## Regole di sviluppo

- Prima di ogni milestone o modifica architetturale significativa, presentare un piano.
- Non modificare decisioni approvate senza discuterle con il proprietario del progetto.
- Eseguire i test disponibili e riportare i risultati reali.
- Non dichiarare superati test non eseguiti.
- Mantenere aggiornata la documentazione.
- Non effettuare commit o push senza autorizzazione esplicita.
- Non eseguire operazioni Git distruttive senza autorizzazione.
- Controllare `git status` prima delle operazioni Git.
- Non usare `git reset --hard` o `git clean -fd` senza consenso.
- Non creare branch senza autorizzazione.
- Non procedere alla milestone successiva senza approvazione.
- Claude Code e Codex non devono modificare contemporaneamente gli stessi file: coordinare la proprietà dei file prima di intervenire.

## Workflow

1. Analizzare.
2. Proporre un piano.
3. Attendere approvazione quando richiesta.
4. Implementare.
5. Testare.
6. Correggere.
7. Documentare.
8. Presentare un report.

## Ambito della configurazione iniziale

L'autorizzazione per la configurazione iniziale riguarda esclusivamente la creazione di AGENTS.md e CLAUDE.md nella root, la verifica della loro esistenza, il riepilogo dei contenuti e l'esecuzione di `git status`, senza commit.

Non creare altri file, directory o codice, non installare dipendenze e non iniziare la Milestone 1 durante questa configurazione. Non effettuare commit o push. Al termine attendere ulteriori istruzioni.

Questi due documenti contengono le stesse istruzioni permanenti: mantenerli allineati quando vengono approvate modifiche.

