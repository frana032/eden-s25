# Eden sull'S25: cosa si può ottimizzare nel codice (non nel driver)

Base analizzata: Eden master `e6bedeeef` (11 dicembre 2026, mirror GitHub), con il tuo Turnip r7 su Adreno 830.
I guadagni qui sotto sono **stime dal codice, non misure**: nulla è stato compilato per Android né provato su un telefono.

## In breve

| # | Cosa | Guadagno atteso | Rischio | Patch |
|---|------|-----------------|---------|-------|
| 1 | ADPF: dire ad Android quanto lavora davvero la CPU | Batteria lato CPU, potenzialmente il più grande | Medio (possibili scatti se Android abbassa troppo i clock) | 0001 |
| 2 | Svegliare tutti i thread in attesa della GPU | Meno micro-scatti con Turnip | Molto basso | 0002 |
| 3 | SGSR: immagine di uscita a 8 bit invece di 16 | Circa 1 GB/s di traffico memoria in meno a 60 fps | Basso | 0003 |
| 4 | Rendering condizionale sulla GPU anche con Turnip | La GPU salta disegni nascosti, nei giochi che lo usano | Sconosciuto, sperimentale | 0005 (prova) |
| 5 | Togliere la copia finale nella swapchain | Una copia a schermo intero in meno per frame | Medio, lavoro medio | non fatta |
| 6 | Audio AAudio in modalità risparmio | Un po' di batteria a schermo fermo | Più latenza (circa 85 ms) e crepitii possibili | non fatta |
| 7 | Pacchetto "Eden Optimized" contro quello normale | Da verificare: il profilo giochi di Samsung può alzare i clock | Nessuno, è una scelta | nessuna |

## 1. ADPF (src/common/adpf.cpp)

**Problema.** Eden apre una sessione ADPF (APerformanceHint) e a ogni frame riporta la *durata del frame*. Quando il gioco è agganciato a 30 o 60 fps, la durata è sempre circa uguale al target, quindi Android crede che la CPU sia sempre al limite e non abbassa mai i clock, anche se i thread lavorano metà del tempo.

**Patch 0001.** Per i frame puntuali riporta il tempo CPU effettivo del thread più carico della sessione (letto con il clock per-thread di Linux). I frame in ritardo continuano a riportare la durata reale, così Android alza i clock quando serve.

**Guadagno.** Può essere il cambiamento con più effetto sulla batteria lato CPU, ma dipende da quanto il governor Samsung ascolta ADPF. Non ho modo di stimarlo in mW senza prova.

**Rischio.** Se Android abbassa i clock troppo in fretta, alcuni frame possono arrivare in ritardo prima che la sessione reagisca. Da guardare nei giochi con carico molto variabile.

## 2. Attesa della GPU con Turnip (vk_master_semaphore.cpp)

Con Turnip Eden non usa i timeline semaphore e ripiega su un thread che aspetta le fence. Quando una fence finisce, quel thread sveglia **un solo** thread in attesa (`notify_one`). Se ne aspettano due (per esempio il presentatore e il texture cache), il secondo resta fermo fino al frame dopo.

**Patch 0002:** `notify_all`. Rischio quasi nullo, possibile riduzione di micro-scatti. Guadagno difficile da quantificare.

## 3. SGSR in RGBA8 (present/sgsr.cpp)

Con Snapdragon GSR (quello che usi) l'immagine intermedia è RGBA16F, ma subito dopo viene letta 1:1 e scritta in un'immagine a 8 bit. Il formato a 16 bit raddoppia scrittura e lettura senza dare qualità.

**Patch 0003:** usa RGBA8. Circa 17–20 MB in meno per frame a risoluzione schermo, quindi circa 1 GB/s a 60 fps. Stima del risparmio: da qualche decina a forse 100 mW; la compressione UBWC di Turnip può ridurre la differenza reale. FSR non l'ho toccato.

## 4. Rendering condizionale con Turnip (vk_query_cache.cpp), solo prova

Eden ha due funzioni disattivate per Turnip: la sincronizzazione anticipata delle query e il rendering condizionale sulla GPU (VK_EXT_conditional_rendering). Il blocco risale a yuzu, senza un motivo scritto che riguardi Turnip; il tuo driver espone l'estensione.

