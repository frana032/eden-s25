# Eden nightly + Lemon + patch mie, solo per Adreno 830 (S25, Turnip)

Base: Eden master (mirror) e6bedeeef9, 11 dicembre 2026 (anche per la r7, la r10 e la r11).
Lemon (Ghael-V/Lemon-Project, v1.7.1) è un fork Android di Eden staccato a metà settembre 2026: ho confrontato le sue modifiche lato emulatore con Eden nightly e portato quelle che servono all'830.
Licenza: Eden e Lemon sono entrambi GPL-3.0-or-later.

## Cosa c'è nella build

| Patch | Da dove | Cosa fa sull'830 | Guadagno atteso | Rischio |
|---|---|---|---|---|
| 0001 ADPF | mia | il sistema vede il thread più carico, non la media | clock più giusti, meno cali | basso |
| 0002 attesa GPU | mia | con Turnip Eden usa il ripiego a fence: ora sveglia tutti i thread in attesa | meno micro-scatti | basso |
| 0003 SGSR RGBA8 | mia | immagine intermedia SGSR a 8 bit invece di 16 | un po' di banda GPU | basso |
| 0004 Eden S25 | mia | si installa accanto a Eden ufficiale | - | nessuno |
| 0005 pool per command buffer | Lemon 40684a1faf | reset del command buffer tramite pool proprio | meno lavoro CPU nel thread Vulkan | basso |
| 0006 shader asincroni | Lemon 27fa877b23 | decide se saltare un draw in attesa di shader con il conteggio vertici del draw corrente | meno oggetti che spariscono mentre compila | basso |
| 0007 depth non scritto | Lemon eafea105e8 | non segna il depth come modificato se il draw non può scriverlo | meno copie e flush | basso |
| 0008 uniform in streaming fino a 64 KiB | Lemon 8a222a2016 + f330204ccf, adattata | Eden lo faceva già fino a 16 KiB, alzato a 64 | meno interruzioni del render pass (su Adreno costano: si scarica la tile memory). Lemon: BotW da ~4.700 a ~300-500 al secondo, +3% FPS | basso-medio |
| 0009 upload command buffer pigro | Lemon e55b690e08 | il secondo command buffer si apre solo se serve (2/3 degli invii non lo usano) | meno CPU nel thread Vulkan (Lemon: vkBeginCommandBuffer era ~16% di quel thread) | basso |
| 0010 shuffle nel quad | Lemon 167eb5934b + eaa4f4791b, portata a mano | nei fragment shader gli SHFL.IDX dentro il quad diventano quad broadcast, e le derivate grezze diventano native | corregge strisce su Adreno, istruzioni più semplici | basso-medio |
| 0011 fence acquire | Lemon 23a93b038c, solo la parte del puller | non svuota la GPU per un fence il cui valore è già raggiunto | Lemon in Garfield: thread GPU bloccato da 284 a 19 ms/s, circa +15% FPS in quel gioco | basso |

Prova (solo con "prova" nella build): `patches-prova/P1` rendering condizionale con Turnip, `P2` pagine volatili.

## Percorsi "per altri chip" guardati in Eden

- **Blocco Qualcomm in vulkan_device.cpp** (via color_write_enable, atomici a 64 bit, descriptor aliasing rotto, formati scalati emulati): vale solo per il driver Qualcomm proprietario, non per Turnip. Con il tuo driver non si attiva. Niente da togliere.
- **maxVertexInputBindings a 32** (Turnip e Qualcomm): limite reale dell'hardware, va tenuto.
- **Timeline semaphore spenti per Turnip**: su KGSL Turnip li emula con un thread di invio differito, che costa di più del ripiego a fence. Tenuto spento; la 0002 migliora il ripiego.
- **Subgroup nei geometry shader spenti, gather con offset subpixel (Turnip)**: servono per la correttezza. Tenuti.
- **Clamp della shared memory, limite storage buffer dinamici**: solo Qualcomm proprietario e ARM. Non si attivano.
- **Thread sui core "performance"**: Eden divide i core per capacità (soglia 50% del più veloce). L'8 Elite ha 2 core da 4,3 GHz e 6 da 3,5 GHz, tutti sopra soglia: nessuna separazione, nessun core escluso. Con ADPF attivo i thread non sono neanche fissati. Niente da cambiare.
- **Extended Dynamic State e Vertex Input Dynamic State spenti di default su Android**: gli sviluppatori di Eden li hanno spenti di proposito (glitch di vertici con Turnip in BotW e altri). Non li ho cambiati nel codice: puoi provarli a mano nelle impostazioni grafiche, gioco per gioco. Se un gioco regge, riducono gli scatti da compilazione.

