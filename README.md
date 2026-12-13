# Eden S25

Patch personali per Eden (emulatore Switch) sul Galaxy S25 (Adreno 830, driver Turnip).

- `patches/`: serie principale, applicata sempre: 0001-0004 mie (ADPF, attesa GPU, SGSR a 8 bit, app "Eden S25"), 0005-0010 prese da Lemon, 0011 da Lemon adattata.
- `patches-prova/`: esperimenti, applicati solo se scegli "prova" nella build.
- `ANALISI.md`: cosa fa ogni patch, guadagno stimato e rischi.

## Come compilare

Actions → **Build Eden S25** → Run workflow. Puoi indicare un commit di Eden (vuoto = master) e se includere le patch di prova.
L'APK finisce nelle Release. Si installa come "Eden S25" accanto all'Eden ufficiale; è firmato con la chiave di debug.

Codice di Eden: https://github.com/eden-emulator/mirror (GPL-3.0). Le patch seguono la stessa licenza.