**Patch 0005 (patches-prova):** toglie Turnip da quei due controlli. Nei giochi che usano le occlusion query la GPU può saltare i disegni nascosti invece di farli tutti. Può anche non cambiare nulla, o dare artefatti (oggetti che spariscono o lampeggiano). Va provata gioco per gioco.

## 5. Copia finale nella swapchain (vk_present_manager.cpp), non fatta

Ogni frame viene disegnato in un'immagine propria e poi copiato con `vkCmdBlitImage` nella swapchain. Disegnare il passaggio finale direttamente nella swapchain toglierebbe una copia a schermo intero per frame (circa 10 MB letti e scritti). Richiede di riorganizzare il thread di presentazione: lavoro medio, rischio medio. Ha senso solo se le patch 1–3 danno risultati e vuoi spingere oltre.

## 6. Audio (cubeb AAudio), non fatta

Eden chiede sempre una latenza bassa, quindi AAudio usa la modalità LOW_LATENCY, che tiene il DSP più sveglio. Con un buffer più grande si passa a POWER_SAVING, ma aumenta la latenza audio e c'è il rischio di crepitii con il buffer di Eden. Da provare solo come esperimento.

## 7. "Eden Optimized" contro Eden normale

La variante "Optimized" usa il nome pacchetto di Genshin Impact. Questo può far scattare i profili gioco di Samsung, che di solito alzano i clock: più prestazioni, probabilmente più consumo. Per la batteria la versione normale potrebbe andare meglio. Non verificato: è da misurare.

## Cose guardate e scartate

- **ASTC, cache delle pipeline, NCE, `ANativeWindow_setFrameRate`, modalità Turbo:** già fatti bene in Eden.
- **UBWC:** con il tuo Turnip le immagini di Eden restano compresse.
- **loadOp nei passaggi di post-processing:** su Turnip quei passaggi girano già in sysmem, costo vicino a zero.
- **Frame limiter con attesa attiva:** è codice che non viene mai chiamato.
- **Graphics Pipeline Library / shader object:** guadagno vero sugli scatti da compilazione, ma è un lavoro enorme, non adatto a un fork personale.
- **Game mode di Android:** Eden dichiara `supportsBatteryGameMode=false`; cambiarlo serve solo se usi la modalità batteria del Game Dashboard, che su One UI di solito non c'è.

## Cosa non ho potuto controllare

- Le issue e le pull request aperte su git.eden-emu.dev e i fork Android di terzi: non raggiungibili da qui. Qualcuno potrebbe aver già lavorato su queste stesse cose.
- Nessuna build Android: solo `adpf.cpp` è stato verificato a livello di sintassi. Le altre patch sono piccole e si applicano pulite su master.

## Conviene un fork?

**Sì, ma leggero.** Non un fork di Eden intero da mantenere, ma un repository privato con:

- `patches/` (0001–0004) e `patches-prova/` (0005);
- un workflow GitHub Actions (bozza in `github-workflow-build.yml`) che scarica l'ultimo Eden, applica le patch, compila il flavor normale in Release e pubblica l'APK nelle Release.

Funziona come per il driver: quando esce una nightly che ti interessa, avvii il workflow. Se una patch smette di applicarsi, la build fallisce e si sistema quella sola patch.

L'APK si installa come **"Eden S25"** accanto all'Eden ufficiale (patch 0004). Quindi dovrai reimportare chiavi e giochi, e la cache degli shader si ricostruisce da zero. È firmato con la chiave di debug.

Le patch 1 e 2 sono generiche: se funzionano, varrebbe la pena proporle agli sviluppatori di Eden, così finiscono nelle nightly e il fork serve meno.

## Come provarle

1. Stesso gioco, stessa scena, circa 20 minuti, schermo alla stessa luminosità, stessa temperatura di partenza.
2. Prima Eden ufficiale, poi Eden S25 con le patch 0001–0004.
3. Annota: % di batteria consumata, temperatura a fine prova, FPS medi e se ci sono scatti.
4. Se va bene, rifai la prova con la build "prova" (0005) in un gioco che ha oggetti che spariscono dietro altri.