## Round 2 (dopo la r4)

- **0012 Arrotondamento gather di Maxwell anche su Adreno** (da Lemon 8d62cd2dc0): i texture gather usano lo stesso arrotondamento subpixel della Switch anche con Turnip. Corregge i quadrati 64x64 nelle ombre di Zelda TOTK. Effetto: solo correttezza, costo trascurabile. Rischio: basso.
- **prova/P2 Pagine "volatili" per NCE** (da Lemon 3a979a33ee, adattata a Eden): una pagina che il gioco riscrive di continuo (vertici, costanti) smette di generare un fault a ogni scrittura; resta scrivibile e la cache GPU sopra viene invalidata prima di ogni lista di comandi e di ogni frame. Anche i fault normali non prendono più i lock delle cache sul thread della CPU. Lemon ha misurato fino a ~50.000 fault al secondo in un gioco, circa due core. Effetto: meno CPU sprecata nei giochi che riscrivono buffer ogni frame. Rischio: medio-alto, scritta da me sopra la memoria di Eden (Lemon ha una base diversa), non compilata qui; può dare dati vecchi per un frame o glitch. Solo nella build sperimentale.

## Round 3 (release stabile r6)

Eden nightly dopo l'11 dicembre: solo modifiche desktop e il porting ai moduli C++20 (1.723 file), niente per Android; base tenuta a e6bedeeef9. Lemon: nessun commit nuovo.

