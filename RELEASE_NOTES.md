# Eden S25 stabile r10

Base: Eden master `e6bedeeef9` (11 dicembre 2026), come la r7. Serie principale 0001-0024: tutte le 21 patch della r7 più 3 nuove per la generazione dei frame. Le patch di prova P1 (rendering condizionale) e P2 (pagine volatili) restano fuori. I numeri r8 e r9 sono andati alla prova della NPU.

Si installa come aggiornamento sopra Eden S25 r4/r5/r6/r7: stessa firma (la chiave di debug fissa di Eden) e versionCode più alto, quindi giochi, salvataggi e impostazioni restano. L'app separata "Eden S25 NPU" non serve più e si può disinstallare.

## Novità rispetto alla r7

- **0022 Lossless Scaling 3.3**. La `Lossless.dll` nuova, che la r7 rifiutava, viene accettata: gli shader vengono convertiti sul telefono. Le DLL di prima funzionano come prima.
- **0023 Prova della NPU**. In Impostazioni > Lossless Scaling, "Prova la NPU" dice se Eden riesce ad aprirla e, con la DLL installata, quanti ms ci mette per frame.
- **0024 Movimento calcolato sulla NPU** (opzione nuova, **spenta di base**). La generazione dei frame può spostare dalla GPU alla NPU il calcolo del movimento, che è una parte pesante del lavoro. La GPU disegna ancora i frame generati. In cambio tutto si vede con un frame di gioco di ritardo in più. Se la NPU non si apre, è in ritardo o dà un errore, torna a lavorare la GPU senza chiudere il gioco. Con l'opzione spenta la generazione dei frame funziona come nella r7.

## Come si accende

1. Installa la tua `Lossless.dll` in Impostazioni > Lossless Scaling.
2. Tieni premuto un gioco, apri **Frame generation** e accendi **Frame generation** e **Calcola il movimento sulla NPU**. La scelta vale per quel gioco.
3. Accendi le statistiche a schermo. Nel gioco compare "FG: NPU 9.1 ms" (il numero cambia) se lavora la NPU, "FG: apro la NPU" mentre parte, "FG: GPU (NPU: motivo)" se ha rinunciato.

La prima volta la NPU parte dopo qualche secondo, perché prepara i parametri dalla DLL. Intanto lavora la GPU.

## Limiti

- Usa LSFG 3.1: LSFG 4 non ha una versione per la NPU.
- La risoluzione del movimento deve essere di almeno 256 pixel per lato. Se la NPU non ha abbastanza memoria per quella scelta, resta la GPU: in quel caso abbassa la risoluzione del movimento.
- `Lossless.dll` non è compresa: serve la propria copia.

## Verificato e non verificato

Verificato al computer, con una NPU simulata: con x2, x3 e x4 i frame generati sono identici a quelli della GPU, solo un frame di gioco più tardi. NPU che si chiude, lenta, senza memoria o assente: il gioco continua sulla GPU.

Non verificato sul telefono: la velocità della NPU dentro un gioco, il consumo e il calore. Se qualcosa non va, spegni l'opzione; la r7 resta disponibile.

## Da dove viene il codice

Conversione degli shader e scambio con la NPU: Droid Deck (GPL-3.0) e DXVK (zlib). Programma per la NPU: lsfg-hexagon (GPL-3.0). Commit esatti in `npu/fetch-sources.sh`, licenze in `npu/licenses/`.
