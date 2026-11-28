# Roadmap

## Stato e regole

Gli Step 1–8 della Milestone 1 sono stati eseguiti: love . avvia il prototipo giocabile e la verifica finale ha prodotto 104 test superati, zero fallimenti, exit code 0. Eseguiti 20 riavvii con battaglie complete e controlli visivi, inclusa Esc. Stato: pronto tecnicamente per la revisione, in attesa dell'approvazione formale del proprietario. Le milestone 2–6 non sono iniziate e nessun passaggio è automatico.

L'ordine delle sei milestone è approvato. Prima di ciascuna serve un piano; non si passa automaticamente alla successiva senza approvazione. I criteri sotto rendono verificabili gli obiettivi: per le milestone 2–6 sono una proposta documentale da confermare nel rispettivo piano, non nuove decisioni su meccaniche, formule o contenuti.

## 1. Combat Prototype

Obiettivo: un combattimento minimo avviabile con `love .`.

Criteri di completamento derivati dai requisiti approvati:

- Setup LÖVE2D e gestione stati presenti; avvio del prototipo dalla root verificato.
- Griglia 8×6 visibile con tre righe per squadra e limite di 8 unità per parte rispettato.
- Definizione e creazione delle unità, schieramento iniziale e rendering placeholder disponibili.
- Unità immobili, targeting e attacchi automatici funzionanti.
- Danni, morte e riconoscimento di vittoria/sconfitta dimostrati da scenari riproducibili.
- Pausa e velocità 0.5x, 1x e 2x verificati.
- Test automatici della logica prevista eseguiti con risultati riportati; un test dimostrativo da solo non soddisfa il requisito.
- Simulazione separata da rendering e API LÖVE, con fixed timestep e ordine deterministico documentato e verificato.

L'implementazione non è autorizzata dalla sola presenza di questa roadmap.

## 2. Advanced Combat

Obiettivo proposto: estendere il combattimento oltre il prototipo, scegliendo prima quali sistemi avanzati includere.

Criteri proposti:

- Piano approvato che selezioni esplicitamente il sottoinsieme di armatura, scudi, abilità, status effect, sinergie o proiettili da realizzare.
- Ogni sistema selezionato abbia regole documentate e test su casi normali, limiti e interazioni.
- Danni, cure, morte e abilità siano risolti centralmente e gli eventi siano osservabili dalla UI.
- Suite precedente ancora superata e scenari di combattimento avanzato dimostrabili.

Non è approvata l'inclusione automatica di tutti i sistemi elencati.

## 3. Preparation Phase

Obiettivo proposto: rendere verificabile la preparazione della squadra prima del combattimento.

Criteri proposti:

- Piano approvato per schieramento, reclutamento, economia e fusioni.
- Flusso di preparazione verso il combattimento dimostrato, rispettando limiti della squadra e della griglia.
- Duplicati mantenibili separatamente oppure fondibili secondo regole approvate.
- Shop e ricompense verificati sul perimetro concordato; quando realizzato, lo shop rispetti i 5 slot e il refresh a pagamento previsti.
- Operazioni economiche in Credits e vincoli sulle risorse coperti da test.

Equipaggiamento, rarità, combat protocols e Command Bandwidth richiedono una scelta esplicita di ambito; Scrap e Data restano futuri senza un piano approvato.

## 4. Roguelike

Obiettivo proposto: collegare gli incontri in una run su mappa ramificata.

Criteri proposti:

- Piano approvato per generazione della mappa e comportamento dei nodi.
- Percorso con Combat, Elite, Shop, Laboratory, Wreckage, Event e Boss verificabile secondo le regole approvate.
- Tre settori e boss finale attraversabili in una run completa.
- Avanzamento, ricompense e conclusione della run verificati con test e prove manuali documentate.
- Durata obiettivo di 30–45 minuti misurata e scostamenti riportati, senza dichiararla raggiunta prima del playtest.

## 5. Meta Progression

Obiettivo proposto: introdurre The Ark e la progressione tra le run.

Criteri proposti:

- Piano approvato per sblocchi, risorse persistenti e rapporto con le run.
- Avanzamento in The Ark dimostrabile su più run.
- Se prevista dal piano, persistenza verificata con salvataggio e ricaricamento e casi di errore definiti.
- Test della progressione e regressioni eseguiti; nessuna introduzione implicita di Scrap o Data.

## 6. Polish

Obiettivo proposto: rifinire il gioco e verificarne la fruibilità su Windows.

Criteri proposti:

- Piano approvato per UI, feedback, accessibilità, bilanciamento, asset e distribuzione.
- Revisione della direzione pixel art sci-fi e della palette prevista.
- Run completa verificata su Windows, con problemi residui documentati.
- Suite disponibile eseguita e risultati reali riportati.
- Prestazioni e criteri di distribuzione confrontati con soglie da concordare; documentazione allineata al prodotto effettivo.

Nessuna di queste voci costituisce autorizzazione a pubblicare o distribuire una release. Ambiti e soglie non ancora approvati restano nelle [questioni aperte](DECISIONS.md#questioni-ancora-aperte).
