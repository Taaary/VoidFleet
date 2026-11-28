# VOIDFLEET

Videogioco indie sci-fi roguelike auto-battler single-player per Windows, basato su LÖVE2D 11.5 e LuaJIT. Il progetto prevede combattimenti automatici su griglia, composizione della squadra e una mappa roguelike ramificata.

## Stato attuale

Gli Step 1–8 della Milestone 1 sono implementati e verificati tecnicamente: il prototipo demo avvia automaticamente il combattimento a 1x, con pausa, velocità, riavvio ed effetti placeholder. Simulazione, controller temporale, stato applicativo e renderer restano separati. Il Combat Prototype è pronto per la revisione del proprietario, ma la milestone non è formalmente approvata. Nessuna versione pubblicata e Milestone 2 non iniziata.

Sono presenti le [istruzioni permanenti](AGENTS.md), le [istruzioni per Claude Code](CLAUDE.md), la [configurazione VS Code](.vscode/settings.json) e il [runner LuaUnit](tests/README.md).

## Requisiti e configurazione disponibile

- Windows e LÖVE2D 11.5, con `lovec` disponibile nel PATH.
- LuaJIT incluso in LÖVE2D; il runner ha rilevato `LuaJIT 2.1.1700008891`.
- VS Code con Lua Language Server, per lo sviluppo: configurazione locale con runtime LuaJIT, definizioni LÖVE2D e globale `love`. La disponibilità delle definizioni è stata verificata nell'estensione installata durante la configurazione.
- LuaUnit 3.5 incluso nel repository con licenza e provenienza documentate. Non servono LuaRocks, Busted o un interprete Lua autonomo per il runner attuale.

Le impostazioni VS Code sono locali al progetto; l'installazione di LÖVE2D e dell'estensione resta un prerequisito dell'ambiente.

## Comandi verificati

Da PowerShell, nella root:

```powershell
lovec --version
lovec .\tests
$LASTEXITCODE
```

LÖVE2D 11.5 e LuaUnit 3.5 sono stati verificati. La suite finale comprende 104 test superati, 0 falliti, exit code `0`. La demo termina in DRAW al tick 1020, sia nei test sia nella finestra osservata. Le verifiche precedenti dell'infrastruttura e dello Step 1 hanno coperto anche il fallimento intenzionale e il ripristino.

Le istruzioni complete e la dipendenza fissata sono in [tests/README.md](tests/README.md), con comando dei test invariato.

Avvio del prototipo, verificato dalla root:

```powershell
love .
```

Finestra VOIDFLEET iniziale 1280×720, ridimensionabile fino al minimo 960×640.
Verificati nella finestra: pausa/ripresa, selezione delle tre velocità, HP che
diminuiscono, effetti, eliminazione, esito finale, riavvio e ridimensionamento.
Le tre velocità effettive sono verificate anche dai test automatici.

| Tasto | Azione |
| --- | --- |
| Spazio | Pausa / riprendi |
| 1 / 2 / 3 | Velocità 0.5x / 1x / 2x |
| R | Nuova demo, HP iniziali, velocità 1x, nessuna pausa o effetto residuo |
| Esc | Esci |

A battaglia conclusa pausa e velocità vengono ignorate; restano disponibili R
ed Esc. La ripetizione automatica dei tasti viene ignorata. Gli effetti scadono
in tempo reale anche in pausa; non influenzano il combattimento.

## Verifica finale e limiti noti

Eseguiti 20 riavvii consecutivi con battaglie complete: stesso esito DRAW al tick
1020 e stessi 145 eventi per run, anche variando pausa, velocità e dt fino a 100
secondi. Nessun avanzamento dopo l'esito; effetti azzerati dopo la scadenza.
Nella prova la lista ha raggiunto un picco di 16 effetti: non è una misura
generale delle prestazioni o una certificazione di assenza di perdite di memoria.

Verificati visivamente 1280×720 e 960×640, combattimento, HP, attacchi, pausa,
tre velocità durante lo scontro, risultato finale e riavvio; Esc ha chiuso
realmente la finestra. Corretto un difetto visivo: le diagonali sulle eliminate
oscuravano le etichette, ora sostituite da un bordo esterno.

Restano provvisori bilanciamento, classi/fazioni assegnate e asset placeholder.
La demo simmetrica produce un pareggio; WIN e LOSS sono coperti dai test.
Non verificati altri DPI, altri sistemi o distribuzione impacchettata. Il runner
è pensato per la cartella del progetto. Stato e definizioni condivise richiedono
uso in sola lettura da parte dei consumatori. Non sono implementate meccaniche
avanzate, audio, salvataggi o contenuti roguelike.

L'analisi globale di Lua Language Server non è priva di segnalazioni: avvisi nel
vendor LuaUnit e diagnostiche sui due punti d'ingresso love.conf (duplicazione
statica e inferenza di window come booleano). Vendor e configurazioni non sono
stati alterati per nascondere gli avvisi; avvio e suite reali sono riusciti.

## Indice dei documenti

- [Game design](docs/GAME_DESIGN.md): visione e meccaniche pianificate.
- [Architettura tecnica](docs/TECHNICAL_ARCHITECTURE.md): vincoli approvati e infrastruttura esistente.
- [Roadmap](docs/ROADMAP.md): sei milestone e criteri di completamento.
- [Decisioni](docs/DECISIONS.md): approvazioni, verifiche, proposte e questioni aperte.
- [Changelog](CHANGELOG.md): modifiche non ancora rilasciate.

Comunicazione e documentazione in italiano. Prima di ogni milestone o modifica architetturale significativa serve un piano; il passaggio alla milestone successiva richiede approvazione. Commit e push richiedono autorizzazione esplicita.
