# Eden S25 stabile r7

Base: Eden master `e6bedeeef9` (11 dicembre 2026), come la r6. Serie principale 0001-0021: tutte le 15 patch della r6 (4 mie + 11 da Lemon) più 6 nuove a basso rischio. Le patch di prova P1 (rendering condizionale) e P2 (pagine volatili) restano fuori.

Si installa come aggiornamento sopra Eden S25 r4/r5/r6: stessa firma (la chiave di debug fissa di Eden) e versionCode più alto, quindi giochi, salvataggi e impostazioni restano.

## Novità rispetto alla r6

- **0016 Ordine delle query di occlusione** (Eden master `8aeb5cdd3`, PR #4736). Con "GPU fence behavior" su Immediate, un risultato di occlusione vecchio poteva arrivare al gioco dopo un segnale di "lavoro finito" più recente: il gioco leggeva un valore vecchio e saltava oggetti visibili. Si vedeva come sfondi o oggetti che lampeggiano in ordine sparso (Ender Magnolia). Ora i risultati di occlusione arrivano prima dei segnali che li seguono, senza bloccare CPU e GPU. Utile perché Immediate è l'impostazione consigliata qui.
- **0017 Menu laterale e tasto Start** (Eden master `d0429c78e`, PR #4926). "Riprendi gioco" chiude anche il menu laterale; Start su un controller riprende il gioco; corretto l'inverti Conferma/Annulla con il menu delle impostazioni rapide. Solo interfaccia Android.
- **0018 Ordine del decoder delle texture** (Lemon `9072248e3`). Il thread che decodifica le texture si ferma prima che i suoi dati vengano liberati: chiudendo un gioco mentre una texture era in decodifica, si poteva scrivere in memoria già liberata.
- **0019 Liberazione della memoria GPU senza gare** (Lemon `3fcd0198e`). Quando il gioco libera memoria GPU (dal thread di nvservices), Eden non registra più comandi Vulkan mentre il thread della GPU li sta inviando: chiudeva l'app con un crash in `BeginRenderPassImpl`. I framebuffer tolti vengono distrutti al frame successivo, sul thread della GPU.
- **0020 Mappatura diretta NCE scelta per ogni gioco** (Lemon `fb5fc1415`, adattata). Prima, dopo un gioco con NCE, la mappatura diretta restava accesa: un gioco avviato dopo senza NCE (per esempio con il backend CPU cambiato, o un titolo a 36 bit) falliva ogni mappatura e perdeva memoria a ogni avvio. Ora ogni caricamento sceglie la modalità giusta. Con NCE sempre acceso non cambia nulla.
- **0021 Due crash Android** (Lemon `e93c23dde`, percorsi adattati a Eden). Il tasto "Fetch" del gestore driver non chiude più l'app dopo che Android ha ricreato la schermata; la procedura di primo avvio non va più in crash se il suo stato viene salvato prima che la schermata esista.

## Guardato e lasciato fuori

- Eden master dopo l'11 dicembre: il resto sono modifiche desktop, traduzioni, il porting ai moduli C++20 e una sovrapposizione del file system per i port nativi (#4890, tocca il codice dei file: tenuta fuori per non avvicinarsi ai salvataggi). Per questo la base resta `e6bedeeef9`.
- Lemon `65fd4bea6`: tocca il servizio delle miniature dei salvataggi, quindi fuori.
- Lemon `36b81cdef` (limite dei gruppi nei dispatch indiretti): aggiunge un piccolo passaggio compute a ogni dispatch indiretto, cioè lavoro in più per un crash raro.
- Lemon `54b4b5dcd` (shared memory dei compute oltre 32 KiB in uno storage buffer): grande modifica al ricompilatore degli shader, rischio non basso.
- Già presenti in Eden: le correzioni HID su movimento e connessione dei controller, i limiti degli effetti audio, il limite dei buffer di transform feedback.
- Variabili d'ambiente del driver, funzioni online e amici di Lemon: funzioni nuove, non correzioni.

## Non verificato

Compilato solo su GitHub Actions, non provato sul telefono. Se un gioco si rompe solo con la r7, la r6 resta disponibile e le patch nuove si tolgono una alla volta.
