# Changelog

## Unreleased

### Aggiunto

- Step 7: integrazione stato/controller, combattimento automatico a 1x, pausa, velocità, riavvio ed uscita; linee ATTACK, flash DAMAGE, unità eliminate e indicatore BATTLE_END. Effetti transitori soltanto in presentazione, senza modifiche alle regole della simulazione.

- Step 6: applicazione LÖVE avviabile con love ., stato di combattimento statico e renderer placeholder separato, griglia 8×6, otto unità, nomi, HP e contatori. Finestra 1280×720 ridimensionabile, minimo 960×640.

- Step 5: controller temporale Lua puro con passo 1/60, pausa, velocità 0.5x/1x/2x, limite reale 0.25 secondi per update e raccolta ordinata degli eventi.

- Milestone 1, Step 4: simulazione Lua pura a 60 tick/s, progresso frazionario degli attacchi, danni fissi simultanei aggregati, morte, eventi ordinati e cinque esiti distinti. Nessun livello applicativo o rendering.

- Milestone 1, Step 3: targeting Lua puro, nemico vivo più vicino entro gittata Manhattan, spareggio tramite ID minore e nessuna mutazione delle unità; 16 test dedicati.

- Milestone 1, Step 1: caricamento portabile dei moduli del progetto tramite package.path.
- Milestone 1, Step 2: griglia Lua pura 8×6, validazione delle definizioni, creazione ordinata delle istanze e schieramento provvisorio di quattro unità per squadra.
- Suite LuaUnit per griglia, unità, scenario e indipendenza dalle API LÖVE. Rimosso il modulo temporaneo d'importazione dopo la verifica dei moduli reali.

- Istruzioni permanenti di sviluppo per Codex e Claude Code.
- Configurazione locale di Lua Language Server per LuaJIT e LÖVE2D.
- Infrastruttura di test separata dal gioco con LuaUnit 3.5 fissato a un commit ufficiale, licenza originale, runner senza finestra e un test dimostrativo.
- Documentazione ufficiale: panoramica, game design, architettura tecnica, roadmap e registro delle decisioni.

### Verificato

- Step 8: revisione di tutti i moduli, suite finale di 104 test superati, 0 falliti, exit code 0; 20 riavvii consecutivi e battaglie complete con 145 eventi identici/run e DRAW al tick 1020. Verificati pausa, velocità, dt elevati, arresto finale e scadenza degli effetti.
- Prove finali nella finestra: 1280×720 e 960×640, HP ed effetti, tre velocità durante il combattimento, pausa/ripresa, esito, riavvio e chiusura reale con Esc.

### Corretto

- Renderer: le diagonali delle unità eliminate attraversavano nome e testo ELIMINATA. Sostituite da un bordo esterno, preservando colore attenuato e indicatore transitorio di morte. Aggiunti due test mirati con backend grafico registrante per leggibilità e assenza di mutazioni; nessuna regola della simulazione modificata.

### Verifiche precedenti

- Step 7: 102 test superati, 0 falliti, exit code 0 (11 nuovi e 91 precedenti). Nella finestra verificati pausa/ripresa, selezione delle tre velocità, HP, effetti, eliminazione, DRAW al tick 1020, riavvio e layout ridimensionato a 960×640. Uscita Esc verificata dalla logica dello stato, non ancora nella finestra.

- Step 6: 91 test superati, 0 falliti, exit code 0; love . apre VOIDFLEET. Catture reali a 1280×720 e dopo ridimensionamento a 960×640: layout leggibile, otto unità e tick 0, nessuna sovrapposizione visibile.

- Step 5: 91 test superati, 0 falliti, exit code 0, inclusi 22 nuovi test e tutti i 69 precedenti.

- Step 4: 69 test superati, 0 falliti, exit code 0, inclusi i 41 precedenti; demo riproducibile con DRAW al tick 1020 e timeout verificato al tick 10800.

- Step 3: suite completa con 41 test superati, 0 falliti, exit code 0; inclusi i 25 test precedenti.

- Step 2: 26 test superati prima della rimozione del probe; suite finale con 25 test superati, zero fallimenti, exit code 0. Verificata l'esecuzione dei moduli puri senza API love.

- Esecuzione del runner con LÖVE2D 11.5 e LuaJIT.
- Test dimostrativo corretto: exit code `0`.
- Nella verifica iniziale del runner: test intenzionalmente fallito con exit code `1`, poi ripristinato e nuovamente superato.
- Nuova esecuzione del test corretto durante la documentazione: un successo, zero fallimenti, exit code `0`.

### Stato

Restano segnalazioni statiche Lua Language Server nel vendor LuaUnit e nelle
due configurazioni conf analizzate insieme; documentate senza alterare vendor
o impostazioni globali. Avvio e suite reali sono riusciti.

Nessuna versione pubblicata. Step 1–8 della Milestone 1 verificati tecnicamente, in attesa della revisione e approvazione formale del proprietario. Milestone 2 non iniziata.
