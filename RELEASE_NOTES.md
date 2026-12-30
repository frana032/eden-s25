# Eden S25 stabile r11

Base: Eden master `e6bedeeef9` (11 dicembre 2026), come la r10. Serie principale 0001-0031: tutte le 24 patch della r10 più 7 correzioni, quattro da Lemon 2.2.0 e tre da Eden. Le patch di prova P1 e P2 restano fuori.

Si installa come aggiornamento sopra Eden S25 r4/r5/r6/r7/r10: stessa firma (la chiave di debug fissa di Eden) e versionCode più alto, quindi giochi, salvataggi e impostazioni restano.

## Novità rispetto alla r10

- **0025 Super Mario Galaxy** (Lemon): il gioco poteva bloccarsi sulla schermata del titolo, secondo Lemon in circa un avvio su tre. Un'attesa della GPU finiva troppo presto.
- **0026 Super Mario Galaxy 2** (Lemon): certe copie della GPU erano misurate male e non copiavano nulla. Lemon dichiara da 30 a 60 fps su Adreno 830.
- **0027 Caricamenti molto grandi** (Lemon): sopra 256 MB si usa la memoria che serve, non fino al doppio.
- **0028 Schermo girato durante il caricamento** (Lemon): l'immagine non resta più schiacciata.
- **0029 Account** (Eden #5068): risponde a una chiamata che mancava. Un utente segnalava EA FC 26 che si chiudeva con "Play Offline"; l'autore non l'ha provata in quel gioco.
- **0030 Colori delle copie 2D fatte dalla CPU** (Eden #5029).
- **0031 Amiibo** (Eden #5024): si caricano anche quelli con versione diversa da 0.

## Da sapere

Con la 0026 alcune copie che prima erano veloci ma sbagliate passano dalla CPU: il risultato è giusto, ma un gioco che ne fa molte può andare più piano. Se un gioco perde fps rispetto alla r10, la r10 resta disponibile.

## Verificato e non verificato

Verificato al computer: tutte le patch si applicano in ordine, i file comuni toccati compilano, i test di Eden per le copie 2D passano.

Non verificato: niente di questa release è stato provato sul telefono. I numeri sui due Galaxy sono di Lemon, non misurati qui.

## Da dove viene il codice

0025-0028: [Lemon](https://github.com/Ghael-V/Lemon-Project), di Ghael-V. 0029-0031: [Eden](https://github.com/eden-emulator/mirror), di brickframe e John. Il resto come nella r10; commit e licenze in `README.md` e `npu/`.
