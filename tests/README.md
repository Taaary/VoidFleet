# Test automatici di VOIDFLEET

Infrastruttura separata dal gioco, con il test dimostrativo originale e suite
per griglia, unità, targeting, combattimento e controller temporale (Milestone 1, Step 5).
Richiede LÖVE2D 11.5 nel PATH; non richiede
Lua autonomo, LuaRocks, Busted o dipendenze native aggiuntive.

Da PowerShell, nella root del repository:

```powershell
lovec .\tests
$LASTEXITCODE
```

Il processo termina automaticamente: codice `0` se tutti i test passano,
codice `1` per test falliti o errori nel runner. Nessun report viene scritto
su disco. Il comando stampa anche le versioni effettive di LuaJIT e LuaUnit.

LÖVE2D carica [conf.lua](conf.lua), che disabilita tutti i moduli opzionali e
definisce un ciclo dedicato ai test senza finestra. Non serve alcun `main.lua`.
Il [runner](runner.lua) registra esplicitamente il [test dimostrativo](test_demo.lua)
senza passare gli argomenti di LÖVE al parser di LuaUnit. Gli errori di caricamento
sono intercettati per terminare con un codice di errore senza schermate interattive.

## Caricamento dei moduli del progetto

Il runner ricava la root come directory padre della sorgente LÖVE (`tests`),
ottenuta tramite `love.filesystem.getSource()`. Aggiunge a `package.path` i
pattern della root `?.lua` e `?/init.lua`, preservando i percorsi preesistenti.
I nomi puntati risolvono le sottocartelle: `require("src.sim.grid")` carica
[src/sim/grid.lua](../src/sim/grid.lua). Non sono memorizzati percorsi
assoluti specifici del PC e non si dipende dalla directory corrente del terminale.

[test_grid.lua](test_grid.lua) e [test_unit.lua](test_unit.lua) importano i moduli
reali; il modulo temporaneo dello Step 1 e il suo test sono stati rimossi dopo
la verifica delle nuove suite. Il test dimostrativo originale rimane registrato.
Soltanto il runner usa l'API LÖVE per localizzare la sorgente: i moduli sotto
`src/` non richiedono API `love`. Una verifica carica ed esegue i quattro moduli
in un ambiente isolato che rifiuta l'accesso alla globale `love`.
Il caricamento è previsto da una cartella di progetto, non da un archivio `.love`.

## Dipendenza fissata

Verifica finale Step 8: 104 test superati, 0 falliti, exit code 0 tramite il
comando invariato. [test_render.lua](test_render.lua) copre la correzione delle
etichette delle eliminate con un backend grafico registrante e verifica che il
renderer non modifichi lo stato. Le prove GPU sono state eseguite separatamente
nella finestra reale. Uno script temporaneo esterno al repository ha inoltre
verificato 20 riavvii con run complete, 145 eventi identici/run e nessun effetto
residuo dopo la scadenza. Nessuna modifica a LuaUnit vendor.

Step 7: 102 test superati, zero fallimenti, exit code 0. La suite
[test_combat_state.lua](test_combat_state.lua) aggiunge 11 test Lua senza API love
per lo stato applicativo, compresi eventi multi-tick e riavvio riproducibile.
Il comando dei test resta invariato. love . ora avvia il combattimento a 1x;
i controlli e le verifiche visive sono documentati nel [README principale](../README.md).

Verifica Step 6: la stessa suite di 91 test passa con 0 fallimenti ed exit code 0
anche dopo l'aggiunta dell'applicazione. Il runner resta separato e continua a
caricare la propria conf.lua. love . dalla root apre invece la scena statica;
avvio e layout a 1280×720 e 960×640 sono stati verificati visivamente, senza
aggiungere test automatici del rendering o modificare la libreria vendor.

Verifica dello Step 5: 91 test superati, 0 falliti, exit code 0.
[test_fixed_step.lua](test_fixed_step.lua) aggiunge 22 test per velocità, residuo,
pausa e ripresa, dt invalidi, limite e scarto, frame rate equivalenti, ordine degli
eventi, conclusione, demo integrata e assenza di API love. I 69 test precedenti
restano superati. Il comando PowerShell sopra rimane invariato.

Verifica dello Step 4: 69 test superati, 0 falliti, exit code 0 con lovec .\tests.
[test_combat.lua](test_combat.lua) aggiunge 28 test: cadenze intere e frazionarie,
limite senza bersaglio, risoluzione simultanea, aggregazione, HP, eventi ed esiti,
timeout reale di 10800 tick, conclusione immutabile e moduli senza API love.
La demo completa produce DRAW al tick 1020 in due esecuzioni identiche.
Il test di attesa senza bersaglio modifica esplicitamente una fixture per renderlo
disponibile: non rappresenta movimento o modificatori implementati nel motore.

Verifica dello Step 3: 41 test superati, 0 falliti, exit code 0. La suite
[test_targeting.lua](test_targeting.lua) aggiunge 16 test senza modificare quelli
preesistenti: selezione, esclusioni, gittata, spareggi, ordine, assenza di mutazioni,
scenario dimostrativo, attaccante morto, gittata zero e indipendenza dalle API love.

Verifica finale dello Step 2: 25 test superati, 0 falliti, exit code 0 tramite
il comando sopra. Prima di rimuovere il probe temporaneo erano superati 26 test;
il test dimostrativo originale, la configurazione e il vendor sono invariati.

- Progetto ufficiale: https://github.com/bluebird75/luaunit
- Versione: LuaUnit 3.5, tag `LUAUNIT_V3_5`.
- Oggetto tag: `6477b890d669b9e58dd65dc670d842b052094509`.
- Commit: `9678c933e71cb26adcdfa6cf1baceb926398eb48`.
- [Sorgente fissato al commit](https://github.com/bluebird75/luaunit/blob/9678c933e71cb26adcdfa6cf1baceb926398eb48/luaunit.lua).
- SHA-256 di [luaunit.lua](vendor/luaunit.lua):
  `150ed14606ea66c6a02b3142dde02bdf6d48764fcd2af6bf85bfecd7d98a7d0b`.
- File originale conservato senza modifiche, incluse attribuzioni a Philippe
  Fremy e agli autori iniziali. Licenza BSD conservata in [LICENSE.txt](vendor/LICENSE.txt),
  recuperata dallo stesso commit.

La copia locale rende i test indipendenti da download e aggiornamenti automatici.
Il codice dei test e della futura simulazione deve restare compatibile con Lua 5.1/LuaJIT.
