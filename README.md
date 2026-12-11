# MiSans Flex clocks for ColorOS 17

Bring HyperOS-style flexible lockscreen clocks to ColorOS 17. You get two new clock fonts that stretch as you drag them, smarter layouts, and smooth animations all the way from AOD to the homescreen.

## Highlights

- **Two new clock fonts.** Font #4 is **MiSans Rounded Flex** (`MiSansRoundedF`) and Font #5 is **MiSans Square Flex** (`MiSansSquareF`). They appear next to the stock fonts in the clock editor.
- **Rubber-stretch width.** Drag the clock sideways and the digits widen in proportion, up to 2.5% from each screen edge. The colon keeps its shape.
- **Super-tall height.** Drag the clock down and the digits grow taller without getting bolder. They can reach almost to the flashlight and camera shortcuts.
- **Format 1, auto-colon.** The colon appears when the clock is wide enough and hides when it is squeezed narrow.
- **Format 3, smart layout.** A narrow clock snaps to the left, with the date and a widget beside it. A wide clock centers across the full width.
- **Weight slider.** The editor's weight slider works on both new fonts.
- **Seamless morph.** The clock moves smoothly between AOD, the lockscreen and the homescreen.
- **Balanced `HH:1m` spacing & jump-free transitions.** Live glyph-stem measurement keeps the colon-to-`1` gap optically equal to the hour-to-colon gap across every width and height stretch on both MiSans fonts, while baking resting offsets directly into digit layout bounds (`DigitalTimeView.offsetLeftAndRight` with zero parent-container `translationX`) so `1` never jumps or flashes a single frame when moving between AOD, lockscreen, and homescreen.

## Quick start

This repository distributes **only the open-source patcher scripts and diffs** — no OEM APKs or proprietary fonts are hosted here. To build your own patched clock APK:

1. **Extract your stock ColorOS 17 clock APK** from your device or ROM image:
   `/system_ext/app/KeyguardPersonalityClocks/KeyguardPersonalityClocks.apk`
2. **Extract the two source variable fonts** from your Xiaomi HyperOS firmware:
   `MiSansRoundedF.ttf` and `MiSansSquareF.ttf`
3. **Adapt the fonts** to ColorOS 17's 3-axis (`wght` + `HGHT` + `wdth`) clock format using `adapt_misans_fonts.py` (or let `misans_flex_patcher.py` invoke it automatically):

```bash
python3 adapt_misans_fonts.py \
  --rounded MiSansRoundedF.ttf \
  --square MiSansSquareF.ttf \
  --out-dir out/fonts
```

4. **Patch and sign your stock APK** with `misans_flex_patcher.py`:

```bash
python3 misans_flex_patcher.py \
  --input KeyguardPersonalityClocks.apk \
  --fonts-dir out/fonts \
  --build-tools ~/Android/Sdk/build-tools/36.0.0 \
  --android-jar ~/Android/Sdk/platforms/android-36/android.jar \
  --baksmali baksmali.jar --smali smali.jar \
  --out out/KeyguardPersonalityClocks_patched.apk
```

*(You can also skip step 3 and pass `--misans-rounded MiSansRoundedF.ttf --misans-square MiSansSquareF.ttf` directly to `misans_flex_patcher.py` in a single command.)*

The patcher does the following:

1. Adapts (or loads from `--fonts-dir`) the two MiSans fonts in the 3-axis ColorOS clock format.
2. Stage 0: brings a stock APK up to the MiSans-ready base (Font #4 slot, colon kerning helper and a few related fixes; see `stage0/`). This step is skipped automatically if your APK already has it.
3. Compiles two helper classes (`MiSansFlexStretchHelper` and `MiSansColonOneKerningHelper`) and applies 22 small code patches to the clock app.
4. Rebuilds the APK without recompiling resources, so layouts, `resources.arsc` and native libraries stay byte-identical.
5. Aligns native libraries to 16 KB, then signs with APK Signature Scheme v1, v2 and v3 and checks the result.

If you don't pass `--ks`, a private local signing key is created next to the output. To use your own key, pass `--ks your.p12 --ks-alias your-alias --ks-pass pass:...`. Pass `--emit-patches DIR` if you also want readable `.patch` files of every code change.

### Installing it

This is a **system app**, and the patched APK is signed with a different key than the stock one. That means you can't install it as an ordinary app update. Instead:

1. Put it in place of the stock file at `/system_ext/app/KeyguardPersonalityClocks/KeyguardPersonalityClocks.apk`, either in your ROM image or with a systemless module.
2. Delete the `oat/` folder next to it, if there is one.
3. Reboot.

Then open the lockscreen clock editor, pick Font #4 or #5, and drag the clock to stretch it.

## Requirements

- A **ColorOS 17** `KeyguardPersonalityClocks.apk`. Other versions will probably not match the patch anchors, and the patcher stops instead of guessing.
- Python 3.10+, JDK 17+ (`javac`, `java`, `keytool`).
- Android SDK build-tools (`d8`, `zipalign`, `lib/apksigner.jar`) and a platform `android.jar` (API 35 or newer).
- smali/baksmali 2.5+ or 3.x. Give the tool path or the `.jar`.
- For the font step: `pip install fonttools` (and `pillow` if you want `--preview`).
- The source fonts `MiSansRoundedF.ttf` and `MiSansSquareF.ttf` from a HyperOS build. They are **not** included in this repository.

## What's in this repo

| Path | What it is |
| --- | --- |
| `misans_flex_patcher.py` | One-command patcher (embeds both Java helpers; stock APK → patched, signed APK) |
| `adapt_misans_fonts.py` | Converts MiSans Rounded/Square into the 3-axis clock font format |
| `stage0/*.patch`, `stage0/new/` | Stage 0: stock → MiSans-ready base (16 small diffs + the colon kerning helper) |
| `patches/*.patch` | Readable diffs of the 22 main smali changes, generated by the patcher |

## Compatibility notes

- Tested on the stock ColorOS 17 `KeyguardPersonalityClocks.apk` (`17.0.23`, from a 17.0.1.200 build). The output matched our prebuilt APK smali for smali. Other builds may need the patch anchors adjusted.
- Stage 0 removes `.line` debug info from the app's smali. This only affects line numbers in stack traces.
- The font step stamps today's date into the font header. Set `SOURCE_DATE_EPOCH` if you need byte-for-byte reproducible fonts.
- Patching never needs root. Nothing in this repo touches a phone.

## Credits

- **MiSans** fonts are by Xiaomi. Use them under Xiaomi's MiSans font license.
- **ColorOS** and `KeyguardPersonalityClocks` belong to OPPO.
- [smali/baksmali](https://github.com/google/smali), [fontTools](https://github.com/fonttools/fonttools), and the Android SDK build tools.

## License

The scripts in this repository are released under the MIT License (see `LICENSE`). That license covers only the scripts. It does **not** cover the ColorOS APK, the MiSans fonts, or any APK or font produced by the scripts, which stay under their owners' terms.