- **0013 Registri TLS di NCE** (Lemon 705854731a): un thread interrotto prima di partire non riceve più indirizzo TLS 0, che faceva chiudere il gioco. Rischio basso.
- **0014 Lock sugli eventi vsync** (Lemon c34df1df75): niente più crash quando si chiude un applet (per esempio l'errore di rete) mentre arriva il vsync. Rischio basso.
- **0015 Istruzione illegale in NCE** (Lemon 812955386d): il thread del gioco si ferma e finisce nel log invece di chiudere l'app (capitava chiudendo i giochi). Rischio basso.

Già in Eden, non servono: interrupt doppi NCE (#4530), draw con effetti collaterali con shader asincroni (#4639), ordine di chiusura del renderer. Scartata la 31f56ab99a di Lemon: aiuta solo con GPU sincrona, e in Eden la GPU asincrona è già attiva di default.

## Round 4 (release stabile r7, 19 dicembre)

Eden master fino al 17 dicembre: 12 commit, quasi tutti desktop, traduzioni e moduli C++20. Presi i due che servono su Android. La base resta e6bedeeef9 perché il resto porterebbe dentro i moduli C++20 e la sovrapposizione del file system #4890 (tocca i file, vicino ai salvataggi). Lemon è passato da 1.7.1 a 2.1.0: quasi tutto online e amici, poche correzioni dell'emulatore.

- **0016 Ordine delle query di occlusione** (Eden #4736): con fence Immediate i risultati di occlusione arrivano prima dei segnali che li seguono. Corregge lampeggi. Rischio basso.
- **0017 Menu laterale e Start** (Eden #4926): solo interfaccia Android. Rischio basso.
- **0018 Decoder delle texture** (Lemon 9072248e3): ordine dei membri, il worker si ferma prima dei contesti. Rischio basso.
- **0019 Unmap senza gare** (Lemon 3fcd0198e): da nvservices niente flush del deferred clear, framebuffer distrutti in TickFrame. Rischio basso.
- **0020 Mappatura diretta NCE per ogni programma** (Lemon fb5fc1415, adattata): con NCE sempre acceso non cambia nulla. Rischio basso.
- **0021 Due crash Android** (Lemon e93c23dde): gestore driver dopo una schermata ricreata, primo avvio. Aggiunta anche la guardia sui pulsanti che Lemon aveva già. Rischio basso.

Lasciate fuori: 65fd4bea6 (miniature dei salvataggi), 36b81cdef (passaggio compute in più per ogni dispatch indiretto), 54b4b5dcd (riscrittura della shared memory nel ricompilatore). Già in Eden: npad (movimento e connessione), effetti audio, transform feedback.

## Round del 24 dicembre: r10, frame generation sulla NPU

Tre patch, base sempre e6bedeeef9. Niente di nuovo da Eden o Lemon.

- **0022 Lossless Scaling 3.3**: la DLL nuova ha solo shader D3D11; vengono convertiti sul telefono con il traduttore di DXVK preso da Droid Deck.
- **0023 Prova della NPU**: in Impostazioni > Lossless Scaling, dice se Eden apre la NPU e quanto ci mette.
- **0024 Movimento sulla NPU**: opzione spenta di base. La GPU prepara i 7 livelli e disegna i frame, la NPU (lsfg-hexagon) calcola il movimento tra i due. La risposta arriva mentre si disegna il frame dopo, quindi tutto si vede un frame di gioco più tardi. Se la NPU non si apre, è in ritardo o dà errore, torna la GPU; dopo tre errori la NPU resta ferma fino al riavvio del gioco. LSFG 4 non ha una versione per la NPU, quindi resta LSFG 3.1.

Guadagno atteso: su AYN Thor (8 Gen 2) Droid Deck ha misurato la GPU a 3,3 ms per frame invece di 5,8 a x2. Sull'S25 non misurato, consumo compreso.

## Round del 30 dicembre: r11, correzioni di Lemon 2.2.0 e di Eden

Sette patch piccole, base sempre e6bedeeef9.

- **0025 Attesa degli eventi GPU** (Lemon 35c7ede89): chi segnala l'evento sveglia il gioco un attimo prima di liberarlo; se il gioco si rimetteva in attesa in quell'attimo riceveva "occupato" e scriveva sopra comandi non ancora letti. Ora aspetta la fine del segnale. Controllato: chi segnala non prende mai il lock tenuto da chi aspetta, quindi niente stallo. Rischio basso.
- **0026 Copie DMA con remap** (Lemon 008456cd4): lunghezze in elementi trattate come byte. Lemon: Galaxy 2 da 30 a 60 fps su Adreno 830. Nota: `IsIdentity` usa `GetComponent`, che in Eden legge i campi a passi di 3 bit mentre stanno a passi di 4; quindi solo gli elementi a una componente restano sulla GPU, gli altri (2x4, 4x4, 4x1) passano sempre dalla CPU. È lo stesso comportamento della Lemon 2.2.0 pubblicata, tenuto apposta: dati giusti, ma un gioco che ne fa molte per frame può rallentare. Prima quelle copie erano veloci e sbagliate. Se un gioco perde fps solo con la r11, il primo punto da guardare è questo. Rischio basso-medio.
- **0027 Buffer di staging grandi** (Lemon e8f99ac4a): sopra 256 MiB si arrotonda a 1 MiB, non alla potenza di due. Rischio basso.
- **0028 Superficie dopo il caricamento** (Lemon d420dacea): solo Android. Rischio basso.
- **0029 LoadOpenContext** (Eden #5068), **0030 blit 2D su CPU** (Eden #5029), **0031 versione degli amiibo** (Eden #5024). Senza i loro test, che l'app non compila. Rischio basso.

Controllato prima della build: tutti i file C++ comuni toccati compilano con clang 20 su Linux; i test di Eden per il blit 2D passano. Il file Android della 0028 è solo riletto.

Droid Deck ha lasciato GitHub a fine dicembre: `npu/fetch-sources.sh` prende lo stesso commit fissato da GitLab, il nuovo indirizzo ufficiale.

## Da Lemon scartato

- Salto dei compute in attesa di shader (e00fb66afe): Lemon stesso l'ha ritirato, rompe il rendering.
- Cache delle traduzioni dei fragment shader (ba5d601947): aiuta solo i caricamenti, 459 righe, rischiosa.
- Patch legate ai salvataggi rapidi e ai download delle immagini (3d1550bb67, 400d00e239, 9475b088b8, e422bbb67f; la 3a979a33ee è ora la prova P2): grandi, dipendono da altro codice di Lemon.
- Geometry shader con effetti collaterali (30ec64fbfd): correzione per Marvel Ultimate Alliance 3, 489 righe; da prendere solo se serve per quel gioco.
- Scritture a 8/16 bit con due atomici (f37dcd9823): serve al driver Qualcomm proprietario, non a Turnip.
- Frame generation di Lemon, ASTC per Mali, driver Lemon-Ade inclusi: non servono all'S25 o non sono lato emulatore.

## Non verificato

Non ho potuto compilare qui (Eden vuole Clang 19 e CMake 3.31; questa macchina ha Clang 18): il primo controllo è la build su Actions. Nessun test sul telefono: i guadagni sono le misure di Lemon su Adreno (S24 Ultra), non sull'S25.

## Come provarla

Stessa scena, stesse impostazioni, 2-3 minuti a gioco:
1. Eden ufficiale, poi questa build (Eden S25).
2. Guarda FPS medi e minimi, e la temperatura a fine prova.
3. Se un gioco si rompe solo con questa build, dimmi quale e cosa vedi: le patch sono separate e si tolgono una alla volta.
