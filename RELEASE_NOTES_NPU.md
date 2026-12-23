# Eden S25 NPU (prova 1)

App a parte (`dev.eden.eden_emulator.s25.npu`): si installa accanto a Eden S25 r7 e non tocca i suoi giochi, salvataggi e impostazioni. Dentro ha tutto quello della r7.

Serve a rispondere a una domanda: sul Galaxy S25, Eden può aprire la NPU?

## Come si prova

1. Installa l'APK e apri **Eden S25 NPU**.
2. Nelle impostazioni apri **Lossless Scaling** e tocca **Prova la NPU**. Non servono chiavi, giochi o DLL.
3. Se dice "utilizzabile", installa la tua `Lossless.dll` nella stessa pagina (va bene anche la 3.3) e ripeti la prova: misura anche la velocità.

## Cosa vuol dire il risultato

- **Utilizzabile**: si può passare al giro dopo, spostare sulla NPU il calcolo del movimento della generazione dei frame.
- **Libreria bloccata** o **sessione rifiutata**: il telefono non lascia usare la NPU alle app. La generazione dei frame resta sulla GPU.
- **Programma non caricato** o **altro errore**: serve il codice mostrato per capire.
- **Non adatta**: la NPU si apre, ma le manca qualcosa che il programma richiede.

## Novità

- La `Lossless.dll` di Lossless Scaling 3.3, che la r7 rifiuta, viene accettata: gli shader vengono convertiti sul telefono.
- Test della NPU, con motivo e codice dell'errore.
- Nei giochi la generazione dei frame gira ancora sulla GPU: qui la NPU viene solo provata.

`Lossless.dll` non è compresa: serve la propria copia.

## Da dove viene il codice

Conversione degli shader: Droid Deck (GPL-3.0) e DXVK (zlib). Programma per la NPU: lsfg-hexagon (GPL-3.0). Commit esatti in `npu/fetch-sources.sh`, licenze in `npu/licenses/`.
