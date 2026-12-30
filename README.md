# Eden S25

A personal build of [Eden](https://github.com/eden-emulator/mirror), the Nintendo Switch emulator, tuned for one device: the Samsung Galaxy S25 (Snapdragon 8 Elite, **Adreno 830**) running the open-source **Turnip** Vulkan driver.

It is Eden nightly, plus the emulator-side changes from [Lemon](https://github.com/Ghael-V/Lemon-Project) (an Android fork of Eden) that help the Adreno 830, plus a few changes of my own. The goal is better performance at the same battery use, not a general-purpose fork: nothing here is tested on other GPUs.

- Base: Eden master `e6bedeeef9` (11 December 2026)
- Driver it is meant for: my Turnip build for the Adreno 830 (repo `turnip-830-eden`)
- Notes in Italian, with expected gains and what was left out: [`ADRENO830.md`](ADRENO830.md), [`ANALISI.md`](ANALISI.md)

## Releases

| Release | What it is | Use it for |
|---|---|---|
| `s25-e6bedeeef9-r11` (latest) | Stable: main series 0001-0031 | Everyday use |
| `s25-e6bedeeef9-r10` | Earlier stable: 0001-0024, first with optional NPU frame generation | Fallback |
| `s25-e6bedeeef9-r7` | Older stable: 0001-0021 | Fallback |
| `s25-e6bedeeef9-r6` | Older stable: 0001-0015 | Fallback |
| `s25-e6bedeeef9-r4` | Older stable: 0001-0011 | Fallback |
| `s25-e6bedeeef9-r9-prova-npu` (pre-release) | Separate app with the NPU test only; its source is the `prova-npu` branch | Superseded by r10 and later |
| `s25-e6bedeeef9-r5-prova` (pre-release) | 0001-0012 + both experimental patches | Testing; may glitch |

Each release has one APK, `app-mainline-release.apk`.

## Patches

### Main series (`patches/`, always applied)

| Patch | Source | What it does | Risk |
|---|---|---|---|
| 0001 ADPF | mine | Reports the busiest thread's CPU time to Android's performance hint, not the frame time, so clocks follow the real load | low |
| 0002 GPU wait | mine | The fence fallback used with Turnip wakes every waiting thread, not just one | low |
| 0003 SGSR RGBA8 | mine | Snapdragon GSR's intermediate image in 8-bit instead of 16-bit: less GPU bandwidth | low |
| 0004 Eden S25 package | mine | Installs as "Eden S25" next to the official Eden | none |
| 0005 Command buffer pool | Lemon `40684a1faf` | Resets command buffers through their own pool: less CPU on the Vulkan thread | low |
| 0006 Async shaders | Lemon `27fa877b23` | Uses the current draw's vertex count to decide what to skip while shaders compile | low |
| 0007 Depth not modified | Lemon `eafea105e8` | Doesn't mark the depth buffer modified when a draw can't write it: fewer copies and flushes | low |
| 0008 Uniform streaming to 64 KiB | Lemon `8a222a2016` + `f330204ccf`, adapted | Streams CPU-rewritten uniform buffers up to 64 KiB (Eden: 16 KiB): fewer render pass breaks, which are costly on a tiled GPU | low-medium |
| 0009 Lazy upload command buffer | Lemon `e55b690e08` | Begins the upload command buffer only when it is used | low |
| 0010 Quad shuffles | Lemon `167eb5934b` + `eaa4f4791b`, ported | Folds in-quad `SHFL.IDX` into quad broadcasts and uses native derivatives: fixes stripes on Adreno | low-medium |
| 0011 Fence acquire | Lemon `23a93b038c` (puller part) | Doesn't drain the GPU for a fence whose value is already reached | low |
| 0012 Gather rounding | Lemon `8d62cd2dc0` | Maxwell's subpixel gather rounding on Turnip too: fixes the 64x64 shadow squares in Zelda TOTK | low |
| 0013 NCE TLS registers | Lemon `705854731a` | A thread whose first run is cut short keeps its TLS registers instead of getting 0, which made the game abort | low |
| 0014 Vsync event lock | Lemon `c34df1df75` | Locks the vsync events while signalling them: fixes a crash when an applet (e.g. the no-network error) closes | low |
| 0015 NCE illegal instruction | Lemon `812955386d` | A game thread that runs an illegal instruction is stopped and logged instead of closing the whole app (seen when closing games) | low |
| 0016 Occlusion query order | Eden master `8aeb5cdd3` (#4736) | With GPU fence behavior Immediate, an occlusion result can no longer reach the game after a later "finished" marker: fixes objects flickering in and out (Ender Magnolia) | low |
| 0017 Drawer and Start button | Eden master `d0429c78e` (#4926) | Resume game also closes the drawer; Start on a controller resumes the game; fixes the Invert Confirm/Cancel option with the quick settings drawer | low (Android UI only) |
| 0018 Decode worker order | Lemon `9072248e3` | The texture decode worker stops before its decode contexts are freed: no write into freed memory when a game closes while a texture is decoding | low |
| 0019 Unmap race | Lemon `3fcd0198e` | Freeing guest GPU memory no longer records into the Vulkan command chunk while the GPU thread submits it: fixes a crash in `BeginRenderPassImpl` | low |
| 0020 NCE direct mapping | Lemon `fb5fc1415`, adapted | Each program load picks NCE direct mapping again: a game run without NCE after one with NCE (same app session) no longer fails every mapping and leaks memory | low |
| 0021 Two Android crashes | Lemon `e93c23dde`, paths moved | The driver manager's Fetch button no longer closes the app after Android recreated the screen; the setup wizard no longer crashes when its state is saved early | low (Android UI only) |
| 0022 Lossless Scaling 3.3 | mine; translator from [Droid Deck](https://gitlab.com/droiddeck/DroidDeck) (PR #4599) and DXVK | Accepts a `Lossless.dll` whose shaders are D3D11 bytecode only, by translating them on the phone. Older DLLs load as before | low |
| 0023 NPU test | mine; engine from [lsfg-hexagon](https://github.com/daniel-h-0/lsfg-hexagon) | Settings > Lossless Scaling > Test the NPU: says whether the phone lets Eden open its Hexagon NPU and, with the DLL installed, how long a frame's motion estimation takes there | low (runs only when tapped) |
| 0024 Motion on the NPU | mine, after Droid Deck's `lsfg_npu_host.cpp` | **Off by default.** Frame generation option that moves LSFG 3.1's motion estimation from the GPU to the NPU. Frames are shown one game frame later. Falls back to the GPU if the NPU doesn't open, is late or fails | none when off; medium when on |
| 0025 Event wait race | Lemon `35c7ede89` | A game that waits on a GPU event again right after being woken now really waits, instead of being told the event is busy and overwriting commands the GPU has not read yet. Lemon saw Super Mario Galaxy freeze on the title screen in about one launch out of three | low |
| 0026 DMA copies with a remap | Lemon `008456cd4` | GPU copies set up in elements (e.g. 4 bytes each) were measured in bytes and copied nothing or too little. Lemon reports Super Mario Galaxy 2 going from 30 to 60 fps on the Adreno 830. Copies whose elements have more than one component now take the CPU path: right data, but slower where a game does many of them | low-medium |
| 0027 Large staging buffers | Lemon `e8f99ac4a` | Uploads above 256 MiB take the memory they need rather than the next power of two, and finished ones are freed before making another | low |
| 0028 Surface after loading | Lemon `d420dacea` | If the screen turned while the game was loading, the picture no longer stays squashed | low |
| 0029 LoadOpenContext | Eden master `51512a34c` (#5068) | Answers an account call that was missing. A user reported EA FC 26 closing on Play Offline; its author has not tried it in that game | low |
| 0030 2D blit on the CPU | Eden master `db6678994` (#5029) | Right component order and small floats when a 2D copy falls back to the CPU: fixes wrong colours there. No game known to show it | low |
| 0031 Amiibo version | Eden master `276b9eff7` (#5024) | An amiibo whose version isn't 0 loads, and keeps its version when saved | low |

### Experimental (`patches-prova/`, only when the build's "prova" box is ticked)

| Patch | Source | What it does | Risk |
|---|---|---|---|
| P1 Conditional rendering | mine | Lets Turnip use host conditional rendering again, so the GPU skips hidden draws | medium: Eden turned it off for Turnip glitches |
| P2 Volatile pages | Lemon `3a979a33ee`, rewritten for Eden's memory code | A page the game rewrites every frame stops faulting on each write; the GPU caches over it are invalidated before each command list and present. Lemon measured up to about two CPU cores saved in one game | medium-high: stale data or glitches for a frame are possible |

### Frame generation on the NPU

1. Install your own `Lossless.dll` under Settings > Lossless Scaling and tap **Test the NPU** there.
2. Press and hold a game, open **Frame generation**, and turn on frame generation and **Estimate motion on the NPU**. The choice is per game.
3. With the statistics overlay on, a running game shows `FG: NPU 9.1 ms` when the NPU does the work, `FG: opening the NPU` while it starts, or `FG: GPU (NPU: reason)` if it was given up.

The first start with a new motion resolution takes a few seconds, while the parameters are made from the DLL; the GPU works meanwhile. Sources and versions: `npu/fetch-sources.sh` takes the third-party code from pinned commits, and `npu/libthorflow_skel.so` is lsfg-hexagon's `build_dsp.sh` at commit `984b772a` (Ubuntu 24.04's clang-18 and lld-18, SHA-256 `ad59bdfd...`). `Lossless.dll` is not here and is not in any release: it is a paid program, bring your own copy.

## Install

1. Download the APK from a release.
2. Install it. It uses the package `dev.eden.eden_emulator.s25`, so it sits next to the official Eden and has its own data; set up keys, firmware and games again.
3. In Eden S25, pick the Turnip driver under the GPU driver manager.

The APK is signed with the fixed debug key that ships in Eden's source tree, so every release here has the same signature. A newer release installs as an update over an older one (r4 → r6 → r7 → r10 → r11), keeping games, saves and settings. Each build has a higher versionCode (Eden derives it from the build time). Android may ask to allow installing from this source.

## Recommended settings

- GPU accuracy: Normal; resolution 1x (or 0.75x with Snapdragon GSR where a game is heavy)
- Try per game: Extended Dynamic State, Vertex Input Dynamic State, Optimized vertex buffers. Eden turns them off on Android because some games break with Turnip; where a game holds up, they cut shader-compile stutter.
- GPU fence behavior: try Immediate
- To compare: same scene, same settings, 2-3 minutes with the previous release and then the new one, watching average and minimum FPS and temperature

## Build

Actions → **Build Eden S25** → Run workflow. Inputs:

- `eden_ref`: an Eden mirror commit, as a **full SHA** (or `master`)
- `prova`: also apply `patches-prova/` (the release is then marked as a pre-release with a `-prova` suffix)

- `titolo`: optional release title

If `RELEASE_NOTES.md` exists in this repository, the release uses it as its description.

The workflow only runs when started by hand; pushes don't start it. A build takes about 50-60 minutes.

## Credits and license

- [Eden](https://github.com/eden-emulator/mirror) and its contributors, building on yuzu and Citra
- The Lemon-Ade team, for [Lemon](https://github.com/Ghael-V/Lemon-Project); the tables above name the Lemon commit behind each patch taken from it
- Mesa's Turnip developers
- [Droid Deck](https://gitlab.com/droiddeck/DroidDeck) and [lsfg-hexagon](https://github.com/daniel-h-0/lsfg-hexagon) for the NPU frame generation (both GPL-3.0-or-later; the latter includes BacterIA's weights, MIT), [DXVK](https://github.com/doitsujin/dxvk)'s DXBC translator (zlib). Their licence texts are in `npu/licenses/`

Eden and Lemon are licensed GPL-3.0-or-later, and so are the patches in this repository. This is a personal, unofficial build; it is not affiliated with the Eden or Lemon projects.
