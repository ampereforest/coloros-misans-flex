#!/usr/bin/env python3
"""MiSans Flex patcher for the ColorOS 17 KeyguardPersonalityClocks.apk (lockscreen clocks).

Takes YOUR stock ColorOS 17 KeyguardPersonalityClocks.apk and produces a patched, re-signed APK that adds:
  - Font #4 "MiSans Rounded Flex" and Font #5 "MiSans Square Flex" (3-axis variable: weight, height, width)
  - Proportional horizontal rubber-stretch + super-tall vertical stretch while dragging the clock
  - Format 3: auto-snap left (+ side widget) when narrow, centered full width when wide (2.5% margins)
  - Format 1: auto-colon when wide, hidden when condensed; super-tall height down to the shortcuts
  - Weight slider support and seamless AOD <-> Lockscreen <-> Homescreen morph

Pipeline (no resource recompilation: resources.arsc, layouts and native libs stay byte-identical):
  javac helper -> d8 -> baksmali; baksmali stock dex; 21 surgical smali patches; smali;
  zip rebuild (+ 2 adapted fonts); zipalign -P 16 (16 KB .so alignment); apksigner V1/V2/V3; self-checks.

Nothing here talks to a phone. Installing the result requires replacing the system app in your ROM.
"""

import argparse
import hashlib
import os
import re
import shlex
import shutil
import struct
import subprocess
import sys
import zipfile

# Filled in by configure() from the command line.
LIVE_BASE = FONT4_TTF = FONT5_TTF = OUT_SIGNED = TMP_BUILD = None
ANDROID_JAR = APKSIGNER_JAR = ZIPALIGN = D8 = None
BAKSMALI = SMALI = None  # command prefixes (lists)
SIGN_ARGS = None          # apksigner key arguments (list)
JAVA_TMP_OPT = None       # e.g. "-Djava.io.tmpdir=..." or None
PATCH_DIR = None          # optional: write unified .patch files here

FONT4_BASENAME = "MiSansRoundedF_OPPOSans4.0.ttf"
FONT5_BASENAME = "MiSansSquareF_OPPOSans4.0.ttf"
DIGITAL_FONTS_10 = [
    "fonts/tunable/OPPOSans4.0.ttf",
    "fonts/tunable/OPPODigit00.ttf",
    "fonts/tunable/OPPOSerif.ttf",
    f"fonts/tunable/{FONT4_BASENAME}",
    f"fonts/tunable/{FONT5_BASENAME}",
    "fonts/fixed/OPPODigit01.ttf",
    "fonts/fixed/OPPODigit06.ttf",
    "fonts/fixed/OPPODigit04.ttf",
    "fonts/fixed/OPPODigit07.ttf",
    "fonts/fixed/OPPODigit08.ttf",
]

HELPER_JAVA = r"""package com.oplus.keyguard.clock.digital.util.ext;

import android.content.Context;
import android.graphics.Paint;
import android.graphics.Typeface;
import android.os.Handler;
import android.os.Looper;
import android.provider.Settings;
import android.util.Log;
import android.util.LruCache;
import android.view.View;
import android.view.ViewGroup;
import android.widget.FrameLayout;
import com.google.gson.stream.JsonReader;
import com.google.gson.stream.JsonWriter;
import com.oplus.keyguard.clock.digital.config.DigitalClockStyleConfig;
import com.oplus.keyguard.clock.digital.domain.intent.ClockViewRootIntent;
import com.oplus.keyguard.clock.digital.domain.state.ClockViewRootState;
import com.oplus.keyguard.clock.digital.domain.state.Scene;
import com.oplus.keyguard.clock.digital.ui.pipeline.RenderPipelineContext;
import com.oplus.keyguard.clock.digital.ui.view.ClockContainer;
import com.oplus.keyguard.clock.digital.ui.view.ClockTimeView;
import com.oplus.keyguard.clock.digital.ui.view.ClockViewEntry;
import com.oplus.keyguard.clock.digital.ui.view.DateMessageView;
import com.oplus.keyguard.clock.digital.ui.view.DigitalTimeContainer;
import com.oplus.keyguard.clock.digital.ui.view.MyEditBoxView;
import com.oplus.keyguard.clock.digital.ui.view.SingleClockView;
import com.oplus.keyguard.config.ClockStyle;
import java.util.Collections;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.WeakHashMap;

public final class MiSansFlexStretchHelper {
    private static final String TAG = "MiSansFlexStretch";

    public static final int WDTH_MIN = 10;
    public static final int WDTH_FONT_MAX = 100;
    public static final int WDTH_MAX = 160;          // 10..100: TTF wdth; 101..160: Format 3 isotropic width expansion to 95%
    public static final int HGHT_FONT_MAX = 1560;    // v3c TTF pure-vertical super-lonjong HGHT axis (0% horizontal blow-up!)
    public static final int ONE_ROW_MIN_H = 20;
    public static final int ONE_ROW_MAX_H = 1560;
    public static final int TWO_ROW_MIN_H = 30;
    public static final int TWO_ROW_MAX_H = 740;

    private static final int STYLE_CENTER_HORIZ = 0;
    private static final int STYLE_CENTER_VERT = 7;

    // Margins: exact 2.5% L/R (clock row <= 95% screenW) and 2.5% above Flashlight & Camera shortcuts (~88.8% screenH)
    private static final float MARGIN_LR_FRAC = 0.025f;
    private static final float MAX_WIDTH_FRAC = 0.950f;
    private static final float MAX_BOTTOM_FRAC = 0.888f;

    // Format 3 left-snap <-> centered transition thresholds (wdth 42..54 corresponds to ~48%..53% screen width)
    private static final int F3_LEFT_WDTH = 42;
    private static final int F3_CENTER_WDTH = 54;
    private static final int F3_MID_WDTH = 48;

    // Format 3 isotropic textSize expansion above wdth=100 (reaches 95% width at wdth ~150..160)
    private static final float F3_EXTRA_SCALE_MAX = 0.65f;
    // Format 1 stays strictly 1.00x textSize (pure vertical HGHT up to 1560 -> 2.5% above shortcuts with FULL horizontal width freedom!)
    private static final float F1_TALL_SCALE_MAX = 0.0f;

    // ColorOS TextFontHeightUtil formula: H = textSize * (0.748 + 0.003462 * h)
    private static final float H_BASE = 0.748f;
    private static final float H_SLOPE = 0.003462f;

    private static final Map<ClockTimeView, Integer> VIEW_APPLIED_WDTH =
            Collections.synchronizedMap(new WeakHashMap<ClockTimeView, Integer>());
    private static final LruCache<String, Typeface> TF_CACHE = new LruCache<String, Typeface>(128);
    private static final LruCache<String, Float> UNIT_W_CACHE = new LruCache<String, Float>(256);
    private static final ThreadLocal<Integer> PENDING_PARSED_WDTH = new ThreadLocal<Integer>();

    private static final String SETTINGS_KEY = "dada_misans_wdth";
    private static volatile int sActiveWdth = WDTH_MIN;
    private static volatile boolean sWdthKnown = false;
    private static volatile Context sAppCtx = null;
    private static volatile int sPublishedWdth = -1;
    private static volatile boolean sPublishDisabled = false;
    private static volatile String sLastFamilyAsset = null;
    private static int sPublisher = -1;
    private static Handler sMain = null;
    private static final Runnable PUBLISH = new Runnable() {
        @Override public void run() { publishNow(); }
    };

    // Closed-form drag session snapshot (frozen at dragStart -> ZERO layout feedback tremor!)
    private static volatile boolean sDragActive = false;
    private static volatile boolean sDragFirstFrame = true;
    private static volatile float sDragDeltaXOffset = 0.0f;
    private static volatile float sLastDragDeltaX = 0.0f;
    private static volatile int sDragStartWdth = WDTH_MIN;
    private static volatile int sDragStartHeight = 500;
    private static volatile int sDragStartStyle = STYLE_CENTER_HORIZ;
    private static volatile boolean sDragStartColon = false;
    private static volatile float sDragStartRowW = 0.0f;
    private static volatile float sDragStartSingleRowH = 0.0f;
    private static volatile float sDragOrigTextSize = 0.0f;
    private static volatile float sDragClockTopPx = 0.0f;
    private static volatile boolean sCurShowColon = false;
    private static volatile boolean sCurF3Centered = false;
    private static volatile boolean sF3StateInit = false;

    // Telemetry from ClockTimeView.onLayout (used ONLY for clockTop calibration & diagnostics, NEVER for clamp feedback!)
    private static volatile float sObservedClockTopPx = 0.0f;
    private static volatile float sObservedRowW = 0.0f;
    private static volatile float sObservedRootW = 0.0f;
    private static volatile int sObservedWdth = 0;
    private static volatile int sObservedRows = 0;

    private static volatile int sLastLoggedWdth = -1;
    private static volatile int sLastLoggedStyle = -1;
    private static volatile int sLastLoggedH = -1;
    private static volatile boolean sLastLoggedColon = false;

    private MiSansFlexStretchHelper() {}

    public static boolean isMiSansFamily(String familyName) {
        return familyName != null && (familyName.contains("MiSansRoundedF") || familyName.contains("MiSansSquareF"));
    }

    public static boolean isMiSansConfig(DigitalClockStyleConfig cfg) {
        return cfg != null && isMiSansFamily(cfg.getTimeFamilyName());
    }

    private static String toAssetPath(String familyName) {
        if (familyName == null) return "fonts/tunable/MiSansRoundedF_OPPOSans4.0.ttf";
        return familyName.startsWith("fonts/") ? familyName : ("fonts/tunable/" + familyName);
    }

    public static int clampWdth(int w) {
        if (w < WDTH_MIN) return WDTH_MIN;
        if (w > WDTH_MAX) return WDTH_MAX;
        return w;
    }

    public static int clampFontWdth(int w) {
        if (w < WDTH_MIN) return WDTH_MIN;
        if (w > WDTH_FONT_MAX) return WDTH_FONT_MAX;
        return w;
    }

    private static float heightFactor(int h) {
        int ch = Math.max(1, Math.min(HGHT_FONT_MAX, h));
        return H_BASE + H_SLOPE * (float) ch;
    }

    private static float format3TextSizeScaleForWdth(int wdth) {
        if (wdth <= WDTH_FONT_MAX) return 1.0f;
        float t = (float) (Math.min(WDTH_MAX, wdth) - WDTH_FONT_MAX) / (float) (WDTH_MAX - WDTH_FONT_MAX);
        return 1.0f + t * F3_EXTRA_SCALE_MAX;
    }

    private static float format1TextSizeScaleForHeight(int h) {
        if (h <= 1200) return 1.0f;
        float t = (float) (Math.min(ONE_ROW_MAX_H, h) - 1200) / (float) (ONE_ROW_MAX_H - 1200);
        return 1.0f + t * F1_TALL_SCALE_MAX;
    }

    private static float baseTextSizePx(Context ctx, int style) {
        float density = (ctx != null) ? ctx.getResources().getDisplayMetrics().density : 3.0f;
        if (density <= 0.5f) density = 3.0f;
        // Exact stock dimens from resources.arsc: Format 1 = 96dp, Format 3 = 106dp
        return ((style == STYLE_CENTER_VERT) ? 106.0f : 96.0f) * density;
    }

    /**
     * Hooked from ClockTypeFaceMetricsBuilderEx.getClockTimeTextSize:
     *   - Format 3 (style=7): 1.00x for wdth 10..100 (fits LEFT column cleanly), smoothly scales 1.00x -> 1.65x
     *     for wdth 101..160 so centered Format 3 stretches all the way to 95% width (2.5% L/R margins)!
     *   - Format 1 (style=0): 1.00x for h 1..1200, gently scales 1.00x -> 1.14x for h 1201..1470 so super-lonjong
     *     reaches exact 2.5% above Flashlight & Camera shortcuts with crisp thin strokes!
     */
    public static float scaleClockTimeTextSize(float origSize, int fontHeight, ClockStyle style, String familyName) {
        if (!isMiSansFamily(familyName) || style == null) {
            return origSize;
        }
        if (style == ClockStyle.CENTER_VERTICAL_SINGLE_CLOCK) {
            return origSize * format3TextSizeScaleForWdth(currentWdth(null));
        }
        if (style == ClockStyle.CENTER_HORIZONTAL_SINGLE_CLOCK) {
            return origSize * format1TextSizeScaleForHeight(fontHeight);
        }
        return origSize;
    }

    // ---- Format 3 Left-vs-Center single source of truth (Section 3) -------------------------

    public static boolean isFormat3Centered(DigitalClockStyleConfig cfg) {
        if (cfg == null) return false;
        int w = getConfigWdth(cfg);
        if (sDragActive && sDragStartStyle == STYLE_CENTER_VERT && sF3StateInit) {
            return sCurF3Centered;
        }
        return w >= F3_MID_WDTH;
    }

    /** Returns true if Format 3 MiSans should use Classic/Centered layout; returns -1 for non-MiSans (stock). */
    public static int resolveFormat3ClassicOverride(DigitalClockStyleConfig cfg) {
        if (!isMiSansConfig(cfg)) return -1;
        if (cfg.getClockStyle() != STYLE_CENTER_VERT) return -1;
        return isFormat3Centered(cfg) ? 1 : 0;
    }

    public static int resolveFormat3ClassicOverrideFromState(ClockViewRootState state) {
        if (state == null) return -1;
        DigitalClockStyleConfig cfg = state.getKeyguardClockStyleConfig();
        if (cfg == null) cfg = state.getProcessClockStyleConfig();
        return resolveFormat3ClassicOverride(cfg);
    }

    /**
     * Hooked from StyleWidgetLogic.getClockPhaseState & resolveClockPhaseDuringFontHeightDrag:
     *   Returns 3 (Centered / Base) when Format 3 > 50% width, 1 (Left + Right '+ Widget') when <= 50%,
     *   or -1 for non-MiSans / non-Format-3 (fall through to stock).
     */
    public static int resolveFormat3WidgetPhase(ClockStyle style, ClockViewRootState state) {
        if (style != ClockStyle.CENTER_VERTICAL_SINGLE_CLOCK || state == null) return -1;
        DigitalClockStyleConfig cfg = state.getProcessClockStyleConfig();
        if (cfg == null) cfg = state.getKeyguardClockStyleConfig();
        if (!isMiSansConfig(cfg)) return -1;
        return isFormat3Centered(cfg) ? 3 : 1;
    }

    /**
     * Hooked from KeyguardBigViewLayoutHandler.applyCenterVerticalLayout:
     *   Returns -1f for non-MiSans (stock path).
     *   For MiSans Format 3:
     *     1.0f = BigLayoutSpec (LEFT-aligned HH/MM + Top-Right Date + Right '+ Widget')
     *     0.0f = BaseLayoutSpec (CENTERED HH/MM + Top-Center Date)
     *     (0..1) = smooth native interpolateTo(Base, Big, blend) glide across ~49%..53% width!
     */
    public static float getFormat3BigBlend(RenderPipelineContext rpc) {
        if (rpc == null) return -1.0f;
        ClockViewRootState st = rpc.getToState();
        if (st == null) return -1.0f;
        DigitalClockStyleConfig cfg = st.getKeyguardClockStyleConfig();
        if (!isMiSansConfig(cfg)) return -1.0f;
        int w = getConfigWdth(cfg);
        if (st.isHandleDragging() || sDragActive) {
            if (w <= F3_LEFT_WDTH) return 1.0f;
            if (w >= F3_CENTER_WDTH) return 0.0f;
            return (float) (F3_CENTER_WDTH - w) / (float) (F3_CENTER_WDTH - F3_LEFT_WDTH);
        }
        return isFormat3Centered(cfg) ? 0.0f : 1.0f;
    }

    /**
     * Hooked from DigitalClockHandleLayoutMetrics.adaptDigitalClockLayoutType:
     *   Returns null for non-MiSans (stock path).
     *   For MiSans Format 3: sets digitalClockLayoutType = 1 (Centered) or 2 (Left/Big) + matching dragType.
     *   For MiSans Format 1: keeps digitalClockLayoutType = 0.
     */
    public static DigitalClockStyleConfig adaptMiSansLayoutType(DigitalClockStyleConfig cfg) {
        if (!isMiSansConfig(cfg)) return null;
        int st = cfg.getClockStyle();
        int layoutType;
        int dragType;
        if (st == STYLE_CENTER_VERT) {
            boolean centered = isFormat3Centered(cfg);
            layoutType = centered ? 1 : 2;
            dragType = centered ? 3 : 0;
        } else if (st == STYLE_CENTER_HORIZ) {
            layoutType = 0;
            dragType = cfg.getDragType();
        } else {
            return null;
        }
        DigitalClockStyleConfig out = DigitalClockStyleConfig.update$default(
                cfg,
                0, 0, 0, 0, null, null, 0, 0,
                0, 0, 0, 0, 0, false,
                0, 0, 0, 0,
                dragType,
                false, 0, 0, 0,
                layoutType,
                false,
                0x17bffff, // update only dragType (0x40000) & digitalClockLayoutType (0x800000)
                null);
        propagateConfigWdth(cfg, out);
        return out;
    }

    private static int viewWidth(View v) {
        if (v == null) return 0;
        int w = v.getMeasuredWidth();
        if (w <= 0) w = v.getWidth();
        return Math.max(0, w);
    }

    private static void positionRowHorizontal(View a, View b, int screenW, boolean centered, int minLeftPx) {
        if (a == null || b == null) return;
        ViewGroup.LayoutParams lpa = a.getLayoutParams();
        ViewGroup.LayoutParams lpb = b.getLayoutParams();
        if (!(lpa instanceof FrameLayout.LayoutParams) || !(lpb instanceof FrameLayout.LayoutParams)) return;
        FrameLayout.LayoutParams fa = (FrameLayout.LayoutParams) lpa;
        FrameLayout.LayoutParams fb = (FrameLayout.LayoutParams) lpb;
        int left = Math.min(fa.leftMargin, fb.leftMargin);
        int right = Math.max(fa.leftMargin + viewWidth(a), fb.leftMargin + viewWidth(b));
        int rowW = right - left;
        if (rowW <= 0) return;
        int targetLeft;
        if (centered) {
            targetLeft = Math.max(minLeftPx, (screenW - rowW) / 2);
        } else {
            // Left-aligned Format 3: preserve BigLayoutSpec left position, clamping to >= 2.5% left margin
            targetLeft = Math.max(minLeftPx, left);
            int maxLeft = Math.max(minLeftPx, screenW - minLeftPx - rowW);
            if (targetLeft > maxLeft) targetLeft = maxLeft;
        }
        int dx = targetLeft - left;
        if (dx == 0) return;
        fa.leftMargin += dx;
        fb.leftMargin += dx;
        a.setLayoutParams(fa);
        b.setLayoutParams(fb);
    }

    /**
     * Post-layout polish for Format 3 across Editor, Lockscreen (KEYGUARD_BIG), and AOD:
     *   - When centered (blend <= 0.01f, or AOD): dead-centers HH, MM, and Date cleanly inside 2.5% L/R margins.
     *   - When left-aligned (blend >= 0.99f): keeps BigLayoutSpec's Left clock + Top-Right Date intact,
     *     only enforcing >= 2.5% left margin so wide-ish left digits never clip!
     *   - During smooth glide (0.01 < blend < 0.99): leaves native interpolateTo() untouched!
     */
    public static void adjustVerticalClockInScene(ClockContainer container, RenderPipelineContext rpc, boolean isAod) {
        if (container == null || rpc == null) return;
        float blend = getFormat3BigBlend(rpc);
        if (blend < 0.0f) return;
        if (!isAod && blend > 0.01f && blend < 0.99f) return; // mid-glide: let interpolateTo shine!
        boolean centered = isAod || (blend <= 0.01f);
        try {
            Map<Scene, ClockViewEntry> map = container.getSceneViewMap();
            if (map == null) return;
            ClockViewEntry entry = map.get(isAod ? Scene.AOD : Scene.KEYGUARD_BIG);
            if (entry == null) return;
            SingleClockView sc = entry.getSingleClockView();
            if (sc == null) return;
            ClockTimeView ctv = sc.getClockTimeView();
            DateMessageView dmv = sc.getDateMessageView();
            Context ctx = (ctv != null) ? ctv.getContext() : ((dmv != null) ? dmv.getContext() : null);
            int screenW = (ctx != null) ? ctx.getResources().getDisplayMetrics().widthPixels : 1200;
            if (screenW <= 0) screenW = 1200;
            int minLeftPx = Math.round(screenW * MARGIN_LR_FRAC);

            if (ctv != null) {
                DigitalTimeContainer cH1 = ctv.getTimeHourFirstContainer();
                DigitalTimeContainer cH2 = ctv.getTimeHourSecondContainer();
                DigitalTimeContainer cM1 = ctv.getTimeMinutesFirstContainer();
                DigitalTimeContainer cM2 = ctv.getTimeMinutesSecondContainer();
                View h1 = (cH1 != null) ? cH1.getDigitalTimeView() : null;
                View h2 = (cH2 != null) ? cH2.getDigitalTimeView() : null;
                View m1 = (cM1 != null) ? cM1.getDigitalTimeView() : null;
                View m2 = (cM2 != null) ? cM2.getDigitalTimeView() : null;
                positionRowHorizontal(h1, h2, screenW, centered, minLeftPx);
                positionRowHorizontal(m1, m2, screenW, centered, minLeftPx);
            }

            if (centered && dmv != null) {
                View d = dmv.getDateTextView();
                View w = dmv.getWeekTextView();
                View e = dmv.getExtraMsgView();
                if (d != null && w != null
                        && d.getLayoutParams() instanceof FrameLayout.LayoutParams
                        && w.getLayoutParams() instanceof FrameLayout.LayoutParams) {
                    FrameLayout.LayoutParams fd = (FrameLayout.LayoutParams) d.getLayoutParams();
                    FrameLayout.LayoutParams fw = (FrameLayout.LayoutParams) w.getLayoutParams();
                    int ds = Math.max(fd.getMarginStart(), fd.leftMargin);
                    int ws = Math.max(fw.getMarginStart(), fw.leftMargin);
                    int dLeft = Math.min(ds, ws);
                    int dRight = Math.max(ds + viewWidth(d), ws + viewWidth(w));
                    int dw = dRight - dLeft;
                    if (dw > 0 && dw < screenW) {
                        int dx = (screenW - dw) / 2 - dLeft;
                        fd.setMarginStart(Math.max(0, ds + dx));
                        fd.leftMargin = Math.max(0, ds + dx);
                        fw.setMarginStart(Math.max(0, ws + dx));
                        fw.leftMargin = Math.max(0, ws + dx);
                        d.setLayoutParams(fd);
                        w.setLayoutParams(fw);
                    }
                }
                if (e != null && e.getLayoutParams() instanceof FrameLayout.LayoutParams) {
                    int ew = viewWidth(e);
                    if (ew > 0 && ew < screenW) {
                        FrameLayout.LayoutParams fe = (FrameLayout.LayoutParams) e.getLayoutParams();
                        int ex = (screenW - ew) / 2;
                        fe.setMarginStart(ex);
                        fe.leftMargin = ex;
                        e.setLayoutParams(fe);
                    }
                }
            }
        } catch (Throwable t) {
            Log.w(TAG, "adjustVerticalClockInScene err: " + t);
        }
    }

    // ---- Config & JSON persistence ----------------------------------------------------------

    public static int getConfigWdth(DigitalClockStyleConfig cfg) {
        if (cfg == null) return clampWdth(sActiveWdth);
        int v = cfg.miSansWdth;
        return v > 0 ? clampWdth(v) : currentWdth(null);
    }

    public static void bindConfigWdth(DigitalClockStyleConfig cfg, int wdth) {
        int clamped = clampWdth(wdth);
        if (cfg != null) {
            cfg.miSansWdth = clamped;
        }
        sActiveWdth = clamped;
    }

    public static void propagateConfigWdth(DigitalClockStyleConfig src, DigitalClockStyleConfig dst) {
        if (src == null || dst == null) return;
        dst.miSansWdth = src.miSansWdth;
    }

    public static boolean isSameWdth(DigitalClockStyleConfig a, DigitalClockStyleConfig b) {
        if (a == b) return true;
        if (a == null || b == null) return false;
        return getConfigWdth(a) == getConfigWdth(b);
    }

    public static void syncActiveFromConfig(DigitalClockStyleConfig cfg) {
        if (cfg == null) return;
        String fam = cfg.getTimeFamilyName();
        if (isMiSansFamily(fam) && cfg.miSansWdth > 0) {
            learnWdth(cfg.miSansWdth, null);
        }
    }

    public static boolean tryReadExtraField(String fieldName, JsonReader reader) {
        if (!"miSansWdth".equals(fieldName)) {
            return false;
        }
        try {
            int w = clampWdth(reader.nextInt());
            PENDING_PARSED_WDTH.set(Integer.valueOf(w));
        } catch (Throwable t) {
            try { reader.skipValue(); } catch (Throwable ignored) {}
        }
        return true;
    }

    public static void onConfigDeserialized(DigitalClockStyleConfig cfg) {
        Integer pending = PENDING_PARSED_WDTH.get();
        PENDING_PARSED_WDTH.remove();
        if (cfg == null) return;
        if (pending != null) {
            int w = clampWdth(pending.intValue());
            cfg.miSansWdth = w;
            if (isMiSansFamily(cfg.getTimeFamilyName())) learnWdth(w, null);
        } else {
            cfg.miSansWdth = 0;
        }
    }

    public static void writeWdthField(JsonWriter writer, DigitalClockStyleConfig cfg) {
        if (writer == null || cfg == null) return;
        try {
            if (isMiSansFamily(cfg.getTimeFamilyName())) {
                int w = getConfigWdth(cfg);
                writer.name("miSansWdth").value((long) w);
            }
        } catch (Throwable t) {
            Log.w(TAG, "writeWdthField err: " + t);
        }
    }

    // ---- Typeface building (3-axis wght + HGHT [1..1470] + wdth [10..100]) ------------------

    public static Typeface tryBuildMiSansTypeface(Context ctx, String familyName, int wght, int hght) {
        if (ctx == null || !isMiSansFamily(familyName)) {
            return null;
        }
        rememberCtx(ctx);
        int rawWdth = currentWdth(ctx);
        int fWdth = clampFontWdth(rawWdth);
        // Quantize wdth to step 2 for fluid 120 Hz dragging with low Typeface cache churn
        int qWdth = WDTH_MIN + (((fWdth - WDTH_MIN) + 1) & ~1);
        if (qWdth > WDTH_FONT_MAX) qWdth = WDTH_FONT_MAX;
        int qWght = Math.max(1, Math.min(1000, wght));
        int qHght = Math.max(1, Math.min(HGHT_FONT_MAX, hght));

        String assetPath = toAssetPath(familyName);
        sLastFamilyAsset = assetPath;
        String key = assetPath + "|" + qWght + "|" + qHght + "|" + qWdth;
        Typeface cached = TF_CACHE.get(key);
        if (cached != null) {
            return cached;
        }
        try {
            String fvs = "'wght' " + qWght + ", 'opsz' 1010, 'HGHT' " + qHght + ", 'wdth' " + qWdth;
            Typeface tf = new Typeface.Builder(ctx.getAssets(), assetPath)
                    .setWeight(qWght)
                    .setItalic(false)
                    .setFontVariationSettings(fvs)
                    .build();
            if (tf != null) {
                TF_CACHE.put(key, tf);
                return tf;
            }
        } catch (Throwable t) {
            Log.e(TAG, "tryBuildMiSansTypeface(" + key + ") failed", t);
        }
        return null;
    }

    public static boolean hasWdthChangedForView(ClockTimeView view, String familyName) {
        if (view == null || !isMiSansFamily(familyName)) {
            return false;
        }
        Integer prev = VIEW_APPLIED_WDTH.get(view);
        int cur = currentWdth(view.getContext());
        return prev == null || prev.intValue() != cur;
    }

    public static void recordAppliedWdthForView(ClockTimeView view, String familyName) {
        if (view == null) return;
        if (isMiSansFamily(familyName)) {
            VIEW_APPLIED_WDTH.put(view, Integer.valueOf(currentWdth(view.getContext())));
        } else {
            VIEW_APPLIED_WDTH.remove(view);
        }
    }

    // ---- Closed-form deterministic Paint.measureText row width predictor --------------------

    /**
     * Measures exact pixel width of sample string ("00", "0000", or "00:00") at textSize=100f
     * for a given (asset, wghtBucket, fontWdth, sample) and caches it forever -> O(1), ZERO tremor!
     */
    private static float measureUnitWidth100(Context ctx, String assetPath, int wght, int hght, int fontWdth, String sample) {
        int qWght = ((Math.max(1, Math.min(1000, wght)) + 50) / 100) * 100;
        if (qWght < 100) qWght = 100;
        int qH = (hght <= 150) ? 50 : Math.min(1200, ((hght + 100) / 200) * 200);
        int qWdth = WDTH_MIN + (((clampFontWdth(fontWdth) - WDTH_MIN) + 1) & ~1);
        if (qWdth > WDTH_FONT_MAX) qWdth = WDTH_FONT_MAX;
        String key = assetPath + "|" + qWght + "|" + qH + "|" + qWdth + "|" + sample;
        Float cached = UNIT_W_CACHE.get(key);
        if (cached != null) return cached.floatValue();

        Context c = (ctx != null) ? ctx : sAppCtx;
        if (c == null || assetPath == null) {
            float perDigit = 73.0f + ((float) (qWdth - WDTH_MIN) / 90.0f) * 35.7f;
            if ("00".equals(sample)) return 2.0f * perDigit;
            if ("00:00".equals(sample)) return 4.0f * perDigit + 39.7f;
            return 4.0f * perDigit;
        }
        try {
            Typeface tf = tryBuildMiSansTypefaceWithWdth(c, assetPath, qWght, qH, qWdth);
            Paint p = new Paint();
            if (tf != null) p.setTypeface(tf);
            p.setTextSize(100.0f);
            float w = p.measureText(sample);
            if (w > 10.0f) {
                UNIT_W_CACHE.put(key, Float.valueOf(w));
                return w;
            }
        } catch (Throwable ignored) {}
        float perDigit = 73.0f + ((float) (qWdth - WDTH_MIN) / 90.0f) * 35.7f;
        if ("00".equals(sample)) return 2.0f * perDigit;
        if ("00:00".equals(sample)) return 4.0f * perDigit + 39.7f;
        return 4.0f * perDigit;
    }

    private static Typeface tryBuildMiSansTypefaceWithWdth(Context ctx, String assetPath, int qWght, int qHght, int qWdth) {
        String key = assetPath + "|" + qWght + "|" + qHght + "|" + qWdth;
        Typeface cached = TF_CACHE.get(key);
        if (cached != null) return cached;
        try {
            String fvs = "'wght' " + qWght + ", 'opsz' 1010, 'HGHT' " + qHght + ", 'wdth' " + qWdth;
            Typeface tf = new Typeface.Builder(ctx.getAssets(), assetPath)
                    .setWeight(qWght)
                    .setItalic(false)
                    .setFontVariationSettings(fvs)
                    .build();
            if (tf != null) TF_CACHE.put(key, tf);
            return tf;
        } catch (Throwable ignored) {
            return null;
        }
    }

    private static float predictRowWidthPx(
            Context ctx, String assetPath, int style, int wght, int hght, int wdth, boolean showColon, float origTextSize) {
        String sample;
        float gapPx;
        float scaledTs;
        float avgDigitFactor = 1.0f;
        if (style == STYLE_CENTER_VERT) {
            sample = "00";
            gapPx = 10.0f;
            scaledTs = origTextSize * format3TextSizeScaleForWdth(wdth);
        } else {
            sample = showColon ? "00:00" : "0000";
            // Calibrated to +/-4..20px against 8 live ColorOS ClockTimeView measurements (h=50 & h=1175, colon 0/1)
            float hT = Math.max(0.0f, Math.min(1.0f, (float) (hght - 50) / 1125.0f));
            gapPx = (showColon ? -226.0f : -166.0f) + 230.0f * hT;
            avgDigitFactor = 1.0f;
            scaledTs = origTextSize * format1TextSizeScaleForHeight(hght);
        }
        float unit100 = measureUnitWidth100(ctx, assetPath, wght, hght, clampFontWdth(wdth), sample);
        return (unit100 * avgDigitFactor * (scaledTs / 100.0f)) + gapPx;
    }

    /** Monotonically solves the exact wdth in [WDTH_MIN .. maxWdth] whose predicted row width matches targetRowW <= budgetPx. */
    private static int solveWdthForTargetWidth(
            Context ctx, String assetPath, int style, int wght, int hght, boolean showColon,
            float origTextSize, float targetRowW, float budgetPx) {
        float clampedTarget = Math.min(targetRowW, budgetPx);
        int maxW = (style == STYLE_CENTER_VERT) ? WDTH_MAX : WDTH_FONT_MAX;
        int bestW = WDTH_MIN;
        float bestDiff = Float.MAX_VALUE;
        for (int w = WDTH_MIN; w <= maxW; w += 2) {
            float pw = predictRowWidthPx(ctx, assetPath, style, wght, hght, w, showColon, origTextSize);
            if (pw > budgetPx + 0.5f) {
                break;
            }
            float diff = Math.abs(pw - clampedTarget);
            if (diff <= bestDiff) {
                bestDiff = diff;
                bestW = w;
            }
        }
        return bestW;
    }

    // ---- Drag lifecycle & bounds (Sections 2, 3, 4A & 4B) -----------------------------------

    public static void onHandleDragStateChanged(boolean dragging, DigitalClockStyleConfig cfg) {
        if (cfg == null) return;
        if (dragging) {
            sDragStartWdth = getConfigWdth(cfg);
            sDragStartStyle = cfg.getClockStyle();
            sDragStartHeight = cfg.getPortTimeFontHeight();
            sDragStartColon = cfg.getShowColon();
            sCurShowColon = sDragStartColon;
            sCurF3Centered = (sDragStartWdth >= F3_MID_WDTH);
            sF3StateInit = true;
            sDragFirstFrame = true;
            sLastDragDeltaX = 0.0f;
            sDragDeltaXOffset = 0.0f;
            sDragOrigTextSize = 0.0f;
            sDragStartRowW = 0.0f;
            sDragStartSingleRowH = 0.0f;
            sDragClockTopPx = sObservedClockTopPx;
            sActiveWdth = sDragStartWdth;
            sDragActive = true;
            Log.i(TAG, "dragStart: fam=" + cfg.getTimeFamilyName()
                    + " style=" + sDragStartStyle + " h=" + sDragStartHeight
                    + " wdth=" + sDragStartWdth + " colon=" + sDragStartColon
                    + " f3Center=" + sCurF3Centered);
        } else {
            int curW = getConfigWdth(cfg);
            sDragActive = false;
            learnWdth(curW, null);
            Log.i(TAG, "dragEnd: fam=" + cfg.getTimeFamilyName()
                    + " style=" + cfg.getClockStyle() + " h=" + cfg.getPortTimeFontHeight()
                    + " wdth=" + curW + " colon=" + cfg.getShowColon()
                    + " f3Center=" + isFormat3Centered(cfg));
        }
    }

    public static DigitalClockHandleLayoutMetrics.DragXMetrics adjustDragXMetrics(
            ClockViewRootState state,
            Context ctx,
            MyEditBoxView editBox,
            SingleClockView singleClock,
            DigitalClockHandleLayoutMetrics.DragXMetrics orig) {
        if (state == null || ctx == null || orig == null) return orig;
        DigitalClockStyleConfig cfg = state.getKeyguardClockStyleConfig();
        if (cfg == null || !isMiSansFamily(cfg.getTimeFamilyName())) {
            return orig;
        }
        rememberCtx(ctx);
        int curWdth = getConfigWdth(cfg);
        sActiveWdth = curWdth;
        float anchorX = orig.getDragAnchorX();
        if (anchorX <= 1.0f && editBox != null && editBox.getRight() > 0) {
            anchorX = (float) editBox.getRight();
        }
        int screenW = ctx.getResources().getDisplayMetrics().widthPixels;
        if (screenW <= 0) screenW = 1200;

        // Wide, unobstructed horizontal drag travel so neither Format 1 nor Format 3 hits an artificial wall!
        boolean isVert = (cfg.getClockStyle() == STYLE_CENTER_VERT);
        float minDragX = screenW * (isVert ? 0.36f : 0.54f);
        float maxDragX = screenW * (1.0f - MARGIN_LR_FRAC); // exact 97.5% (2.5% right margin!)
        if (anchorX < minDragX) minDragX = anchorX;
        if (anchorX > maxDragX) maxDragX = anchorX;
        return new DigitalClockHandleLayoutMetrics.DragXMetrics(anchorX, minDragX, maxDragX, 4.0f);
    }

    public static DigitalClockHandleLayoutMetrics.DragYMetrics adjustDragYMetrics(
            ClockViewRootState state,
            Context ctx,
            SingleClockView singleClock,
            DigitalClockHandleLayoutMetrics.DragYMetrics orig) {
        if (state == null || ctx == null || orig == null) return orig;
        DigitalClockStyleConfig cfg = state.getKeyguardClockStyleConfig();
        if (cfg == null || !isMiSansFamily(cfg.getTimeFamilyName())) {
            return orig;
        }
        ClockStyle style = state.getKeyguardClockStyle();
        if (style != ClockStyle.CENTER_HORIZONTAL_SINGLE_CLOCK
                && style != ClockStyle.CENTER_VERTICAL_SINGLE_CLOCK) {
            return orig;
        }
        rememberCtx(ctx);
        int screenH = ctx.getResources().getDisplayMetrics().heightPixels;
        if (screenH <= 0) screenH = 2670;
        // Exact 2.5% above Flashlight & Camera shortcut circles (~2440 - 67 = 2371 px = 88.8% of 2670 px)
        float targetMaxY = screenH * MAX_BOTTOM_FRAC;
        float newMaxY = Math.max(orig.getMaxDragY(), targetMaxY);
        float newMinY = Math.min(orig.getMinDragY(), screenH * 0.22f);
        return new DigitalClockHandleLayoutMetrics.DragYMetrics(
                orig.getInitDragY(),
                orig.getDragAnchorY(),
                newMinY,
                newMaxY,
                orig.getTextSize(),
                orig.getLayoutChangeStartHeight(),
                orig.getLayoutChangeEndHeight());
    }

    public static float filterHandleDragX(DigitalClockStyleConfig cfg, float origHandleDragX) {
        if (isMiSansConfig(cfg)) {
            return 0.0f;
        }
        return origHandleDragX;
    }

    /**
     * Closed-form 2D (width, height) drag solver — ZERO sSettle freeze, ZERO layout-feedback tremor!
     *   - Format 1 (style=0): 1:1 horizontal stretch (2.5% L/R) + auto-colon (hysteresis) + super-lonjong
     *     vertical stretch strictly in Mode 1 down to 2.5% above Flashlight & Camera!
     *   - Format 3 (style=7): 1:1 horizontal stretch (41%..95%, 2.5% L/R) + auto-LEFT snap (<= ~49% with
     *     Date top-right & '+ Widget' on right) <-> CENTERED (> ~52%) + vertical down to 2.5% above shortcuts!
     */
    public static DigitalClockStyleConfig processHandleDrag(
            ClockViewRootState state,
            ClockViewRootIntent.HostHandleDragged intent,
            DigitalClockStyleConfig curCfg,
            int computedFontHeight,
            boolean origShowColon,
            Context ctx) {
        if (state == null || intent == null || curCfg == null || !isMiSansFamily(curCfg.getTimeFamilyName())) {
            return null;
        }
        int curStyle = curCfg.getClockStyle();
        if (curStyle != STYLE_CENTER_HORIZ && curStyle != STYLE_CENTER_VERT) {
            return null;
        }
        rememberCtx(ctx);
        Context c = (ctx != null) ? ctx : sAppCtx;
        int screenW = (c != null) ? c.getResources().getDisplayMetrics().widthPixels : 1200;
        int screenH = (c != null) ? c.getResources().getDisplayMetrics().heightPixels : 2670;
        if (screenW <= 0) screenW = 1200;
        if (screenH <= 0) screenH = 2670;

        String assetPath = toAssetPath(curCfg.getTimeFamilyName());
        sLastFamilyAsset = assetPath;
        int wght = curCfg.getTimeFontWeight();
        if (wght <= 0) wght = 700;

        float rawDeltaX = intent.getDeltaX();
        float deltaY = intent.getDeltaY();

        if (sDragFirstFrame) {
            sDragFirstFrame = false;
            sDragDeltaXOffset = rawDeltaX;
            sLastDragDeltaX = rawDeltaX;
            sDragStartStyle = curStyle;
            sDragOrigTextSize = baseTextSizePx(c, curStyle);
            // Freeze starting row width & single-row visual height from closed-form model (ZERO layout oscillation!)
            sDragStartRowW = predictRowWidthPx(
                    c, assetPath, curStyle, wght, sDragStartHeight, sDragStartWdth, sDragStartColon, sDragOrigTextSize);
            float startScale = (curStyle == STYLE_CENTER_VERT)
                    ? format3TextSizeScaleForWdth(sDragStartWdth)
                    : format1TextSizeScaleForHeight(sDragStartHeight);
            sDragStartSingleRowH = (sDragOrigTextSize * startScale) * heightFactor(sDragStartHeight);
            if (sDragClockTopPx < 100.0f || sDragClockTopPx > screenH * 0.45f) {
                sDragClockTopPx = (curStyle == STYLE_CENTER_VERT) ? (screenH * 0.145f) : (screenH * 0.165f);
            }
        } else if (Math.abs(rawDeltaX - sLastDragDeltaX) > 260.0f) {
            // Re-anchor only if host layout switch causes an instantaneous jump > 260 px in a single frame
            sDragDeltaXOffset = rawDeltaX - (sLastDragDeltaX - sDragDeltaXOffset);
        }
        sLastDragDeltaX = rawDeltaX;
        float effDeltaX = rawDeltaX - sDragDeltaXOffset;

        float maxRowBudget = screenW * MAX_WIDTH_FRAC;    // exact 95.0% (2.5% L/R margins!)
        float maxBottomY = screenH * MAX_BOTTOM_FRAC;     // exact 2.5% above Flashlight & Camera!
        float origTs = (sDragOrigTextSize > 50.0f) ? sDragOrigTextSize : baseTextSizePx(c, curStyle);

        int newWdth;
        int targetHeight;
        boolean targetColon;
        int targetLayoutType;
        int targetDragType;

        if (curStyle == STYLE_CENTER_HORIZ) {
            // ---- FORMAT 1 (Sections 4A & 4B): strictly stays in Mode 1, super-lonjong + auto-colon ----
            // 1. Vertical height: divide by ~0.753 preview-card scale (x1.33) so bottom handle tracks finger 1:1
            //    all the way down to exact 2.5% above Flashlight & Camera shortcuts (h up to 1470)!
            float maxAvailH = Math.max(260.0f, maxBottomY - sDragClockTopPx);
            float minAvailH = origTs * heightFactor(ONE_ROW_MIN_H);
            float desiredH = Math.max(minAvailH, Math.min(maxAvailH, sDragStartSingleRowH + deltaY * 1.33f));
            // Solve h in [ONE_ROW_MIN_H .. ONE_ROW_MAX_H] such that origTs * f1Scale(h) * heightFactor(h) == desiredH
            float hFloat = ((desiredH / origTs) - H_BASE) / H_SLOPE;
            if (hFloat > 1200.0f) {
                int lo = 1200, hi = ONE_ROW_MAX_H;
                while (lo < hi) {
                    int mid = (lo + hi + 1) >>> 1;
                    float mh = origTs * format1TextSizeScaleForHeight(mid) * heightFactor(mid);
                    if (mh <= desiredH) lo = mid;
                    else hi = mid - 1;
                }
                targetHeight = lo;
            } else {
                targetHeight = Math.max(ONE_ROW_MIN_H, Math.min(ONE_ROW_MAX_H, Math.round(hFloat)));
            }

            // 2. Horizontal stretch (2.2x symmetric preview-compensated slope -> effortless 70%..95% sweep!)
            float minNoColonW = predictRowWidthPx(c, assetPath, STYLE_CENTER_HORIZ, wght, targetHeight, WDTH_MIN, false, origTs);
            float minColonW = predictRowWidthPx(c, assetPath, STYLE_CENTER_HORIZ, wght, targetHeight, WDTH_MIN, true, origTs);
            float targetRowW = Math.max(minNoColonW, Math.min(maxRowBudget, sDragStartRowW + 2.20f * effDeltaX));

            // 3. Auto-colon (Section 4A): show ':' automatically when widened/uncrowded, hide when tightly condensed!
            boolean canFitColon = (minColonW <= maxRowBudget - 4.0f);
            float colonOnThresh = Math.min(maxRowBudget - 18.0f, minColonW + 12.0f);
            float colonOffThresh = Math.max(minNoColonW + 10.0f, minColonW - 14.0f);
            if (!canFitColon) {
                sCurShowColon = false;
            } else if (!sCurShowColon && targetRowW >= colonOnThresh) {
                sCurShowColon = true;
            } else if (sCurShowColon && targetRowW <= colonOffThresh) {
                sCurShowColon = false;
            }
            targetColon = sCurShowColon;

            // 4. Closed-form wdth solve strictly <= 95% screen width!
            newWdth = solveWdthForTargetWidth(
                    c, assetPath, STYLE_CENTER_HORIZ, wght, targetHeight, targetColon, origTs, targetRowW, maxRowBudget);
            targetLayoutType = 0;
            targetDragType = curCfg.getDragType();
        } else {
            // ---- FORMAT 3 (Sections 2 & 3): fluid 41%..95% width + auto-LEFT snap <= 50% + 2.5% bottom ----
            // 1. Horizontal target width (1.20x slope maps full 41%..95% smoothly in one effortless drag!)
            float minRowW = predictRowWidthPx(c, assetPath, STYLE_CENTER_VERT, wght, 200, WDTH_MIN, false, origTs);
            float targetRowW = Math.max(minRowW, Math.min(maxRowBudget, sDragStartRowW + 1.20f * effDeltaX));
            newWdth = solveWdthForTargetWidth(
                    c, assetPath, STYLE_CENTER_VERT, wght, 200, false, origTs, targetRowW, maxRowBudget);

            // 2. Auto-snap LEFT (<= ~49% width, wdth <= 44) <-> CENTERED (> ~51.5% width, wdth >= 52)
            if (!sF3StateInit) {
                sCurF3Centered = (newWdth >= F3_MID_WDTH);
                sF3StateInit = true;
            } else if (!sCurF3Centered && newWdth >= 52) {
                sCurF3Centered = true;
            } else if (sCurF3Centered && newWdth <= 44) {
                sCurF3Centered = false;
            }

            // 3. Vertical stretch: 2 rows down to exact 2.5% above Flashlight & Camera, compensating textSizeScale!
            float rowGapPx = 28.0f;
            float topRef = sCurF3Centered ? (screenH * 0.160f) : (screenH * 0.115f);
            float maxTotal2RowH = Math.max(400.0f, maxBottomY - topRef - rowGapPx);
            float desiredSingleRowH = sDragStartSingleRowH + (deltaY * 0.5f);
            float newTs = origTs * format3TextSizeScaleForWdth(newWdth);
            float minSingleRowH = newTs * heightFactor(TWO_ROW_MIN_H);
            float maxSingleRowH = Math.min(maxTotal2RowH * 0.5f, newTs * heightFactor(TWO_ROW_MAX_H));
            if (maxSingleRowH < minSingleRowH) maxSingleRowH = minSingleRowH;
            desiredSingleRowH = Math.max(minSingleRowH, Math.min(maxSingleRowH, desiredSingleRowH));

            float hFloat = ((desiredSingleRowH / newTs) - H_BASE) / H_SLOPE;
            targetHeight = Math.max(TWO_ROW_MIN_H, Math.min(TWO_ROW_MAX_H, Math.round(hFloat)));

            targetColon = false;
            targetLayoutType = sCurF3Centered ? 1 : 2;   // 1 = Centered Base, 2 = Left Big + Right Widget!
            targetDragType = sCurF3Centered ? 3 : 0;     // 3 = Centered, 0 = Left Clock + Right '+ Widget'!
        }

        // Update clockStyle(0x1), portTimeFontHeight(0x100), landTimeFontHeight(0x200),
        // showColon(0x2000), dragType(0x40000), digitalClockLayoutType(0x800000) -> mask = 0x17bdcfe
        DigitalClockStyleConfig updated = DigitalClockStyleConfig.update$default(
                curCfg,
                curStyle,
                0, 0, 0, null, null, 0, 0,
                targetHeight,
                curCfg.getLandTimeFontHeight(),
                0, 0, 0,
                targetColon,
                0, 0, 0, 0,
                targetDragType,
                false, 0, 0, 0,
                targetLayoutType,
                false,
                0x17bdcfe,
                null);
        bindConfigWdth(updated, newWdth);

        if (Math.abs(newWdth - sLastLoggedWdth) >= 4
                || curStyle != sLastLoggedStyle
                || Math.abs(targetHeight - sLastLoggedH) >= 40
                || targetColon != sLastLoggedColon) {
            sLastLoggedWdth = newWdth;
            sLastLoggedStyle = curStyle;
            sLastLoggedH = targetHeight;
            sLastLoggedColon = targetColon;
            Log.i(TAG, "drag: st=" + curStyle + " effDx=" + Math.round(effDeltaX)
                    + " dy=" + Math.round(deltaY) + " -> h=" + targetHeight
                    + " wdth=" + newWdth + " colon=" + targetColon
                    + " f3C=" + sCurF3Centered + " lt=" + targetLayoutType + " dt=" + targetDragType);
        }
        return updated;
    }

    // ---- Cross-process Settings bridge (Editor <-> SystemUI <-> Launcher) -------------------

    private static void rememberCtx(Context ctx) {
        if (ctx == null || sAppCtx != null) return;
        Context app = ctx.getApplicationContext();
        sAppCtx = (app != null) ? app : ctx;
    }

    public static int currentWdth(Context ctx) {
        if (sWdthKnown) return clampWdth(sActiveWdth);
        Context c = (ctx != null) ? ctx : sAppCtx;
        if (c != null) {
            try {
                int v = Settings.System.getInt(c.getContentResolver(), SETTINGS_KEY, 0);
                if (v > 0) {
                    sActiveWdth = clampWdth(v);
                    sPublishedWdth = sActiveWdth;
                    return sActiveWdth;
                }
            } catch (Throwable ignored) {}
        }
        return clampWdth(sActiveWdth);
    }

    private static void learnWdth(int w, Context ctx) {
        int c = clampWdth(w);
        boolean changed = !sWdthKnown || c != sActiveWdth;
        sActiveWdth = c;
        sWdthKnown = true;
        if (changed) Log.i(TAG, "wdth known=" + c);
        if (c != sPublishedWdth && !sPublishDisabled && isPublisherProcess()) {
            synchronized (PUBLISH) {
                if (sMain == null) sMain = new Handler(Looper.getMainLooper());
            }
            sMain.removeCallbacks(PUBLISH);
            sMain.postDelayed(PUBLISH, 1500L);
        }
    }

    private static boolean isPublisherProcess() {
        if (sPublisher < 0) {
            String pn = null;
            try { pn = android.app.Application.getProcessName(); } catch (Throwable t) {}
            sPublisher = "com.android.systemui".equals(pn) ? 1 : 0;
        }
        return sPublisher == 1;
    }

    private static void publishNow() {
        Context c = sAppCtx;
        int w = clampWdth(sActiveWdth);
        if (c == null || sPublishDisabled || w == sPublishedWdth) return;
        try {
            if (Settings.System.getInt(c.getContentResolver(), SETTINGS_KEY, 0) != w) {
                Settings.System.putInt(c.getContentResolver(), SETTINGS_KEY, w);
                Log.i(TAG, "published wdth=" + w + " via " + c.getPackageName());
            }
            sPublishedWdth = w;
        } catch (Throwable t) {
            sPublishDisabled = true;
            Log.i(TAG, "publish disabled in " + c.getPackageName() + ": " + t.getClass().getSimpleName());
        }
    }

    /** Diagnostics + clockTop calibration from ClockTimeView.onLayout (never fed back into drag clamp!). */
    public static void onClockTimeLayout(ClockTimeView v, String familyName) {
        if (v == null || !isMiSansFamily(familyName) || !v.isShown()) return;
        try {
            float rowW = 0f;
            float minTop = Float.MAX_VALUE;
            float maxBot = 0f;
            DigitalTimeContainer[] digits = new DigitalTimeContainer[] {
                    v.getTimeHourFirstContainer(), v.getTimeHourSecondContainer(),
                    v.getTimeSymbolContainer(),
                    v.getTimeMinutesFirstContainer(), v.getTimeMinutesSecondContainer() };
            HashMap<Integer, float[]> rows = new HashMap<Integer, float[]>();
            for (DigitalTimeContainer c : digits) {
                if (c == null || c.getVisibility() != View.VISIBLE) continue;
                View dv = c.getDigitalTimeView();
                if (dv == null) dv = c;
                if (dv.getVisibility() != View.VISIBLE || dv.getWidth() <= 0) continue;
                float ox = (dv == c) ? 0f : (c.getLeft() + c.getTranslationX());
                float oy = (dv == c) ? 0f : (c.getTop() + c.getTranslationY());
                float l = ox + dv.getLeft() + dv.getTranslationX();
                float r = l + dv.getWidth();
                float t = oy + dv.getTop() + dv.getTranslationY();
                float b = t + dv.getHeight();
                if (t < minTop) minTop = t;
                if (b > maxBot) maxBot = b;
                int key = Math.round(t / 40f);
                float[] lr = rows.get(key);
                if (lr == null) { lr = new float[] { l, r }; rows.put(key, lr); }
                else { lr[0] = Math.min(lr[0], l); lr[1] = Math.max(lr[1], r); }
            }
            for (float[] lr : rows.values()) rowW = Math.max(rowW, lr[1] - lr[0]);
            if (rowW <= 0f) return;

            View root = v;
            float accTop = 0f;
            for (android.view.ViewParent pp = v.getParent(); pp instanceof View; pp = ((View) pp).getParent()) {
                accTop += root.getTop() + root.getTranslationY();
                root = (View) pp;
                if (pp.getClass().getName().endsWith("ClockViewRoot")) break;
            }
            float rootW = root.getWidth();
            int dispW = v.getResources().getDisplayMetrics().widthPixels;
            if (rootW < 0.5f * dispW) return; // skip thumbnail cards
            float absTop = (minTop < Float.MAX_VALUE) ? (accTop + minTop) : accTop;
            float absBot = accTop + maxBot;
            if (!sDragActive && absTop > 80f && absTop < 1100f) {
                sObservedClockTopPx = absTop;
            }
            int wd = currentWdth(v.getContext());
            boolean changed = Math.abs(rowW - sObservedRowW) >= 4f || wd != sObservedWdth || rows.size() != sObservedRows;
            sObservedRowW = rowW;
            sObservedRootW = rootW;
            sObservedWdth = wd;
            sObservedRows = rows.size();
            if (changed && sDragActive) {
                Log.i(TAG, "layout: rowW=" + Math.round(rowW) + "/" + Math.round(rootW)
                        + " (" + String.format(Locale.US, "%.3f", rowW / rootW) + ")"
                        + " y=[" + Math.round(absTop) + ".." + Math.round(absBot) + "]"
                        + " wdth=" + wd + " rows=" + rows.size());
            }
        } catch (Throwable t) {
            Log.w(TAG, "onClockTimeLayout err: " + t);
        }
    }

    public static boolean useRealEditBoxWidth(DigitalClockStyleConfig cfg) {
        return isMiSansConfig(cfg);
    }
}
"""

KERNING_HELPER_JAVA = r"""package com.oplus.keyguard.clock.digital.ui.view;

import android.animation.Animator;
import android.animation.AnimatorListenerAdapter;
import android.animation.ValueAnimator;
import android.content.Context;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.Rect;
import android.graphics.RectF;
import android.graphics.Region;
import android.graphics.Typeface;
import android.os.PowerManager;
import android.os.SystemClock;
import android.text.Layout;
import android.util.Log;
import android.util.LruCache;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewParent;
import android.view.animation.PathInterpolator;
import android.widget.FrameLayout;
import android.widget.TextView;
import com.oplus.keyguard.clock.digital.domain.state.ClockViewRootState;
import com.oplus.keyguard.clock.digital.domain.state.SingleClockViewState;
import com.oplus.keyguard.clock.digital.ui.pipeline.RenderPipelineContext;
import java.util.Locale;
import java.util.WeakHashMap;

public final class MiSansColonOneKerningHelper {
    private static final String TAG = "MiSansColonOneKerning";
    private static final String MISANS_MARKER = "MiSans";
    private static final long ANIM_DURATION_MS = 360L;
    private static final long ROLLOVER_WINDOW_MS = 160L;
    private static final PathInterpolator EASE_OUT = new PathInterpolator(0.22f, 1.0f, 0.36f, 1.0f);
    private static final int[] ZERO_DX = new int[5];

    private static final WeakHashMap<ClockTimeView, AnimState> STATES =
            new WeakHashMap<ClockTimeView, AnimState>();
    private static final LruCache<String, float[]> GLYPH_METRICS_CACHE =
            new LruCache<String, float[]>(128);

    private static final class AnimState {
        ValueAnimator animator;
        final int[] appliedDx = new int[5];
        final int[] targetDx = new int[5];
        final float[] curTx = new float[5];
        final float[] startTx = new float[5];
        final int[] prevLayoutLeft = new int[5];
        boolean hasPrevLayoutLeft;
        String lastMinuteTens;
        long lastRolloverMs;
        int freezeCount;
        float lastLoggedShift = -999f;
    }

    private MiSansColonOneKerningHelper() {}

    private static boolean isMiSansFamily(String familyName) {
        return familyName != null && familyName.contains(MISANS_MARKER);
    }

    private static int findContainerIndex(ClockTimeView ctv, DigitalTimeContainer c) {
        if (c == ctv.getTimeHourFirstContainer()) return 0;
        if (c == ctv.getTimeHourSecondContainer()) return 1;
        if (c == ctv.getTimeSymbolContainer()) return 2;
        if (c == ctv.getTimeMinutesFirstContainer()) return 3;
        if (c == ctv.getTimeMinutesSecondContainer()) return 4;
        return -1;
    }

    /**
     * Hooked immediately after super.onLayout() in DigitalTimeContainer.onLayout():
     *   - super.onLayout() just placed DigitalTimeView at its exact stock un-kerned left.
     *   - Reset appliedDx[idx] = 0 and IMMEDIATELY re-apply targetDx[idx] via
     *     DigitalTimeView.offsetLeftAndRight() BEFORE frame 0 can ever draw (even while
     *     frozen during a scene transition or during OplusLauncher SurfaceSyncGroup reparent!).
     */
    public static void onContainerLayout(DigitalTimeContainer container) {
        if (container == null) return;
        DigitalTimeView dtv = container.getDigitalTimeView();
        if (dtv == null) return;
        ViewParent pp = container.getParent();
        if (!(pp instanceof ClockTimeView)) return;
        ClockTimeView ctv = (ClockTimeView) pp;
        int idx = findContainerIndex(ctv, container);
        if (idx < 0) return;

        AnimState st = STATES.get(ctv);
        if (!isMiSansFamily(ctv.getConfigFamilyName())) {
            if (st != null) {
                st.appliedDx[idx] = 0;
                st.targetDx[idx] = 0;
            }
            return;
        }
        if (st == null) {
            st = new AnimState();
            STATES.put(ctv, st);
        }
        st.appliedDx[idx] = 0;
        int dx = st.targetDx[idx];
        if (dx != 0) {
            dtv.offsetLeftAndRight(dx);
            st.appliedDx[idx] = dx;
        }
    }

    public static void onImmediateUpdate(ClockTimeView ctv) {
        if (ctv == null) return;
        if (!isMiSansFamily(ctv.getConfigFamilyName())) {
            applyInternal(ctv, false, false, false, false, true, false);
            return;
        }
        boolean canAnim = ctv.isAttachedToWindow() && ctv.isShown()
                && ctv.getWidth() > 0 && isScreenInteractive(ctv);
        applyInternal(ctv, canAnim, false, false, false, false, false);
    }

    public static void onLayout(ClockTimeView ctv) {
        if (ctv == null) return;
        if (!isMiSansFamily(ctv.getConfigFamilyName()) && !STATES.containsKey(ctv)) {
            return;
        }
        applyInternal(ctv, false, false, false, true, false, false);
    }

    public static void onGeometryChanged(ClockTimeView ctv) {
        if (ctv == null) return;
        applyInternal(ctv, false, false, true, false, false, false);
    }

    public static void onAnimatedTimeChange(ClockTimeView ctv) {
        if (ctv == null) return;
        boolean canAnim = ctv.isAttachedToWindow() && ctv.isShown()
                && ctv.getWidth() > 0 && isScreenInteractive(ctv);
        applyInternal(ctv, canAnim, true, false, false, false, false);
    }

    public static void onRefreshTimeText(
            ClockTimeView ctv,
            RenderPipelineContext ctx,
            SingleClockViewState oldState,
            SingleClockViewState newState) {
        if (ctv == null) return;
        boolean isOneShot = false;
        if (ctx != null) {
            ClockViewRootState toState = ctx.getToState();
            if (toState != null) {
                isOneShot = toState.isOneShotAnim();
            }
        }
        boolean timeChanged = oldState != null && newState != null
                && oldState.getTime() != newState.getTime();
        boolean canAnim = !isOneShot && ctv.isAttachedToWindow() && ctv.isShown()
                && ctv.getWidth() > 0 && isScreenInteractive(ctv);
        applyInternal(ctv, canAnim, timeChanged, false, false, false, false);
    }

    /**
     * Preserve STATES entry across transient detach/re-attach (OplusLauncher SurfaceSyncGroup
     * reparenting removes and immediately re-adds the SAME ClockViewRoot!) so appliedDx and
     * targetDx are never lost or double-applied. WeakHashMap reclaims destroyed views automatically.
     */
    public static void onDetached(ClockTimeView ctv) {
        if (ctv == null) return;
        AnimState st = STATES.get(ctv);
        if (st != null) {
            if (st.animator != null) {
                st.animator.cancel();
                st.animator = null;
            }
            clearContainerTx(getContainers(ctv), st);
        }
    }

    /**
     * Hooked from DigitalClockLayoutTransitionAssembler.layoutElementState(View, String):
     *   - Resting kerning is baked directly into DigitalTimeView.left via offsetLeftAndRight()
     *     while DigitalTimeContainer.translationX stays 0.0f at rest and across ALL scene
     *     transitions! Both layoutElementState() AND LauncherLayoutTransitionProfile:L4199
     *     read the exact kerned dtv.getLeft() natively -> 0.0px container-tx mismatch!
     *   - Returns (postLeft - preLeft) + container.getTranslationX() (0.0f when already laid out).
     */
    public static float syncForSnapshotAndGetOffsetX(View v) {
        if (!(v instanceof DigitalTimeView)) return 0f;
        DigitalTimeView dtv = (DigitalTimeView) v;
        ViewParent p = dtv.getParent();
        if (!(p instanceof DigitalTimeContainer)) return 0f;
        DigitalTimeContainer container = (DigitalTimeContainer) p;
        ViewParent pp = container.getParent();
        if (pp instanceof ClockTimeView) {
            ClockTimeView ctv = (ClockTimeView) pp;
            AnimState st = STATES.get(ctv);
            boolean frozen = (st != null && st.freezeCount > 0);
            int preLeft = dtv.getLeft();
            if (!frozen) {
                if (isMiSansFamily(ctv.getConfigFamilyName())) {
                    applyInternal(ctv, false, false, false, true, false, true);
                } else if (st != null) {
                    applyInternal(ctv, false, false, false, false, true, true);
                }
            }
            int postLeft = dtv.getLeft();
            float tx = container.getTranslationX();
            int delta = postLeft - preLeft;
            if (container == ctv.getTimeMinutesFirstContainer()) {
                AnimState stAfter = STATES.get(ctv);
                int dxM1 = (stAfter != null) ? stAfter.appliedDx[3] : 0;
                if (dxM1 != 0 || delta != 0 || Math.abs(tx) > 0.1f) {
                    Log.i(TAG, String.format(Locale.US,
                            "snapM1: dx=%d delta=%d tx=%.1f frozen=%b ctv=%x",
                            dxM1, delta, tx, frozen, System.identityHashCode(ctv)));
                }
            }
            return (float) delta + tx;
        }
        return container.getTranslationX();
    }

    public static void onTransitionStart(SingleClockView from, SingleClockView to) {
        ClockTimeView cFrom = (from != null) ? from.getClockTimeView() : null;
        ClockTimeView cTo = (to != null) ? to.getClockTimeView() : null;
        Log.i(TAG, String.format(Locale.US, "txStart: from=%x to=%x",
                System.identityHashCode(cFrom), System.identityHashCode(cTo)));
        bumpFreeze(cFrom, 1, true);
        if (cTo != null && cTo != cFrom) {
            bumpFreeze(cTo, 1, true);
        }
    }

    public static void onTransitionEnd(SingleClockView from, SingleClockView to) {
        ClockTimeView cFrom = (from != null) ? from.getClockTimeView() : null;
        ClockTimeView cTo = (to != null) ? to.getClockTimeView() : null;
        Log.i(TAG, String.format(Locale.US, "txEnd: from=%x to=%x",
                System.identityHashCode(cFrom), System.identityHashCode(cTo)));
        bumpFreeze(cFrom, -1, true);
        if (cTo != null && cTo != cFrom) {
            bumpFreeze(cTo, -1, true);
        }
    }

    public static void onTransitionCancel(SingleClockView from, SingleClockView to, boolean stillActive) {
        ClockTimeView cFrom = (from != null) ? from.getClockTimeView() : null;
        ClockTimeView cTo = (to != null) ? to.getClockTimeView() : null;
        Log.i(TAG, String.format(Locale.US, "txCancel: from=%x to=%x active=%b",
                System.identityHashCode(cFrom), System.identityHashCode(cTo), stillActive));
        bumpFreeze(cFrom, -1, !stillActive);
        if (cTo != null && cTo != cFrom) {
            bumpFreeze(cTo, -1, !stillActive);
        }
    }

    private static void bumpFreeze(ClockTimeView ctv, int delta, boolean syncIfUnfrozen) {
        if (ctv == null) return;
        AnimState st = STATES.get(ctv);
        if (delta > 0) {
            if (!isMiSansFamily(ctv.getConfigFamilyName()) && st == null) {
                return;
            }
            if (st == null) {
                st = new AnimState();
                STATES.put(ctv, st);
            }
            if (st.animator != null) {
                st.animator.cancel();
                st.animator = null;
            }
            clearContainerTx(getContainers(ctv), st);
            st.freezeCount += delta;
        } else if (delta < 0) {
            if (st != null && st.freezeCount > 0) {
                st.freezeCount = Math.max(0, st.freezeCount + delta);
            }
            if (syncIfUnfrozen && (st == null || st.freezeCount == 0)) {
                if (isMiSansFamily(ctv.getConfigFamilyName())) {
                    applyInternal(ctv, false, false, false, true, false, false);
                } else if (st != null) {
                    applyInternal(ctv, false, false, false, false, true, false);
                }
            }
        }
    }

    private static DigitalTimeContainer[] getContainers(ClockTimeView ctv) {
        return new DigitalTimeContainer[] {
                ctv.getTimeHourFirstContainer(),
                ctv.getTimeHourSecondContainer(),
                ctv.getTimeSymbolContainer(),
                ctv.getTimeMinutesFirstContainer(),
                ctv.getTimeMinutesSecondContainer()
        };
    }

    private static void applyInternal(
            ClockTimeView ctv,
            boolean allowAnimate,
            boolean forceAnimate,
            boolean skipIfAnimatingOrRollover,
            boolean useLaidLeft,
            boolean forceClear,
            boolean forSnapshot) {
        DigitalTimeContainer[] containers = getContainers(ctv);
        DigitalTimeContainer cH1 = containers[0];
        DigitalTimeContainer cH2 = containers[1];
        DigitalTimeContainer cCol = containers[2];
        DigitalTimeContainer cM1 = containers[3];
        DigitalTimeContainer cM2 = containers[4];

        String fam = ctv.getConfigFamilyName();
        boolean isMiSans = isMiSansFamily(fam);
        AnimState st = STATES.get(ctv);

        if (!isMiSans || forceClear) {
            if (st != null) {
                if (st.freezeCount > 0 && !forceClear) {
                    return;
                }
                if (st.animator != null) {
                    st.animator.cancel();
                    st.animator = null;
                }
                clearContainerTx(containers, st);
                applyOffsetsImmediate(containers, st, ZERO_DX);
                STATES.remove(ctv);
            }
            return;
        }

        if (st == null) {
            st = new AnimState();
            STATES.put(ctv, st);
        }
        if (st.freezeCount > 0) {
            return;
        }
        if (forSnapshot && st.animator != null) {
            st.animator.cancel();
            st.animator = null;
        }

        long now = SystemClock.uptimeMillis();
        boolean inRolloverWindow = (now - st.lastRolloverMs) <= ROLLOVER_WINDOW_MS;
        if (skipIfAnimatingOrRollover && (isAnimActive(st) || inRolloverWindow)) {
            return;
        }

        String m1Text = getDigitText(cM1);
        boolean isMinuteOne = "1".equals(m1Text);

        int dxLeft = 0;
        int dxRight = 0;
        float computedShift = 0f;

        if (!ctv.isShowingImageDigits()
                && !ctv.isCenterVerticalStyle()
                && cCol != null && cCol.getVisibility() == View.VISIBLE
                && cM1 != null && cM1.getVisibility() == View.VISIBLE
                && isMinuteOne) {
            DigitalTimeView colView = cCol.getDigitalTimeView();
            DigitalTimeView m1View = cM1.getDigitalTimeView();
            boolean colonVisible = colView != null && m1View != null
                    && colView.getVisibility() == View.VISIBLE
                    && (forSnapshot || colView.getAlpha() > 0.01f);
            if (colonVisible && ctv.getLayoutDirection() == View.LAYOUT_DIRECTION_LTR) {
                float textSize = getDigitTextSize(cM1);
                if (textSize <= 0f) textSize = getDigitTextSize(cH1);
                if (textSize > 1f) {
                    int topCol = getTopMargin(cCol);
                    int topM1 = getTopMargin(cM1);
                    int leftCol = getRawLeftPos(cCol, 2, st, useLaidLeft);
                    int leftM1 = getRawLeftPos(cM1, 3, st, useLaidLeft);
                    boolean sameHorizontalRow = (leftM1 == 0 && leftCol == 0)
                            || (Math.abs(topM1 - topCol) <= 0.65f * textSize && leftM1 > leftCol);
                    if (sameHorizontalRow) {
                        computedShift = computeExactShift(ctv, cH2, cCol, cM1, st, useLaidLeft, fam, textSize);
                        if (computedShift > 0.25f) {
                            int ctvW = ctv.getWidth() > 0 ? ctv.getWidth() : ctv.getMeasuredWidth();
                            int left0 = getRawLeftPos(cH1, 0, st, useLaidLeft);
                            int rightEnd = getRawLeftPos(cM2, 4, st, useLaidLeft) + getDigitWidth(cM2);
                            boolean centered = true;
                            if (ctvW > 0 && rightEnd > 0 && left0 > 0) {
                                int rightMargin = ctvW - rightEnd;
                                if (Math.abs(left0 - rightMargin) > 0.18f * (float) ctvW && left0 < rightMargin) {
                                    centered = false;
                                }
                            }
                            int totalPx = Math.round(computedShift);
                            if (centered) {
                                dxLeft = totalPx / 2;
                                dxRight = -(totalPx - dxLeft);
                            } else {
                                dxLeft = 0;
                                dxRight = -totalPx;
                            }
                        }
                    }
                }
            }
        }

        if (Math.abs(computedShift - st.lastLoggedShift) >= 0.5f) {
            st.lastLoggedShift = computedShift;
            Log.i(TAG, String.format(Locale.US,
                    "shift=%.1f dxL=%d dxR=%d m1=%s h2=%s snap=%b fam=%s",
                    computedShift, dxLeft, dxRight,
                    m1Text != null ? m1Text : "-",
                    getDigitText(cH2) != null ? getDigitText(cH2) : "-",
                    forSnapshot, fam));
        }

        int[] targetDx = new int[] { dxLeft, dxLeft, dxLeft, dxRight, dxRight };

        boolean minuteTensChanged = m1Text != null && st.lastMinuteTens != null
                && !m1Text.equals(st.lastMinuteTens);
        if (m1Text != null) {
            st.lastMinuteTens = m1Text;
        }

        // Capture each digit's pre-update visual X (dtv.left + transient container.tx)
        float[] oldVisualX = new float[5];
        boolean hadLaidOut = false;
        for (int i = 0; i < 5; i++) {
            float curTx = (containers[i] != null) ? containers[i].getTranslationX() : 0f;
            st.curTx[i] = curTx;
            DigitalTimeView dtv = (containers[i] != null) ? containers[i].getDigitalTimeView() : null;
            if (useLaidLeft && st.hasPrevLayoutLeft) {
                oldVisualX[i] = (float) st.prevLayoutLeft[i] + curTx;
                hadLaidOut = true;
            } else if (dtv != null && dtv.getWidth() > 0) {
                oldVisualX[i] = (float) dtv.getLeft() + curTx;
                hadLaidOut = true;
            } else {
                oldVisualX[i] = (float) (getRawLeftPos(containers[i], i, st, false) + st.appliedDx[i]) + curTx;
            }
        }

        // Always bake resting kerning directly into DigitalTimeView.left via offsetLeftAndRight()
        applyOffsetsImmediate(containers, st, targetDx);

        int[] newLayoutLeft = new int[5];
        boolean anyLaidLeft = false;
        for (int i = 0; i < 5; i++) {
            DigitalTimeView dtv = (containers[i] != null) ? containers[i].getDigitalTimeView() : null;
            if (dtv != null && dtv.getWidth() > 0) {
                newLayoutLeft[i] = dtv.getLeft();
                if (newLayoutLeft[i] > 0) anyLaidLeft = true;
            } else {
                newLayoutLeft[i] = getRawLeftPos(containers[i], i, st, false) + st.targetDx[i];
            }
        }
        if (anyLaidLeft) {
            for (int i = 0; i < 5; i++) {
                st.prevLayoutLeft[i] = newLayoutLeft[i];
            }
            st.hasPrevLayoutLeft = true;
        }

        if (forSnapshot) {
            clearContainerTx(containers, st);
            return;
        }

        boolean shouldStartAnim = !useLaidLeft && allowAnimate && (forceAnimate || minuteTensChanged);
        if (shouldStartAnim) {
            st.lastRolloverMs = now;
        }

        boolean animateRollover = hadLaidOut && (shouldStartAnim || isAnimActive(st) || inRolloverWindow);
        if (animateRollover) {
            float[] initTx = new float[5];
            boolean anyDelta = false;
            for (int i = 0; i < 5; i++) {
                float d = oldVisualX[i] - (float) newLayoutLeft[i];
                initTx[i] = d;
                if (Math.abs(d) > 0.5f) {
                    anyDelta = true;
                }
            }
            if (anyDelta || isAnimActive(st)) {
                startOrRetargetToZeroAnimator(containers, st, initTx);
                return;
            }
        }

        clearContainerTx(containers, st);
    }

    private static void applyOffsetsImmediate(
            DigitalTimeContainer[] containers, AnimState st, int[] newTarget) {
        for (int i = 0; i < 5; i++) {
            st.targetDx[i] = newTarget[i];
            DigitalTimeContainer c = containers[i];
            if (c == null) continue;
            DigitalTimeView dtv = c.getDigitalTimeView();
            if (dtv == null) continue;
            if (dtv.getWidth() > 0) {
                int delta = newTarget[i] - st.appliedDx[i];
                if (delta != 0) {
                    dtv.offsetLeftAndRight(delta);
                    st.appliedDx[i] = newTarget[i];
                    c.invalidate();
                }
            }
        }
    }

    private static void clearContainerTx(DigitalTimeContainer[] containers, AnimState st) {
        for (int i = 0; i < 5; i++) {
            if (st != null) {
                st.curTx[i] = 0f;
                st.startTx[i] = 0f;
            }
            DigitalTimeContainer c = containers[i];
            if (c != null && Math.abs(c.getTranslationX()) > 0.001f) {
                c.setTranslationX(0f);
            }
        }
    }

    /**
     * Exact zero-magic-number optical kerning solver using live Skia glyph outlines:
     *   - Matches horizontal pixel gap(: -> 1's vertical stem) to gap(H2 -> :) cleanly across
     *     BOTH Font #4 (MiSansRoundedF) and Font #5 (MiSansSquareF) and ALL wdth/HGHT/wght!
     *   - Uses Region.setPath clipped strictly to the lower 55%..78% stem band of '1' so
     *     the upper angled roof/beak above the top colon dot NEVER perturbs stem alignment.
     */
    private static float computeExactShift(
            ClockTimeView ctv,
            DigitalTimeContainer cH2,
            DigitalTimeContainer cCol,
            DigitalTimeContainer cM1,
            AnimState st,
            boolean useLaidLeft,
            String fam,
            float fallbackTs) {
        try {
            TextView tvH2 = getVisibleTextView(cH2);
            TextView tvCol = getVisibleTextView(cCol);
            TextView tvM1 = getVisibleTextView(cM1);
            if (tvM1 == null || tvCol == null) return 0f;
            Paint pM1 = tvM1.getPaint();
            Paint pCol = tvCol.getPaint();
            Paint pH2 = (tvH2 != null) ? tvH2.getPaint() : pM1;
            if (pM1 == null || pCol == null || pH2 == null) return 0f;
            float tsM1 = pM1.getTextSize();
            if (tsM1 <= 1f) tsM1 = fallbackTs;

            String h2Str = getDigitText(cH2);
            if (h2Str == null || h2Str.length() != 1
                    || h2Str.charAt(0) < '0' || h2Str.charAt(0) > '9') {
                h2Str = "5";
            }

            float[] m = getGlyphMetrics(fam, pH2, pCol, pM1, h2Str);
            float h2Right = m[0];
            float advH2 = m[1];
            float colLeft = m[2];
            float colRight = m[3];
            float advCol = m[4];
            float stemL = m[5];

            int leftH2 = getRawLeftPos(cH2, 1, st, useLaidLeft);
            int leftCol = getRawLeftPos(cCol, 2, st, useLaidLeft);
            int leftM1 = getRawLeftPos(cM1, 3, st, useLaidLeft);
            float gapLeft;
            float gapRight;
            if (tvH2 != null && leftM1 > leftCol && leftCol > leftH2) {
                float origH2 = getGlyphOriginX(cH2, tvH2);
                float origCol = getGlyphOriginX(cCol, tvCol);
                float origM1 = getGlyphOriginX(cM1, tvM1);
                if (!Float.isNaN(origH2) && !Float.isNaN(origCol) && !Float.isNaN(origM1)) {
                    float visRightH2 = (float) leftH2 + origH2 + h2Right;
                    float visLeftCol = (float) leftCol + origCol + colLeft;
                    float visRightCol = (float) leftCol + origCol + colRight;
                    float visStemLM1 = (float) leftM1 + origM1 + stemL;
                    gapLeft = visLeftCol - visRightH2;
                    gapRight = visStemLM1 - visRightCol;
                } else {
                    gapLeft = (advH2 - h2Right) + colLeft;
                    gapRight = (advCol - colRight) + stemL;
                }
            } else {
                gapLeft = (advH2 - h2Right) + colLeft;
                gapRight = (advCol - colRight) + stemL;
            }

            float shift = gapRight - gapLeft;
            if (shift < 0f) shift = 0f;
            float maxShift = 0.55f * tsM1;
            if (shift > maxShift) shift = maxShift;
            return shift;
        } catch (Throwable t) {
            Log.w(TAG, "computeExactShift err: " + t);
            return 0f;
        }
    }

    private static float[] getGlyphMetrics(
            String fam, Paint pH2, Paint pCol, Paint pM1, String h2Str) {
        Typeface tfM1 = pM1.getTypeface();
        Typeface tfCol = pCol.getTypeface();
        String key = fam + "|" + System.identityHashCode(tfM1) + "|" + System.identityHashCode(tfCol)
                + "|" + Math.round(pM1.getTextSize() * 2.0f)
                + "|" + Math.round(pCol.getTextSize() * 2.0f)
                + "|" + h2Str;
        float[] cached = GLYPH_METRICS_CACHE.get(key);
        if (cached != null) return cached;

        Path path = new Path();
        RectF r = new RectF();

        pH2.getTextPath(h2Str, 0, h2Str.length(), 0f, 0f, path);
        path.computeBounds(r, true);
        float advH2 = pH2.measureText(h2Str);
        float h2Right = r.isEmpty() ? (advH2 * 0.88f) : r.right;

        path.reset();
        pCol.getTextPath(":", 0, 1, 0f, 0f, path);
        path.computeBounds(r, true);
        float advCol = pCol.measureText(":");
        float colLeft = r.isEmpty() ? (advCol * 0.30f) : r.left;
        float colRight = r.isEmpty() ? (advCol * 0.70f) : r.right;

        path.reset();
        pM1.getTextPath("1", 0, 1, 0f, 0f, path);
        path.computeBounds(r, true);
        float stemL;
        if (r.isEmpty()) {
            stemL = pM1.measureText("1") * 0.35f;
        } else {
            float h1 = r.bottom - r.top;
            int clipTop = Math.round(r.top + 0.55f * h1);
            int clipBot = Math.round(r.top + 0.78f * h1);
            if (clipBot <= clipTop) clipBot = clipTop + 2;
            Region clip = new Region(
                    (int) Math.floor(r.left) - 4, clipTop,
                    (int) Math.ceil(r.right) + 4, clipBot);
            Region reg = new Region();
            reg.setPath(path, clip);
            Rect sb = reg.getBounds();
            stemL = (sb != null && !sb.isEmpty()) ? (float) sb.left : r.left;
        }

        float[] res = new float[] { h2Right, advH2, colLeft, colRight, advCol, stemL };
        GLYPH_METRICS_CACHE.put(key, res);
        return res;
    }

    private static float getGlyphOriginX(DigitalTimeContainer c, TextView tv) {
        if (c == null || tv == null) return Float.NaN;
        DigitalTimeView dtv = c.getDigitalTimeView();
        if (dtv == null) return Float.NaN;
        Layout lay = tv.getLayout();
        float lineLeft = (lay != null && lay.getLineCount() > 0) ? lay.getLineLeft(0) : 0f;
        if (dtv.getWidth() > 0 && tv.getWidth() > 0) {
            return (float) tv.getLeft() + (float) tv.getCompoundPaddingLeft() + lineLeft;
        }
        if (dtv.getMeasuredWidth() > 0 && tv.getMeasuredWidth() > 0
                && lay != null && lay.getLineCount() > 0) {
            return 0.5f * (float) (dtv.getMeasuredWidth() - tv.getMeasuredWidth())
                    + (float) tv.getCompoundPaddingLeft() + lineLeft;
        }
        return Float.NaN;
    }

    private static void startOrRetargetToZeroAnimator(
            final DigitalTimeContainer[] containers, final AnimState st, float[] initTx) {
        boolean anyNonZero = false;
        for (int i = 0; i < 5; i++) {
            if (Math.abs(initTx[i]) > 0.5f) {
                anyNonZero = true;
                break;
            }
        }
        if (!anyNonZero) {
            if (st.animator != null) {
                st.animator.cancel();
                st.animator = null;
            }
            clearContainerTx(containers, st);
            return;
        }
        if (st.animator != null) {
            st.animator.cancel();
            st.animator = null;
        }
        for (int i = 0; i < 5; i++) {
            st.startTx[i] = initTx[i];
            st.curTx[i] = initTx[i];
            if (containers[i] != null) {
                containers[i].setTranslationX(initTx[i]);
            }
        }
        ValueAnimator va = ValueAnimator.ofFloat(0f, 1f);
        va.setDuration(ANIM_DURATION_MS);
        va.setInterpolator(EASE_OUT);
        va.addUpdateListener(new ValueAnimator.AnimatorUpdateListener() {
            @Override
            public void onAnimationUpdate(ValueAnimator animation) {
                if (st.freezeCount > 0) return;
                float remain = 1f - ((Float) animation.getAnimatedValue()).floatValue();
                for (int i = 0; i < 5; i++) {
                    float v = st.startTx[i] * remain;
                    st.curTx[i] = v;
                    if (containers[i] != null) {
                        containers[i].setTranslationX(v);
                    }
                }
            }
        });
        va.addListener(new AnimatorListenerAdapter() {
            @Override
            public void onAnimationEnd(Animator animation) {
                if (st.animator == animation) {
                    st.animator = null;
                    clearContainerTx(containers, st);
                }
            }

            @Override
            public void onAnimationCancel(Animator animation) {
                if (st.animator == animation) {
                    st.animator = null;
                }
            }
        });
        st.animator = va;
        va.start();
    }

    private static boolean isAnimActive(AnimState st) {
        return st != null && st.animator != null
                && (st.animator.isStarted() || st.animator.isRunning());
    }

    private static boolean isScreenInteractive(View v) {
        try {
            Context ctx = v.getContext();
            if (ctx != null) {
                PowerManager pm = (PowerManager) ctx.getSystemService(Context.POWER_SERVICE);
                if (pm != null) return pm.isInteractive();
            }
        } catch (Throwable ignored) {}
        return true;
    }

    private static TextView getVisibleTextView(DigitalTimeContainer c) {
        if (c == null) return null;
        DigitalTimeView dtv = c.getDigitalTimeView();
        if (dtv == null) return null;
        return dtv.getVisibleTextView();
    }

    private static String getDigitText(DigitalTimeContainer c) {
        TextView tv = getVisibleTextView(c);
        if (tv == null) return null;
        CharSequence cs = tv.getText();
        if (cs == null || cs.length() == 0) return null;
        return cs.toString().trim();
    }

    private static float getDigitTextSize(DigitalTimeContainer c) {
        TextView tv = getVisibleTextView(c);
        return (tv != null) ? tv.getTextSize() : 0f;
    }

    private static int getDigitWidth(DigitalTimeContainer c) {
        if (c == null) return 0;
        DigitalTimeView dtv = c.getDigitalTimeView();
        if (dtv == null) return 0;
        int w = dtv.getWidth();
        return (w > 0) ? w : dtv.getMeasuredWidth();
    }

    private static int getRawLeftPos(DigitalTimeContainer c, int idx, AnimState st, boolean useLaidLeft) {
        if (c == null) return 0;
        DigitalTimeView dtv = c.getDigitalTimeView();
        if (dtv == null) return 0;
        int applied = (st != null) ? st.appliedDx[idx] : 0;
        if (useLaidLeft && dtv.getWidth() > 0) {
            return dtv.getLeft() - applied;
        }
        ViewGroup.LayoutParams lp = dtv.getLayoutParams();
        if (lp instanceof FrameLayout.LayoutParams) {
            return ((FrameLayout.LayoutParams) lp).leftMargin;
        }
        return dtv.getLeft() - applied;
    }

    private static int getTopMargin(DigitalTimeContainer c) {
        if (c == null) return 0;
        DigitalTimeView dtv = c.getDigitalTimeView();
        if (dtv == null) return 0;
        ViewGroup.LayoutParams lp = dtv.getLayoutParams();
        if (lp instanceof FrameLayout.LayoutParams) {
            return ((FrameLayout.LayoutParams) lp).topMargin;
        }
        return dtv.getTop();
    }
}
"""

STUBS = {
    "com/google/gson/stream/JsonReader.java": """package com.google.gson.stream;
import java.io.IOException;
public class JsonReader {
    public int nextInt() throws IOException { return 0; }
    public void skipValue() throws IOException {}
}
""",
    "com/google/gson/stream/JsonWriter.java": """package com.google.gson.stream;
import java.io.IOException;
public class JsonWriter {
    public JsonWriter name(String name) throws IOException { return this; }
    public JsonWriter value(long v) throws IOException { return this; }
}
""",
    "com/oplus/keyguard/config/ClockStyle.java": """package com.oplus.keyguard.config;
public enum ClockStyle {
    UNDEFINE(-1),
    CENTER_HORIZONTAL_SINGLE_CLOCK(0),
    START_VERTICAL_SINGLE_CLOCK(1),
    START_HORIZONTAL_SINGLE_CLOCK(2),
    END_VERTICAL_SINGLE_CLOCK(3),
    END_HORIZONTAL_SINGLE_CLOCK(4),
    HORIZONTAL_DUAL_CLOCK(5),
    VERTICAL_DUAL_CLOCK(6),
    CENTER_VERTICAL_SINGLE_CLOCK(7);
    ClockStyle(int i) {}
}
""",
    "com/oplus/keyguard/config/ClockStyleConfig.java": """package com.oplus.keyguard.config;
public class ClockStyleConfig {
    public final int getClockStyle() { return 0; }
    public final String getTimeFamilyName() { return null; }
    public final int getTimeFontWeight() { return 700; }
}
""",
    "com/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig.java": """package com.oplus.keyguard.clock.digital.config;
import com.oplus.keyguard.config.ClockStyleConfig;
public class DigitalClockStyleConfig extends ClockStyleConfig {
    public int miSansWdth;
    public final int getPortTimeFontHeight() { return 500; }
    public final int getLandTimeFontHeight() { return 500; }
    public final boolean getShowColon() { return true; }
    public final int getDragType() { return 3; }
    public static DigitalClockStyleConfig update$default(
            DigitalClockStyleConfig self,
            int p1, int p2, int p3, int p4, float[] p5, String p6,
            int p7, int p8, int p9, int p10, int p11, int p12, int p13,
            boolean p14, int p15, int p16, int p17, int p18, int p19,
            boolean p20, int p21, int p22, int p23, int p24, boolean p25,
            int mask, Object marker) { return self; }
}
""",
    "com/oplus/keyguard/clock/digital/domain/state/ClockViewRootState.java": """package com.oplus.keyguard.clock.digital.domain.state;
import com.oplus.keyguard.clock.digital.config.DigitalClockStyleConfig;
import com.oplus.keyguard.config.ClockStyle;
public class ClockViewRootState {
    public final DigitalClockStyleConfig getKeyguardClockStyleConfig() { return null; }
    public final DigitalClockStyleConfig getProcessClockStyleConfig() { return null; }
    public final ClockStyle getKeyguardClockStyle() { return null; }
    public final boolean isHandleDragging() { return false; }
    public final boolean isOneShotAnim() { return false; }
}
""",
    "com/oplus/keyguard/clock/digital/domain/state/SingleClockViewState.java": """package com.oplus.keyguard.clock.digital.domain.state;
public class SingleClockViewState {
    public final long getTime() { return 0L; }
}
""",
    "com/oplus/keyguard/clock/digital/domain/intent/ClockViewRootIntent.java": """package com.oplus.keyguard.clock.digital.domain.intent;
public abstract class ClockViewRootIntent {
    public static final class HostHandleDragged extends ClockViewRootIntent {
        public final float getDeltaX() { return 0f; }
        public final float getDeltaY() { return 0f; }
        public final int getDirection() { return 0; }
        public final float getDragStartX() { return 0f; }
        public final float getDragStartY() { return 0f; }
    }
}
""",
    "com/oplus/keyguard/clock/digital/domain/state/Scene.java": """package com.oplus.keyguard.clock.digital.domain.state;
public enum Scene {
    AOD, KEYGUARD_BIG, KEYGUARD_SMALL, KEYGUARD_IMMERSED, LAUNCHER
}
""",
    "com/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext.java": """package com.oplus.keyguard.clock.digital.ui.pipeline;
import com.oplus.keyguard.clock.digital.domain.state.ClockViewRootState;
public class RenderPipelineContext {
    public final ClockViewRootState getToState() { return null; }
}
""",
    "com/oplus/keyguard/clock/digital/ui/view/ClockContainer.java": """package com.oplus.keyguard.clock.digital.ui.view;
import com.oplus.keyguard.clock.digital.domain.state.Scene;
import java.util.Map;
public class ClockContainer {
    public final Map<Scene, ClockViewEntry> getSceneViewMap() { return null; }
}
""",
    "com/oplus/keyguard/clock/digital/ui/view/ClockViewEntry.java": """package com.oplus.keyguard.clock.digital.ui.view;
public class ClockViewEntry {
    public final SingleClockView getSingleClockView() { return null; }
}
""",
    "com/oplus/keyguard/clock/digital/ui/view/DigitalTimeView.java": """package com.oplus.keyguard.clock.digital.ui.view;
import android.content.Context;
import android.widget.FrameLayout;
import com.oplus.keyguard.clock.digital.widget.MyCustomizedTextView;
public class DigitalTimeView extends FrameLayout {
    public DigitalTimeView(Context c) { super(c); }
    public final MyCustomizedTextView getVisibleTextView() { return null; }
}
""",
    "com/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer.java": """package com.oplus.keyguard.clock.digital.ui.view;
import android.content.Context;
import android.widget.FrameLayout;
public class DigitalTimeContainer extends FrameLayout {
    public DigitalTimeContainer(Context c) { super(c); }
    public final DigitalTimeView getDigitalTimeView() { return null; }
}
""",
    "com/oplus/keyguard/clock/digital/widget/MyCustomizedTextView.java": """package com.oplus.keyguard.clock.digital.widget;
import android.content.Context;
import android.widget.TextView;
public class MyCustomizedTextView extends TextView {
    public MyCustomizedTextView(Context c) { super(c); }
}
""",
    "com/oplus/keyguard/clock/digital/ui/view/ExtraMessageView.java": """package com.oplus.keyguard.clock.digital.ui.view;
import android.content.Context;
import android.widget.FrameLayout;
public class ExtraMessageView extends FrameLayout {
    public ExtraMessageView(Context c) { super(c); }
}
""",
    "com/oplus/keyguard/clock/digital/ui/view/DateMessageView.java": """package com.oplus.keyguard.clock.digital.ui.view;
import android.content.Context;
import android.widget.FrameLayout;
import com.oplus.keyguard.clock.digital.widget.MyCustomizedTextView;
public class DateMessageView extends FrameLayout {
    public DateMessageView(Context c) { super(c); }
    public final MyCustomizedTextView getDateTextView() { return null; }
    public final MyCustomizedTextView getWeekTextView() { return null; }
    public final ExtraMessageView getExtraMsgView() { return null; }
}
""",
    "com/oplus/keyguard/clock/digital/ui/view/ClockTimeView.java": """package com.oplus.keyguard.clock.digital.ui.view;
import android.content.Context;
import android.widget.FrameLayout;
public class ClockTimeView extends FrameLayout {
    public ClockTimeView(Context c) { super(c); }
    public final DigitalTimeContainer getTimeHourFirstContainer() { return null; }
    public final DigitalTimeContainer getTimeHourSecondContainer() { return null; }
    public final DigitalTimeContainer getTimeMinutesFirstContainer() { return null; }
    public final DigitalTimeContainer getTimeMinutesSecondContainer() { return null; }
    public final DigitalTimeContainer getTimeSymbolContainer() { return null; }
    public final String getConfigFamilyName() { return null; }
    public final boolean isShowingImageDigits() { return false; }
    public final boolean isCenterVerticalStyle() { return false; }
    public float getFontHeight() { return 500f; }
}
""",
    "com/oplus/keyguard/clock/digital/ui/view/MyEditBoxView.java": """package com.oplus.keyguard.clock.digital.ui.view;
import android.content.Context;
import android.view.View;
public class MyEditBoxView extends View {
    public MyEditBoxView(Context c) { super(c); }
}
""",
    "com/oplus/keyguard/clock/digital/ui/view/SingleClockView.java": """package com.oplus.keyguard.clock.digital.ui.view;
public class SingleClockView {
    public final ClockTimeView getClockTimeView() { return null; }
    public final DateMessageView getDateMessageView() { return null; }
}
""",
    "com/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics.java": """package com.oplus.keyguard.clock.digital.util.ext;
public final class DigitalClockHandleLayoutMetrics {
    public static final class DragXMetrics {
        public DragXMetrics(float a, float b, float c, float d) {}
        public final float getDragAnchorX() { return 0f; }
        public final float getMinDragX() { return 0f; }
        public final float getMaxDragX() { return 0f; }
        public final float getHandleDragXThreshold() { return 0f; }
    }
    public static final class DragYMetrics {
        public DragYMetrics(float a, float b, float c, float d, float e, float f, float g) {}
        public final float getInitDragY() { return 0f; }
        public final float getDragAnchorY() { return 0f; }
        public final float getMinDragY() { return 0f; }
        public final float getMaxDragY() { return 0f; }
        public final float getTextSize() { return 0f; }
        public final float getLayoutChangeStartHeight() { return 0f; }
        public final float getLayoutChangeEndHeight() { return 0f; }
    }
}
""",
}


def run(cmd, env=None):
    safe = [("<redacted>" if c.startswith("pass:") else c) for c in cmd]
    print("+", " ".join(safe))
    subprocess.run(cmd, check=True, env=env)


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def patch_common_utils(path: str):
    txt = open(path, "r", encoding="utf-8").read()
    m = re.search(
        r"\.method private static getDigitalFontsWithMiSans\(\)\[Ljava/lang/String;.*?^\.end method",
        txt, re.S | re.M,
    )
    assert m, "getDigitalFontsWithMiSans not found in CommonUtils.smali!"
    lines = [
        ".method private static getDigitalFontsWithMiSans()[Ljava/lang/String;",
        "    .registers 3",
        f"    const/16 v0, 0x{len(DIGITAL_FONTS_10):x}",
        "    new-array v0, v0, [Ljava/lang/String;",
    ]
    for idx, item in enumerate(DIGITAL_FONTS_10):
        lines.append(f"    const/4 v1, 0x{idx:x}" if idx < 8 else f"    const/16 v1, 0x{idx:x}")
        lines.append(f'    const-string v2, "{item}"')
        lines.append("    aput-object v2, v0, v1")
    lines.append("    return-object v0")
    lines.append(".end method")
    open(path, "w", encoding="utf-8").write(txt[: m.start()] + "\n".join(lines) + txt[m.end() :])
    print("  [OK] Patched CommonUtils.getDigitalFontsWithMiSans -> 10 fonts")


def patch_is_variable_font(path: str):
    txt = open(path, "r", encoding="utf-8").read()
    target = (
        f'    const-string p1, "{FONT4_BASENAME}"\n\n'
        "    invoke-virtual {p0, p1}, Ljava/lang/Object;->equals(Ljava/lang/Object;)Z\n\n"
        "    move-result p0"
    )
    assert target in txt, "MiSansRoundedF check not found in isVariableFont()!"
    idx = txt.index(target)
    pre = txt[max(0, idx - 220) : idx]
    m_lbl = re.search(r"if-nez p1, (:cond_[0-9a-f]+)", pre)
    assert m_lbl, "Could not locate true label in isVariableFont!"
    true_lbl = m_lbl.group(1)
    rep = (
        f'    const-string p1, "{FONT4_BASENAME}"\n\n'
        "    invoke-virtual {p0, p1}, Ljava/lang/Object;->equals(Ljava/lang/Object;)Z\n\n"
        "    move-result p1\n\n"
        f"    if-nez p1, {true_lbl}\n\n"
        f'    const-string p1, "{FONT5_BASENAME}"\n\n'
        "    invoke-virtual {p0, p1}, Ljava/lang/Object;->equals(Ljava/lang/Object;)Z\n\n"
        "    move-result p0"
    )
    open(path, "w", encoding="utf-8").write(txt.replace(target, rep, 1))
    print("  [OK] Patched DigitalClockStyleConfigCompatEx.isVariableFont")


def patch_layout_transition_assembler(path: str):
    """Sprint 5: Include DigitalTimeContainer.translationX in LayoutElementState.x for 0px transition jump!"""
    txt = open(path, "r", encoding="utf-8").read()
    anchor = (
        "    new-instance v3, Lcom/oplus/keyguard/clock/common/layouttransition/LayoutElementState;\n\n"
        "    aget v4, v1, v2\n\n"
        "    const/4 v2, 0x1\n\n"
        "    aget v5, v1, v2\n"
    )
    assert txt.count(anchor) == 1, f"layoutElementState anchor count={txt.count(anchor)}"
    hook = (
        "    new-instance v3, Lcom/oplus/keyguard/clock/common/layouttransition/LayoutElementState;\n\n"
        "    aget v4, v1, v2\n\n"
        "    invoke-static {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->syncForSnapshotAndGetOffsetX(Landroid/view/View;)F\n\n"
        "    move-result v2\n\n"
        "    add-float/2addr v4, v2\n\n"
        "    const/4 v2, 0x1\n\n"
        "    aget v5, v1, v2\n"
    )
    open(path, "w", encoding="utf-8").write(txt.replace(anchor, hook, 1))
    print("  [OK] Hooked DigitalClockLayoutTransitionAssembler.layoutElementState (+container.tx -> 0px jump!)")


def patch_transition_started(path: str):
    """Sprint 5: Freeze kerning offsets during active scene transition (before symbol visibility flips)."""
    txt = open(path, "r", encoding="utf-8").read()
    anchor = (
        ".method public final invoke()V\n"
        "    .registers 11\n\n"
        "    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1$onTransitionStarted$1;->$this_runSceneLayoutTransition:Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;\n"
    )
    assert txt.count(anchor) == 1, f"onTransitionStarted anchor count={txt.count(anchor)}"
    hook = (
        ".method public final invoke()V\n"
        "    .registers 11\n\n"
        "    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1$onTransitionStarted$1;->$from:Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;\n\n"
        "    iget-object v1, p0, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1$onTransitionStarted$1;->$to:Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;\n\n"
        "    invoke-static {v0, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->onTransitionStart(Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;)V\n\n"
        "    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1$onTransitionStarted$1;->$this_runSceneLayoutTransition:Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;\n"
    )
    open(path, "w", encoding="utf-8").write(txt.replace(anchor, hook, 1))
    print("  [OK] Hooked SceneTransitionHandler...onTransitionStarted$1 (freeze container.tx)")


def patch_transition_ended(path: str):
    """Sprint 5: Release kerning freeze & re-sync resting offsets after transition ends."""
    txt = open(path, "r", encoding="utf-8").read()
    anchor = (
        "    invoke-static/range {v13 .. v19}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;->updateTimeSymbolShowState$KeyguardPersonalityClocks_release$default(Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;Ljava/util/List;ZLcom/oplus/keyguard/clock/digital/domain/state/Scene;ILjava/lang/Object;)V\n\n"
        "    iget-object v1, v0, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1$onTransitionEnded$1;->$this_runSceneLayoutTransition:Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;\n"
    )
    assert txt.count(anchor) == 1, f"onTransitionEnded anchor count={txt.count(anchor)}"
    hook = (
        "    invoke-static/range {v13 .. v19}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;->updateTimeSymbolShowState$KeyguardPersonalityClocks_release$default(Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;Ljava/util/List;ZLcom/oplus/keyguard/clock/digital/domain/state/Scene;ILjava/lang/Object;)V\n\n"
        "    iget-object v1, v0, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1$onTransitionEnded$1;->$from:Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;\n\n"
        "    iget-object v4, v0, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1$onTransitionEnded$1;->$to:Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;\n\n"
        "    invoke-static {v1, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->onTransitionEnd(Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;)V\n\n"
        "    iget-object v1, v0, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1$onTransitionEnded$1;->$this_runSceneLayoutTransition:Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;\n"
    )
    open(path, "w", encoding="utf-8").write(txt.replace(anchor, hook, 1))
    print("  [OK] Hooked SceneTransitionHandler...onTransitionEnded$1 (unfreeze + sync)")


def patch_transition_cancelled(path: str):
    """Sprint 5: Release kerning freeze on cancel; skip re-sync when a replacement transition is active!"""
    txt = open(path, "r", encoding="utf-8").read()
    anchor = (
        "    invoke-static/range {v14 .. v20}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;->updateTimeSymbolShowState$KeyguardPersonalityClocks_release$default(Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;Ljava/util/List;ZLcom/oplus/keyguard/clock/digital/domain/state/Scene;ILjava/lang/Object;)V\n\n"
        "    iget-object v1, v0, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1;->$this_runSceneLayoutTransition:Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;\n"
    )
    assert txt.count(anchor) == 1, f"onTransitionCancelled anchor count={txt.count(anchor)}"
    hook = (
        "    invoke-static/range {v14 .. v20}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;->updateTimeSymbolShowState$KeyguardPersonalityClocks_release$default(Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;Ljava/util/List;ZLcom/oplus/keyguard/clock/digital/domain/state/Scene;ILjava/lang/Object;)V\n\n"
        "    iget-object v1, v0, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1;->$this_runSceneLayoutTransition:Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;\n\n"
        "    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;->getLayoutTransitionEngine()Lcom/oplus/keyguard/clock/common/layouttransition/LayoutTransitionEngine;\n\n"
        "    move-result-object v1\n\n"
        "    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/common/layouttransition/LayoutTransitionEngine;->isTransitionActive()Z\n\n"
        "    move-result v3\n\n"
        "    iget-object v1, v0, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1;->$from:Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;\n\n"
        "    iget-object v2, v0, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1;->$to:Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;\n\n"
        "    invoke-static {v1, v2, v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->onTransitionCancel(Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;Z)V\n\n"
        "    iget-object v1, v0, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1;->$this_runSceneLayoutTransition:Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;\n"
    )
    open(path, "w", encoding="utf-8").write(txt.replace(anchor, hook, 1))
    print("  [OK] Hooked SceneTransitionHandler...sessionObserver$1.onTransitionCancelled (active-aware unfreeze!)")


def patch_font_typeface_cache(path: str):
    txt = open(path, "r", encoding="utf-8").read()
    anchor = (
        ".method public static final buildTypeFace(Landroid/content/Context;Ljava/lang/String;II)Landroid/graphics/Typeface;\n"
        "    .registers 12\n\n"
        "    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;\n\n"
        "    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;\n"
    )
    assert anchor in txt, "buildTypeFace anchor not found!"
    hook = (
        anchor
        + "\n    invoke-static {p0, p1, p2, p3}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->tryBuildMiSansTypeface(Landroid/content/Context;Ljava/lang/String;II)Landroid/graphics/Typeface;\n\n"
        "    move-result-object v0\n\n"
        "    if-eqz v0, :cond_misans_fallback\n\n"
        "    return-object v0\n\n"
        "    :cond_misans_fallback\n"
    )
    open(path, "w", encoding="utf-8").write(txt.replace(anchor, hook, 1))
    print("  [OK] Hooked FontTypefaceCache.buildTypeFace (3-axis HGHT<=1470 + wdth)")


def patch_style_config_type_adapter(path: str):
    txt = open(path, "r", encoding="utf-8").read()
    r_anchor = (
        "    invoke-virtual/range {p1 .. p1}, Lcom/google/gson/stream/JsonReader;->nextName()Ljava/lang/String;\n\n"
        "    move-result-object v2\n\n"
        "    if-eqz v2, :cond_22c\n"
    )
    assert r_anchor in txt, "read() nextName anchor not found!"
    r_hook = (
        r_anchor
        + "\n    move-object/from16 v4, p1\n\n"
        "    invoke-static {v2, v4}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->tryReadExtraField(Ljava/lang/String;Lcom/google/gson/stream/JsonReader;)Z\n\n"
        "    move-result v29\n\n"
        "    if-eqz v29, :cond_misans_read_stock\n\n"
        "    goto :goto_74\n\n"
        "    :cond_misans_read_stock\n"
    )
    txt = txt.replace(r_anchor, r_hook, 1)

    ret_anchor = (
        "    invoke-direct/range {v2 .. v27}, Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;-><init>(IIII[FLjava/lang/String;IIIIIIIZIIIIIZIIIIZ)V\n\n"
        "    return-object v2\n"
    )
    assert ret_anchor in txt, "read() return anchor not found!"
    ret_hook = (
        "    invoke-direct/range {v2 .. v27}, Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;-><init>(IIII[FLjava/lang/String;IIIIIIIZIIIIIZIIIIZ)V\n\n"
        "    invoke-static {v2}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->onConfigDeserialized(Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;)V\n\n"
        "    return-object v2\n"
    )
    txt = txt.replace(ret_anchor, ret_hook, 1)

    w_anchor = "    invoke-virtual {v0}, Lcom/google/gson/stream/JsonWriter;->endObject()Lcom/google/gson/stream/JsonWriter;\n"
    assert txt.count(w_anchor) == 1, "endObject anchor mismatch!"
    w_hook = (
        "    move-object/from16 v2, p2\n\n"
        "    invoke-static {v0, v2}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->writeWdthField(Lcom/google/gson/stream/JsonWriter;Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;)V\n\n"
        + w_anchor
    )
    open(path, "w", encoding="utf-8").write(txt.replace(w_anchor, w_hook, 1))
    print("  [OK] Hooked DigitalClockStyleConfigTypeAdapter (JSON miSansWdth)")


def patch_style_config(path: str):
    txt = open(path, "r", encoding="utf-8").read()
    f_anchor = "# instance fields\n"
    assert f_anchor in txt
    txt = txt.replace(f_anchor, f_anchor + ".field public miSansWdth:I\n\n", 1)

    u_anchor = (
        "    invoke-direct/range {v0 .. v25}, Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;-><init>(IIII[FLjava/lang/String;IIIIIIIZIIIIIZIIIIZ)V\n\n"
        "    return-object v0\n"
        ".end method"
    )
    assert txt.count(u_anchor) == 1
    u_hook = (
        "    invoke-direct/range {v0 .. v25}, Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;-><init>(IIII[FLjava/lang/String;IIIIIIIZIIIIIZIIIIZ)V\n\n"
        "    move-object/from16 v1, p0\n\n"
        "    invoke-static {v1, v0}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->propagateConfigWdth(Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;)V\n\n"
        "    return-object v0\n"
        ".end method"
    )
    txt = txt.replace(u_anchor, u_hook, 1)

    eq_anchor = (
        "    :cond_71\n"
        "    iget-boolean p0, p0, Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;->followKeyguardFont:Z\n\n"
        "    iget-boolean p1, p1, Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;->followKeyguardFont:Z\n\n"
        "    if-eq p0, p1, :cond_78\n\n"
        "    return v1\n\n"
        "    :cond_78\n"
        "    const/4 p0, 0x1\n\n"
        "    return p0\n"
    )
    assert eq_anchor in txt
    eq_hook = (
        "    :cond_71\n"
        "    iget-boolean v0, p0, Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;->followKeyguardFont:Z\n\n"
        "    iget-boolean v2, p1, Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;->followKeyguardFont:Z\n\n"
        "    if-eq v0, v2, :cond_78\n\n"
        "    return v1\n\n"
        "    :cond_78\n"
        "    invoke-static {p0, p1}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->isSameWdth(Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;)Z\n\n"
        "    move-result p0\n\n"
        "    return p0\n"
    )
    open(path, "w", encoding="utf-8").write(txt.replace(eq_anchor, eq_hook, 1))
    print("  [OK] Hooked DigitalClockStyleConfig (field + update + equals)")


def patch_view_root_state(path: str):
    """CRITICAL S8 FIX: include miSansWdth in equalsKeyguardLayoutRelated so pure horizontal drag re-renders!"""
    txt = open(path, "r", encoding="utf-8").read()
    anchor = (
        "    :cond_7a\n"
        "    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;->getDragType()I\n\n"
        "    move-result v1\n\n"
        "    invoke-virtual {v2}, Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;->getDragType()I\n\n"
        "    move-result v2\n\n"
        "    if-eq v1, v2, :cond_85\n\n"
        "    return v0\n"
    )
    assert txt.count(anchor) == 1, f"equalsKeyguardLayoutRelated anchor count={txt.count(anchor)}"
    hook = (
        "    :cond_7a\n"
        "    invoke-static {v1, v2}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->isSameWdth(Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;)Z\n\n"
        "    move-result v3\n\n"
        "    if-nez v3, :cond_misans_wdth_eq\n\n"
        "    return v0\n\n"
        "    :cond_misans_wdth_eq\n"
        "    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;->getDragType()I\n\n"
        "    move-result v1\n\n"
        "    invoke-virtual {v2}, Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;->getDragType()I\n\n"
        "    move-result v2\n\n"
        "    if-eq v1, v2, :cond_85\n\n"
        "    return v0\n"
    )
    open(path, "w", encoding="utf-8").write(txt.replace(anchor, hook, 1))
    print("  [OK] Hooked ClockViewRootState.equalsKeyguardLayoutRelated -> pure horizontal drag 120Hz rerender!")


def patch_handle_layout_metrics(path: str):
    txt = open(path, "r", encoding="utf-8").read()
    x_sig = ".method public final computeDragXMetrics(Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;Landroid/content/Context;Lcom/oplus/keyguard/clock/digital/ui/view/MyEditBoxView;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;)Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics$DragXMetrics;"
    assert txt.count(x_sig) == 1
    txt = txt.replace(x_sig, x_sig.replace("public final computeDragXMetrics(", "private final computeDragXMetrics$orig("), 1)

    y_sig = ".method public final computeDragYMetrics(Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;Landroid/content/Context;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;)Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics$DragYMetrics;"
    assert txt.count(y_sig) == 1
    txt = txt.replace(y_sig, y_sig.replace("public final computeDragYMetrics(", "private final computeDragYMetrics$orig("), 1)

    eb_sig = ".method public final resolveEditBoxFixedWidthPx(Landroid/content/Context;Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;ZZ)Ljava/lang/Integer;"
    assert txt.count(eb_sig) == 1
    txt = txt.replace(eb_sig, eb_sig.replace("public final resolveEditBoxFixedWidthPx(", "private final resolveEditBoxFixedWidthPx$orig("), 1)

    # adaptDigitalClockLayoutType: route MiSans Format 3 -> 1 (Centered) or 2 (Left + Right Widget)!
    ad_anchor = (
        "    invoke-virtual/range {p2 .. p2}, Lcom/oplus/keyguard/config/ClockStyleConfig;->getTimeFamilyName()Ljava/lang/String;\n\n"
        "    move-result-object v0\n\n"
        "    invoke-static {v0}, Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockStyleConfigCompatEx;->isTunableFont(Ljava/lang/String;)Z\n\n"
        "    move-result v0\n\n"
        "    if-nez v0, :cond_11\n\n"
        "    return-object p2\n\n"
        "    :cond_11\n"
    )
    assert ad_anchor in txt
    ad_hook = (
        ad_anchor
        + "    invoke-static/range {p2 .. p2}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->adaptMiSansLayoutType(Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;)Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;\n\n"
        "    move-result-object v0\n\n"
        "    if-eqz v0, :cond_misans_stock_layout_type\n\n"
        "    return-object v0\n\n"
        "    :cond_misans_stock_layout_type\n"
    )
    txt = txt.replace(ad_anchor, ad_hook, 1)

    wrappers = """

.method public final computeDragXMetrics(Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;Landroid/content/Context;Lcom/oplus/keyguard/clock/digital/ui/view/MyEditBoxView;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;)Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics$DragXMetrics;
    .registers 6

    invoke-direct {p0, p1, p2, p3, p4}, Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics;->computeDragXMetrics$orig(Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;Landroid/content/Context;Lcom/oplus/keyguard/clock/digital/ui/view/MyEditBoxView;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;)Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics$DragXMetrics;

    move-result-object v0

    invoke-static {p1, p2, p3, p4, v0}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->adjustDragXMetrics(Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;Landroid/content/Context;Lcom/oplus/keyguard/clock/digital/ui/view/MyEditBoxView;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics$DragXMetrics;)Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics$DragXMetrics;

    move-result-object v0

    return-object v0
.end method

.method public final computeDragYMetrics(Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;Landroid/content/Context;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;)Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics$DragYMetrics;
    .registers 5

    invoke-direct {p0, p1, p2, p3}, Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics;->computeDragYMetrics$orig(Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;Landroid/content/Context;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;)Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics$DragYMetrics;

    move-result-object v0

    invoke-static {p1, p2, p3, v0}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->adjustDragYMetrics(Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;Landroid/content/Context;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics$DragYMetrics;)Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics$DragYMetrics;

    move-result-object v0

    return-object v0
.end method

.method public final resolveEditBoxFixedWidthPx(Landroid/content/Context;Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;ZZ)Ljava/lang/Integer;
    .registers 6

    invoke-static {p2}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->useRealEditBoxWidth(Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;)Z

    move-result v0

    if-eqz v0, :cond_stock_fixed_box

    const/4 v0, 0x0

    return-object v0

    :cond_stock_fixed_box
    invoke-direct {p0, p1, p2, p3, p4}, Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics;->resolveEditBoxFixedWidthPx$orig(Landroid/content/Context;Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;ZZ)Ljava/lang/Integer;

    move-result-object v0

    return-object v0
.end method
"""
    open(path, "w", encoding="utf-8").write(txt.rstrip() + wrappers)
    print("  [OK] Wrapped DigitalClockHandleLayoutMetrics (DragX/Y + dynamic Format 3 layoutType + real editBox)")


def patch_drag_layout_config_adapter(path: str):
    txt = open(path, "r", encoding="utf-8").read()
    anchor = (
        ".method private final isCenterVerticalClassicLayout(Landroid/content/Context;Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;Lcom/oplus/keyguard/config/ClockStyle;)Z\n"
        "    .registers 9\n"
    )
    assert anchor in txt
    hook = (
        anchor
        + "\n    invoke-static {p2}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->resolveFormat3ClassicOverride(Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;)I\n\n"
        "    move-result v0\n\n"
        "    if-ltz v0, :cond_misans_classic_stock\n\n"
        "    return v0\n\n"
        "    :cond_misans_classic_stock\n"
    )
    open(path, "w", encoding="utf-8").write(txt.replace(anchor, hook, 1))
    print("  [OK] Hooked ClockPositionDragLayoutConfigAdapter.isCenterVerticalClassicLayout (Format 3 Left <-> Center)")


def patch_style_widget_ex(path: str):
    """Restores '+ Widget' beside Format 3 when width <= ~50% (Left BigLayout) and below when > 50% (Centered)."""
    txt = open(path, "r", encoding="utf-8").read()
    anchor = (
        ".method public static final resolveCenterVerticalIsClassicLayout(Landroid/content/Context;Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;)Z\n"
        "    .registers 8\n\n"
        "    invoke-virtual {p0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;\n"
    )
    assert txt.count(anchor) == 1, f"resolveCenterVerticalIsClassicLayout anchor count={txt.count(anchor)}"
    hook = (
        anchor
        + "\n    invoke-static {p1}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->resolveFormat3ClassicOverrideFromState(Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;)I\n\n"
        "    move-result v0\n\n"
        "    if-ltz v0, :cond_misans_widget_stock\n\n"
        "    return v0\n\n"
        "    :cond_misans_widget_stock\n"
    )
    open(path, "w", encoding="utf-8").write(txt.replace(anchor, hook, 1))
    print("  [OK] Hooked StyleWidgetExKt.resolveCenterVerticalIsClassicLayout ('+ Widget' side <-> bottom)")


def patch_style_widget_logic(path: str):
    """Drives live '+ Widget' phase transitions during drag & static load for Format 3 Left <-> Center."""
    txt = open(path, "r", encoding="utf-8").read()

    # 1. getClockPhaseState(ClockStyle)
    a1 = (
        ".method private final getClockPhaseState(Lcom/oplus/keyguard/config/ClockStyle;)I\n"
        "    .registers 8\n"
    )
    assert txt.count(a1) == 1
    h1 = (
        a1
        + "\n    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/domain/model/logic/StyleWidgetLogic;->ctx:Lcom/oplus/keyguard/clock/digital/domain/model/logic/RootLogicContext;\n\n"
        "    invoke-interface {v0}, Lcom/oplus/keyguard/clock/digital/domain/model/logic/RootLogicContext;->getViewState()Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;\n\n"
        "    move-result-object v0\n\n"
        "    invoke-static {p1, v0}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->resolveFormat3WidgetPhase(Lcom/oplus/keyguard/config/ClockStyle;Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;)I\n\n"
        "    move-result v0\n\n"
        "    if-ltz v0, :cond_misans_phase_stock\n\n"
        "    return v0\n\n"
        "    :cond_misans_phase_stock\n"
    )
    txt = txt.replace(a1, h1, 1)

    # 2. resolveClockPhaseDuringFontHeightDrag(ClockStyle, int, int, int)
    a2 = (
        ".method private final resolveClockPhaseDuringFontHeightDrag(Lcom/oplus/keyguard/config/ClockStyle;III)I\n"
        "    .registers 10\n"
    )
    assert txt.count(a2) == 1
    h2 = (
        a2
        + "\n    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/domain/model/logic/StyleWidgetLogic;->ctx:Lcom/oplus/keyguard/clock/digital/domain/model/logic/RootLogicContext;\n\n"
        "    invoke-interface {v0}, Lcom/oplus/keyguard/clock/digital/domain/model/logic/RootLogicContext;->getViewState()Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;\n\n"
        "    move-result-object v0\n\n"
        "    invoke-static {p1, v0}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->resolveFormat3WidgetPhase(Lcom/oplus/keyguard/config/ClockStyle;Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;)I\n\n"
        "    move-result v0\n\n"
        "    if-ltz v0, :cond_misans_drag_phase_stock\n\n"
        "    return v0\n\n"
        "    :cond_misans_drag_phase_stock\n"
    )
    txt = txt.replace(a2, h2, 1)

    open(path, "w", encoding="utf-8").write(txt)
    print("  [OK] Hooked StyleWidgetLogic (getClockPhaseState + resolveClockPhaseDuringFontHeightDrag)")


def patch_keyguard_big_layout_handler(path: str):
    txt = open(path, "r", encoding="utf-8").read()
    anchor = (
        "    invoke-virtual/range {p2 .. p2}, Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;->getToState()Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;\n\n"
        "    move-result-object v1\n\n"
        "    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;->isHandleDragging()Z\n\n"
        "    move-result v1\n\n"
        "    if-eqz v1, :cond_1b9\n"
    )
    assert txt.count(anchor) == 1
    # Use native interpolateTo(Base=v11, Big=v3, blend) for smooth Format 3 Left <-> Center glide!
    hook = (
        "    invoke-static/range {p2 .. p2}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->getFormat3BigBlend(Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;)F\n\n"
        "    move-result v1\n\n"
        "    const/4 v4, 0x0\n\n"
        "    cmpl-float v4, v1, v4\n\n"
        "    if-ltz v4, :cond_misans_stock_cv\n\n"
        "    const v4, 0x3f7fbe77\n\n"
        "    cmpl-float v4, v1, v4\n\n"
        "    if-ltz v4, :cond_misans_cv_check_base\n\n"
        "    move-object v11, v3\n\n"
        "    goto :goto_1bf\n\n"
        "    :cond_misans_cv_check_base\n"
        "    const v4, 0x3a83126f\n\n"
        "    cmpg-float v4, v1, v4\n\n"
        "    if-gtz v4, :cond_misans_cv_interp\n\n"
        "    goto :goto_1bf\n\n"
        "    :cond_misans_cv_interp\n"
        "    invoke-direct {v0, v11, v3, v1}, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/KeyguardBigViewLayoutHandler;->interpolateTo(Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/KeyguardBigViewLayoutHandler$CenterVerticalLayoutSpec;Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/KeyguardBigViewLayoutHandler$CenterVerticalLayoutSpec;F)Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/KeyguardBigViewLayoutHandler$CenterVerticalLayoutSpec;\n\n"
        "    move-result-object v11\n\n"
        "    goto :goto_1bf\n\n"
        "    :cond_misans_stock_cv\n"
        + anchor
    )
    txt = txt.replace(anchor, hook, 1)

    cv_sig = ".method private final applyCenterVerticalLayout(Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;)V"
    assert txt.count(cv_sig) == 1
    txt = txt.replace(cv_sig, cv_sig.replace("applyCenterVerticalLayout(", "applyCenterVerticalLayout$orig("), 1)
    cv_wrap = """

.method private final applyCenterVerticalLayout(Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;)V
    .registers 4

    invoke-direct {p0, p1, p2}, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/KeyguardBigViewLayoutHandler;->applyCenterVerticalLayout$orig(Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;)V

    const/4 v0, 0x0

    invoke-static {p1, p2, v0}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->adjustVerticalClockInScene(Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;Z)V

    return-void
.end method
"""
    open(path, "w", encoding="utf-8").write(txt.rstrip() + cv_wrap)
    print("  [OK] Hooked KeyguardBigViewLayoutHandler.applyCenterVerticalLayout (smooth Left <-> Center glide!)")


def patch_aod_layout_handler(path: str):
    txt = open(path, "r", encoding="utf-8").read()
    cv_sig = ".method private final applyCenterVerticalLayout(Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;)V"
    assert txt.count(cv_sig) == 1
    txt = txt.replace(cv_sig, cv_sig.replace("applyCenterVerticalLayout(", "applyCenterVerticalLayout$orig("), 1)
    cv_wrap = """

.method private final applyCenterVerticalLayout(Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;)V
    .registers 4

    invoke-direct {p0, p1, p2}, Lcom/oplus/keyguard/clock/digital/ui/pipeline/handler/AodViewLayoutHandler;->applyCenterVerticalLayout$orig(Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;)V

    const/4 v0, 0x1

    invoke-static {p1, p2, v0}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->adjustVerticalClockInScene(Lcom/oplus/keyguard/clock/digital/ui/view/ClockContainer;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;Z)V

    return-void
.end method
"""
    open(path, "w", encoding="utf-8").write(txt.rstrip() + cv_wrap)
    print("  [OK] Wrapped AodViewLayoutHandler.applyCenterVerticalLayout")


def patch_typeface_metrics_builder(path: str):
    txt = open(path, "r", encoding="utf-8").read()
    sig = ".method public final getClockTimeTextSize(Landroid/content/Context;ILcom/oplus/keyguard/config/ClockStyle;Ljava/lang/String;)F"
    assert txt.count(sig) == 1
    txt = txt.replace(sig, sig.replace("public final getClockTimeTextSize(", "private final getClockTimeTextSize$orig("), 1)
    wrapper = """

.method public final getClockTimeTextSize(Landroid/content/Context;ILcom/oplus/keyguard/config/ClockStyle;Ljava/lang/String;)F
    .registers 6

    invoke-direct {p0, p1, p2, p3, p4}, Lcom/oplus/keyguard/clock/digital/util/ext/ClockTypeFaceMetricsBuilderEx;->getClockTimeTextSize$orig(Landroid/content/Context;ILcom/oplus/keyguard/config/ClockStyle;Ljava/lang/String;)F

    move-result v0

    invoke-static {v0, p2, p3, p4}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->scaleClockTimeTextSize(FILcom/oplus/keyguard/config/ClockStyle;Ljava/lang/String;)F

    move-result v0

    return v0
.end method
"""
    open(path, "w", encoding="utf-8").write(txt.rstrip() + wrapper)
    print("  [OK] Wrapped ClockTypeFaceMetricsBuilderEx.getClockTimeTextSize (Format 3 95% expansion + Format 1 super-tall tail)")


def patch_text_font_height_util(path: str):
    txt = open(path, "r", encoding="utf-8").read()
    cnt = txt.count("const/16 v1, 0x226") + txt.count("const/16 p0, 0x226")
    assert cnt >= 2
    txt = txt.replace("const/16 v1, 0x226", "const/16 v1, 0x352")
    txt = txt.replace("const/16 p0, 0x226", "const/16 p0, 0x352")
    open(path, "w", encoding="utf-8").write(txt)
    print(f"  [OK] Lifted TextFontHeightUtil CENTER_VERTICAL_FONT_MAX_HEIGHT 0x226 -> 0x352 ({cnt} sites)")


def patch_digital_clock_impl(path: str):
    txt = open(path, "r", encoding="utf-8").read()
    anchor = (
        ".method public final onHandleDragStateChanged(Landroid/os/Bundle;)V\n"
        "    .registers 5\n\n"
        "    const/4 v0, 0x0\n\n"
        "    if-eqz p1, :cond_9\n\n"
        '    const-string v1, "handleDragging"\n\n'
        "    invoke-virtual {p1, v1, v0}, Landroid/os/BaseBundle;->getBoolean(Ljava/lang/String;Z)Z\n\n"
        "    move-result v0\n\n"
        "    :cond_9\n"
    )
    assert anchor in txt
    hook = (
        anchor
        + "    iget-object v1, p0, Lcom/oplus/keyguard/clock/digital/DigitalClockImpl;->clockViewRootModule:Lcom/oplus/keyguard/clock/digital/domain/model/ClockViewRootModel;\n\n"
        "    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/domain/model/ClockViewRootModel;->getProcessClockStyleConfig()Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;\n\n"
        "    move-result-object v1\n\n"
        "    invoke-static {v0, v1}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->onHandleDragStateChanged(ZLcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;)V\n\n"
    )
    open(path, "w", encoding="utf-8").write(txt.replace(anchor, hook, 1))
    print("  [OK] Hooked DigitalClockImpl.onHandleDragStateChanged")


def patch_style_config_logic(path: str):
    txt = open(path, "r", encoding="utf-8").read()
    anchor = (
        "    :goto_2b7\n"
        "    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/domain/intent/ClockViewRootIntent$HostHandleDragged;->getDeltaX()F\n"
    )
    assert txt.count(anchor) == 1
    hook = (
        "    :goto_2b7\n"
        "    iget-object v9, v0, Lcom/oplus/keyguard/clock/digital/domain/model/logic/StyleConfigLogic;->ctx:Lcom/oplus/keyguard/clock/digital/domain/model/logic/RootLogicContext;\n\n"
        "    invoke-interface {v9}, Lcom/oplus/keyguard/clock/digital/domain/model/logic/RootLogicContext;->getViewState()Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;\n\n"
        "    move-result-object v9\n\n"
        "    move-object v10, v1\n\n"
        "    move-object v11, v8\n\n"
        "    move v12, v4\n\n"
        "    move v13, v3\n\n"
        "    invoke-direct {v0}, Lcom/oplus/keyguard/clock/digital/domain/model/logic/StyleConfigLogic;->getPluginContext()Landroid/content/Context;\n\n"
        "    move-result-object v14\n\n"
        "    invoke-static/range {v9 .. v14}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->processHandleDrag(Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;Lcom/oplus/keyguard/clock/digital/domain/intent/ClockViewRootIntent$HostHandleDragged;Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;IZLandroid/content/Context;)Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;\n\n"
        "    move-result-object v9\n\n"
        "    if-eqz v9, :cond_misans_keep_stock_drag\n\n"
        "    move-object v2, v9\n\n"
        "    invoke-virtual {v2}, Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;->getShowColon()Z\n\n"
        "    move-result v3\n\n"
        "    invoke-virtual {v2}, Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;->getPortTimeFontHeight()I\n\n"
        "    move-result v4\n\n"
        "    :cond_misans_keep_stock_drag\n"
        "    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/domain/intent/ClockViewRootIntent$HostHandleDragged;->getDeltaX()F\n"
    )
    txt = txt.replace(anchor, hook, 1)

    hdx_anchor = (
        "    invoke-virtual {v6, v3, v1}, Lcom/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics;->getHandleDragX(ZF)F\n\n"
        "    move-result v1\n"
    )
    assert txt.count(hdx_anchor) == 1
    hdx_rep = (
        hdx_anchor
        + "\n    invoke-static {v2, v1}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->filterHandleDragX(Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;F)F\n\n"
        "    move-result v1\n"
    )
    txt = txt.replace(hdx_anchor, hdx_rep, 1)

    sc_anchor = ".method public final setClockStyleConfig(Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;ZLjava/lang/String;Z)V\n"
    m_sc = re.search(re.escape(sc_anchor) + r"    \.registers \d+\n", txt)
    assert m_sc
    txt = (
        txt[: m_sc.end()]
        + "\n    invoke-static/range {p1 .. p1}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->syncActiveFromConfig(Lcom/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig;)V\n"
        + txt[m_sc.end() :]
    )
    open(path, "w", encoding="utf-8").write(txt)
    print("  [OK] Hooked StyleConfigLogic (HostHandleDragged + filterHandleDragX + setClockStyleConfig)")


def patch_clock_time_view(path: str):
    txt = open(path, "r", encoding="utf-8").read()
    anchor1 = (
        "    iget v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->configFontHeight:I\n\n"
        "    if-eq v0, p3, :cond_16\n\n"
        "    goto :goto_18\n\n"
        "    :cond_16\n"
    )
    assert anchor1 in txt
    rep1 = (
        "    iget v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->configFontHeight:I\n\n"
        "    if-eq v0, p3, :cond_16\n\n"
        "    goto :goto_18\n\n"
        "    :cond_16\n"
        "    invoke-static {p0, p1}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->hasWdthChangedForView(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;Ljava/lang/String;)Z\n\n"
        "    move-result v0\n\n"
        "    if-eqz v0, :cond_misans_wdth_same\n\n"
        "    goto :goto_18\n\n"
        "    :cond_misans_wdth_same\n"
    )
    txt = txt.replace(anchor1, rep1, 1)

    anchor2 = (
        "    invoke-static/range {v0 .. v6}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->applyFontStyle$default(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZIIILjava/lang/Object;)V\n\n"
        "    invoke-static {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->onImmediateUpdate(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V\n"
    )
    assert anchor2 in txt
    rep2 = (
        "    invoke-static/range {v0 .. v6}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->applyFontStyle$default(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZIIILjava/lang/Object;)V\n\n"
        "    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->configFamilyName:Ljava/lang/String;\n\n"
        "    invoke-static {p0, v0}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->recordAppliedWdthForView(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;Ljava/lang/String;)V\n\n"
        "    invoke-static {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->onImmediateUpdate(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V\n"
    )
    txt = txt.replace(anchor2, rep2, 1)

    ol_old = (
        ".method protected onLayout(ZIIII)V\n"
        "    .registers 6\n\n"
        "    invoke-super/range {p0 .. p5}, Landroid/widget/FrameLayout;->onLayout(ZIIII)V\n\n"
        "    invoke-static {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->onLayout(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V\n"
    )
    assert txt.count(ol_old) == 1
    ol_new = (
        ".method protected onLayout(ZIIII)V\n"
        "    .registers 7\n\n"
        "    invoke-super/range {p0 .. p5}, Landroid/widget/FrameLayout;->onLayout(ZIIII)V\n\n"
        "    invoke-static {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->onLayout(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V\n\n"
        "    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->configFamilyName:Ljava/lang/String;\n\n"
        "    invoke-static {p0, v0}, Lcom/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper;->onClockTimeLayout(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;Ljava/lang/String;)V\n"
    )
    open(path, "w", encoding="utf-8").write(txt.replace(ol_old, ol_new, 1))
    print("  [OK] Hooked ClockTimeView (initClockTypeFace + onLayout)")


def patch_digital_time_container(path: str):
    """Hook DigitalTimeContainer.onLayout to re-apply DigitalTimeView.offsetLeftAndRight before frame 0."""
    txt = open(path, "r", encoding="utf-8").read()
    assert ".method protected onLayout(" not in txt, "DigitalTimeContainer already defines onLayout!"
    method = """

.method protected onLayout(ZIIII)V
    .registers 6

    invoke-super/range {p0 .. p5}, Lcom/oplus/keyguard/clock/digital/widget/MyCustomizedFrameLayout;->onLayout(ZIIII)V

    invoke-static {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->onContainerLayout(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)V

    return-void
.end method
"""
    open(path, "w", encoding="utf-8").write(txt.rstrip() + method)
    print("  [OK] Hooked DigitalTimeContainer.onLayout -> MiSansColonOneKerningHelper.onContainerLayout (zero container.tx!)")


def build():
    assert os.path.isfile(LIVE_BASE), f"Missing stock APK: {LIVE_BASE}"
    assert os.path.isfile(FONT4_TTF), f"Missing Font #4 TTF: {FONT4_TTF}"
    assert os.path.isfile(FONT5_TTF), f"Missing Font #5 TTF: {FONT5_TTF}"

    env = dict(os.environ)
    os.makedirs(os.path.join(TMP_BUILD, "tmp"), exist_ok=True)
    env["TMPDIR"] = os.path.join(TMP_BUILD, "tmp")
    if JAVA_TMP_OPT:
        env["JAVA_TOOL_OPTIONS"] = JAVA_TMP_OPT

    if os.path.exists(TMP_BUILD):
        shutil.rmtree(TMP_BUILD)
    os.makedirs(os.path.join(TMP_BUILD, "tmp"), exist_ok=True)

    # [1/5] Compile MiSansFlexStretchHelper.java + MiSansColonOneKerningHelper.java -> d8 -> baksmali
    print("[1/5] Compiling MiSansFlexStretchHelper + MiSansColonOneKerningHelper...")
    src_dir = os.path.join(TMP_BUILD, "src")
    cls_dir = os.path.join(TMP_BUILD, "cls")
    dex_dir = os.path.join(TMP_BUILD, "helper_dex")
    hsmali_dir = os.path.join(TMP_BUILD, "helper_smali")
    os.makedirs(cls_dir, exist_ok=True)
    os.makedirs(dex_dir, exist_ok=True)

    for rel, code in STUBS.items():
        p = os.path.join(src_dir, rel)
        os.makedirs(os.path.dirname(p), exist_ok=True)
        open(p, "w", encoding="utf-8").write(code)
    hp = os.path.join(src_dir, "com/oplus/keyguard/clock/digital/util/ext/MiSansFlexStretchHelper.java")
    os.makedirs(os.path.dirname(hp), exist_ok=True)
    open(hp, "w", encoding="utf-8").write(HELPER_JAVA)
    kp = os.path.join(src_dir, "com/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper.java")
    os.makedirs(os.path.dirname(kp), exist_ok=True)
    open(kp, "w", encoding="utf-8").write(KERNING_HELPER_JAVA)

    jfiles = []
    for r, _, fs in os.walk(src_dir):
        for fn in fs:
            if fn.endswith(".java"):
                jfiles.append(os.path.join(r, fn))
    run(["javac", "--release", "17", "-cp", ANDROID_JAR, "-d", cls_dir] + sorted(jfiles), env=env)

    ext_pkg = os.path.join(cls_dir, "com/oplus/keyguard/clock/digital/util/ext")
    view_pkg = os.path.join(cls_dir, "com/oplus/keyguard/clock/digital/ui/view")
    hclasses = [
        os.path.join(ext_pkg, fn)
        for fn in sorted(os.listdir(ext_pkg))
        if fn.startswith("MiSansFlexStretchHelper") and fn.endswith(".class")
    ] + [
        os.path.join(view_pkg, fn)
        for fn in sorted(os.listdir(view_pkg))
        if fn.startswith("MiSansColonOneKerningHelper") and fn.endswith(".class")
    ]
    assert hclasses
    run([D8, "--min-api", "34", "--lib", ANDROID_JAR, "--output", dex_dir] + hclasses, env=env)
    run(BAKSMALI + ["d", os.path.join(dex_dir, "classes.dex"), "-o", hsmali_dir], env=env)

    # [2/5] Baksmali live base APK
    print("[2/5] Baksmaling stock KeyguardPersonalityClocks.apk...")
    with zipfile.ZipFile(LIVE_BASE, "r") as zf:
        zf.extract("classes.dex", TMP_BUILD)
        zf.extract("classes2.dex", TMP_BUILD)
    s1 = os.path.join(TMP_BUILD, "smali1")
    s2 = os.path.join(TMP_BUILD, "smali2")
    run(BAKSMALI + ["d", os.path.join(TMP_BUILD, "classes.dex"), "-o", s1], env=env)
    run(BAKSMALI + ["d", os.path.join(TMP_BUILD, "classes2.dex"), "-o", s2], env=env)

    apply_stage0(s1, s2)
    hsrc = os.path.join(hsmali_dir, "com/oplus/keyguard/clock/digital/util/ext")
    hdst = os.path.join(s2, "com/oplus/keyguard/clock/digital/util/ext")
    for fn in sorted(os.listdir(hsrc)):
        shutil.copy2(os.path.join(hsrc, fn), os.path.join(hdst, fn))
        print("  Bundled helper smali:", fn)

    ksrc = os.path.join(hsmali_dir, "com/oplus/keyguard/clock/digital/ui/view")
    kdst = os.path.join(s2, "com/oplus/keyguard/clock/digital/ui/view")
    for fn in sorted(os.listdir(kdst)):
        if fn.startswith("MiSansColonOneKerningHelper") and fn.endswith(".smali"):
            os.remove(os.path.join(kdst, fn))
    for fn in sorted(os.listdir(ksrc)):
        shutil.copy2(os.path.join(ksrc, fn), os.path.join(kdst, fn))
        print("  Bundled kerning helper smali:", fn)

    # [3/5] Apply surgical smali patches
    print("[3/5] Applying smali patches...")
    snap = snapshot_targets(s1, s2) if PATCH_DIR else None
    patch_common_utils(os.path.join(s1, "com/oplus/keyguard/clock/common/util/CommonUtils.smali"))
    patch_is_variable_font(os.path.join(s2, "com/oplus/keyguard/clock/digital/util/ext/DigitalClockStyleConfigCompatEx.smali"))
    patch_layout_transition_assembler(os.path.join(s2, "com/oplus/keyguard/clock/digital/ui/layouttransition/DigitalClockLayoutTransitionAssembler.smali"))
    patch_transition_started(os.path.join(s2, "com/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1$onTransitionStarted$1.smali"))
    patch_transition_ended(os.path.join(s2, "com/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1$onTransitionEnded$1.smali"))
    patch_transition_cancelled(os.path.join(s2, "com/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1.smali"))
    patch_font_typeface_cache(os.path.join(s2, "com/oplus/keyguard/clock/digital/util/FontTypefaceCache.smali"))
    patch_style_config_type_adapter(os.path.join(s2, "com/oplus/keyguard/clock/digital/config/DigitalClockStyleConfigTypeAdapter.smali"))
    patch_style_config(os.path.join(s2, "com/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig.smali"))
    patch_view_root_state(os.path.join(s2, "com/oplus/keyguard/clock/digital/domain/state/ClockViewRootState.smali"))
    patch_handle_layout_metrics(os.path.join(s2, "com/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics.smali"))
    patch_drag_layout_config_adapter(os.path.join(s2, "com/oplus/keyguard/clock/digital/util/ClockPositionDragLayoutConfigAdapter.smali"))
    patch_style_widget_ex(os.path.join(s2, "com/oplus/keyguard/clock/digital/util/ext/StyleWidgetExKt.smali"))
    patch_style_widget_logic(os.path.join(s2, "com/oplus/keyguard/clock/digital/domain/model/logic/StyleWidgetLogic.smali"))
    patch_keyguard_big_layout_handler(os.path.join(s2, "com/oplus/keyguard/clock/digital/ui/pipeline/handler/KeyguardBigViewLayoutHandler.smali"))
    patch_aod_layout_handler(os.path.join(s2, "com/oplus/keyguard/clock/digital/ui/pipeline/handler/AodViewLayoutHandler.smali"))
    patch_typeface_metrics_builder(os.path.join(s2, "com/oplus/keyguard/clock/digital/util/ext/ClockTypeFaceMetricsBuilderEx.smali"))
    patch_text_font_height_util(os.path.join(s2, "com/oplus/keyguard/clock/digital/util/TextFontHeightUtil.smali"))
    patch_digital_clock_impl(os.path.join(s2, "com/oplus/keyguard/clock/digital/DigitalClockImpl.smali"))
    patch_style_config_logic(os.path.join(s2, "com/oplus/keyguard/clock/digital/domain/model/logic/StyleConfigLogic.smali"))
    patch_clock_time_view(os.path.join(s2, "com/oplus/keyguard/clock/digital/ui/view/ClockTimeView.smali"))
    patch_digital_time_container(os.path.join(s2, "com/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer.smali"))

    if PATCH_DIR:
        write_patches(snap, s1, s2)
    # [4/5] Assemble dex & repack APK
    print("[4/5] Assembling dex & repacking APK...")
    dex1_new = os.path.join(TMP_BUILD, "classes_new.dex")
    dex2_new = os.path.join(TMP_BUILD, "classes2_new.dex")
    run(SMALI + ["a", "--api", "35", s1, "-o", dex1_new], env=env)
    run(SMALI + ["a", "--api", "35", s2, "-o", dex2_new], env=env)

    raw_apk = os.path.join(TMP_BUILD, "kpc_raw.apk")
    aligned_apk = os.path.join(TMP_BUILD, "kpc_aligned.apk")

    replacements = {
        "classes.dex": (dex1_new, zipfile.ZIP_STORED),
        "classes2.dex": (dex2_new, zipfile.ZIP_STORED),
        f"assets/fonts/tunable/{FONT4_BASENAME}": (FONT4_TTF, zipfile.ZIP_DEFLATED),
    }
    font5_entry = f"assets/fonts/tunable/{FONT5_BASENAME}"
    wrote_font5 = False

    with zipfile.ZipFile(LIVE_BASE, "r") as zin, zipfile.ZipFile(raw_apk, "w") as zout:
        for info in zin.infolist():
            fn = info.filename
            if fn.startswith("META-INF/") and (
                fn.endswith((".SF", ".RSA", ".DSA", ".EC", ".MF"))
                or fn == "META-INF/MANIFEST.MF"
            ):
                continue
            if fn in replacements:
                src_p, ctype = replacements[fn]
                zi = zipfile.ZipInfo(fn, date_time=(2009, 1, 1, 0, 0, 0))
                zi.compress_type = ctype
                zout.writestr(zi, open(src_p, "rb").read())
            elif fn == font5_entry:
                zi = zipfile.ZipInfo(fn, date_time=(2009, 1, 1, 0, 0, 0))
                zi.compress_type = zipfile.ZIP_DEFLATED
                zout.writestr(zi, open(FONT5_TTF, "rb").read())
                wrote_font5 = True
            else:
                zi = zipfile.ZipInfo(fn, date_time=info.date_time)
                zi.compress_type = info.compress_type
                zi.external_attr = info.external_attr
                zout.writestr(zi, zin.read(fn))
        font4_entry = f"assets/fonts/tunable/{FONT4_BASENAME}"
        if font4_entry not in zin.namelist():
            zi4 = zipfile.ZipInfo(font4_entry, date_time=(2009, 1, 1, 0, 0, 0))
            zi4.compress_type = zipfile.ZIP_DEFLATED
            zout.writestr(zi4, open(FONT4_TTF, "rb").read())
        if not wrote_font5:
            zi5 = zipfile.ZipInfo(font5_entry, date_time=(2009, 1, 1, 0, 0, 0))
            zi5.compress_type = zipfile.ZIP_DEFLATED
            zout.writestr(zi5, open(FONT5_TTF, "rb").read())

    # [5/5] 16KB zipalign & V1/V2/V3 signing via apksigner.jar
    print("[5/5] 16KB zipalign & V1/V2/V3 signing via apksigner.jar...")
    run([ZIPALIGN, "-f", "-P", "16", "4", raw_apk, aligned_apk], env=env)
    run([
        "java", "-Xmx1024M", *([JAVA_TMP_OPT] if JAVA_TMP_OPT else []),
        "-jar", APKSIGNER_JAR, "sign",
        *SIGN_ARGS,
        "--min-sdk-version", "23",
        "--v1-signing-enabled", "true",
        "--v2-signing-enabled", "true",
        "--v3-signing-enabled", "true",
        "--out", OUT_SIGNED,
        aligned_apk,
    ], env=env)
    run([
        "java", "-Xmx1024M", *([JAVA_TMP_OPT] if JAVA_TMP_OPT else []),
        "-jar", APKSIGNER_JAR, "verify", "--verbose", "--min-sdk-version", "21", OUT_SIGNED,
    ], env=env)
    run([ZIPALIGN, "-c", "-P", "16", "4", OUT_SIGNED], env=env)
    idsig = OUT_SIGNED + ".idsig"
    if os.path.exists(idsig):
        os.remove(idsig)

    with zipfile.ZipFile(LIVE_BASE, "r") as z0, zipfile.ZipFile(OUT_SIGNED, "r") as z1:
        svc0 = sorted(n for n in z0.namelist() if n.startswith("META-INF/services/"))
        svc1 = sorted(n for n in z1.namelist() if n.startswith("META-INF/services/"))
        assert svc0 == svc1, f"META-INF/services mismatch: {svc0} vs {svc1}"
        raw_bytes = open(OUT_SIGNED, "rb").read()
        for info in z1.infolist():
            if info.filename.endswith(".so"):
                assert info.compress_type == zipfile.ZIP_STORED, f"{info.filename} compressed!"
                lh = info.header_offset
                fname_len, extra_len = struct.unpack_from("<HH", raw_bytes, lh + 26)
                data_off = lh + 30 + fname_len + extra_len
                assert data_off % 16384 == 0, f"{info.filename} misaligned: off={data_off}"
                print(f"  [SO-16KB OK] {info.filename} off={data_off} mod16384=0 size={info.file_size}")
        for fn in (f"assets/fonts/tunable/{FONT4_BASENAME}", f"assets/fonts/tunable/{FONT5_BASENAME}", "resources.arsc", "classes.dex", "classes2.dex"):
            inf = z1.getinfo(fn)
            print(f"  [ENTRY] {fn:56s} size={inf.file_size:9d} comp={inf.compress_type}")
    print(f"SUCCESS: {OUT_SIGNED} ({os.path.getsize(OUT_SIGNED)} B, sha256={sha256_file(OUT_SIGNED)[:16]})")




PATCH_TARGETS = [('s1', 'com/oplus/keyguard/clock/common/util/CommonUtils.smali'), ('s2', 'com/oplus/keyguard/clock/digital/util/ext/DigitalClockStyleConfigCompatEx.smali'), ('s2', 'com/oplus/keyguard/clock/digital/ui/layouttransition/DigitalClockLayoutTransitionAssembler.smali'), ('s2', 'com/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1$onTransitionStarted$1.smali'), ('s2', 'com/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1$onTransitionEnded$1.smali'), ('s2', 'com/oplus/keyguard/clock/digital/ui/pipeline/handler/SceneTransitionHandler$runSceneLayoutTransition$sessionObserver$1.smali'), ('s2', 'com/oplus/keyguard/clock/digital/util/FontTypefaceCache.smali'), ('s2', 'com/oplus/keyguard/clock/digital/config/DigitalClockStyleConfigTypeAdapter.smali'), ('s2', 'com/oplus/keyguard/clock/digital/config/DigitalClockStyleConfig.smali'), ('s2', 'com/oplus/keyguard/clock/digital/domain/state/ClockViewRootState.smali'), ('s2', 'com/oplus/keyguard/clock/digital/util/ext/DigitalClockHandleLayoutMetrics.smali'), ('s2', 'com/oplus/keyguard/clock/digital/util/ClockPositionDragLayoutConfigAdapter.smali'), ('s2', 'com/oplus/keyguard/clock/digital/util/ext/StyleWidgetExKt.smali'), ('s2', 'com/oplus/keyguard/clock/digital/domain/model/logic/StyleWidgetLogic.smali'), ('s2', 'com/oplus/keyguard/clock/digital/ui/pipeline/handler/KeyguardBigViewLayoutHandler.smali'), ('s2', 'com/oplus/keyguard/clock/digital/ui/pipeline/handler/AodViewLayoutHandler.smali'), ('s2', 'com/oplus/keyguard/clock/digital/util/ext/ClockTypeFaceMetricsBuilderEx.smali'), ('s2', 'com/oplus/keyguard/clock/digital/util/TextFontHeightUtil.smali'), ('s2', 'com/oplus/keyguard/clock/digital/DigitalClockImpl.smali'), ('s2', 'com/oplus/keyguard/clock/digital/domain/model/logic/StyleConfigLogic.smali'), ('s2', 'com/oplus/keyguard/clock/digital/ui/view/ClockTimeView.smali'), ('s2', 'com/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer.smali')]
STAGE0_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "stage0")
_LINE_DIRECTIVE = re.compile(r"^\s*\.line \d+\s*$")


def apply_unified_diff(lines, diff_lines, name):
    """Apply one unified diff to a list of lines; every context/removed line must match exactly."""
    out, i, k = [], 0, 0
    while k < len(diff_lines) and not diff_lines[k].startswith("@@"):
        k += 1
    while k < len(diff_lines):
        mh = re.match(r"@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@", diff_lines[k])
        if not mh:
            raise SystemExit(f"{name}: bad hunk header {diff_lines[k]!r}")
        old_start, old_len = int(mh.group(1)), int(mh.group(2) or "1")
        start = old_start - 1 if old_len else old_start
        if start < i:
            raise SystemExit(f"{name}: overlapping hunks")
        out.extend(lines[i:start])
        i = start
        k += 1
        while k < len(diff_lines) and not diff_lines[k].startswith("@@"):
            tag, text = diff_lines[k][:1], diff_lines[k][1:]
            if tag in (" ", "-"):
                if i >= len(lines) or lines[i] != text:
                    raise SystemExit(f"{name}: stock APK does not match (line {i + 1}); is it ColorOS 17 KeyguardPersonalityClocks?")
                if tag == " ":
                    out.append(text)
                i += 1
            elif tag == "+":
                out.append(text)
            k += 1
    out.extend(lines[i:])
    return out


def apply_stage0(s1, s2):
    """Stage 0: bring a stock APK up to the MiSans-ready base (Font #4 slot, colon kerning helper, ...).

    Skipped automatically when the input already contains it.
    """
    cu = os.path.join(s1, "com/oplus/keyguard/clock/common/util/CommonUtils.smali")
    if "getDigitalFontsWithMiSans" in open(cu, encoding="utf-8").read():
        print("  Stage 0: input already MiSans-ready, skipping")
        return
    roots = {"classes": s1, "classes2": s2}
    # The MiSans-ready base was assembled without .line debug info; match it so every anchor lines up.
    stripped = 0
    for root in (s1, s2):
        for r, _, fs in os.walk(root):
            for fn in fs:
                if fn.endswith(".smali"):
                    p = os.path.join(r, fn)
                    src = open(p, encoding="utf-8").read().splitlines(keepends=True)
                    kept = [l for l in src if not _LINE_DIRECTIVE.match(l)]
                    if len(kept) != len(src):
                        open(p, "w", encoding="utf-8").writelines(kept)
                        stripped += 1
    print(f"  Stage 0: removed .line debug info from {stripped} smali files")
    patches = sorted(f for f in os.listdir(STAGE0_DIR) if f.endswith(".patch"))
    for pf in patches:
        diff = open(os.path.join(STAGE0_DIR, pf), encoding="utf-8").read().splitlines(keepends=True)
        target = next(l for l in diff if l.startswith("+++ "))[4:].strip()
        assert target.startswith("b/")
        dexname, rel = target[2:].split("/", 1)
        path = os.path.join(roots[dexname], rel)
        src = open(path, encoding="utf-8").read().splitlines(keepends=True)
        with open(path, "w", encoding="utf-8") as f:
            f.writelines(apply_unified_diff(src, diff, pf))
    new_root = os.path.join(STAGE0_DIR, "new")
    added = 0
    for r, _, fs in os.walk(new_root):
        for fn in fs:
            rel = os.path.relpath(os.path.join(r, fn), new_root)
            dexname, sub = rel.split(os.sep, 1)
            dst = os.path.join(roots[dexname], sub)
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copy2(os.path.join(r, fn), dst)
            added += 1
    print(f"  Stage 0: applied {len(patches)} base patches, added {added} classes")


def snapshot_targets(s1, s2):
    roots = {"s1": s1, "s2": s2}
    return {(r, rel): open(os.path.join(roots[r], rel), encoding="utf-8").read() for r, rel in PATCH_TARGETS}


def write_patches(snap, s1, s2):
    import difflib
    roots = {"s1": s1, "s2": s2}
    dexname = {"s1": "classes", "s2": "classes2"}
    os.makedirs(PATCH_DIR, exist_ok=True)
    for (r, rel), before in snap.items():
        after = open(os.path.join(roots[r], rel), encoding="utf-8").read()
        diff = difflib.unified_diff(before.splitlines(True), after.splitlines(True),
                                    f"a/{dexname[r]}/{rel}", f"b/{dexname[r]}/{rel}")
        name = os.path.basename(rel).replace(".smali", ".patch")
        with open(os.path.join(PATCH_DIR, f"{dexname[r]}__{name}"), "w", encoding="utf-8") as f:
            f.writelines(diff)
    print(f"  Wrote {len(snap)} .patch files to {PATCH_DIR}")


def tool_cmd(value, name):
    """A .jar path -> ['java', '-jar', jar]; anything else is split as a command line."""
    if value.endswith(".jar"):
        return ["java", "-jar", value]
    if os.path.exists(value):
        return [value]
    cmd = shlex.split(value)
    if not cmd:
        sys.exit(f"--{name} is empty")
    return cmd


def make_local_keystore(path):
    """Create a self-signed PKCS#12 key for local builds; password stored next to it."""
    pw_file = path + ".pass"
    if not os.path.exists(path):
        import secrets
        pw = secrets.token_urlsafe(18)
        subprocess.run(["keytool", "-genkeypair", "-keystore", path, "-storetype", "PKCS12",
                        "-storepass", pw, "-alias", "misans-flex", "-keyalg", "RSA", "-keysize", "4096",
                        "-validity", "10000", "-dname", "CN=MiSans Flex local build"],
                       check=True, stdout=subprocess.DEVNULL)
        with open(pw_file, "w") as f:
            f.write(pw + "\n")
        os.chmod(pw_file, 0o600)
        print(f"  Created local signing key {path} (password in {pw_file})")
    return ["--ks", path, "--ks-pass", f"file:{pw_file}", "--ks-key-alias", "misans-flex"]


def adapt_fonts(rounded_src, square_src, out_dir):
    here = os.path.dirname(os.path.abspath(__file__))
    script = os.path.join(here, "adapt_misans_fonts.py")
    subprocess.run([sys.executable, script, "--rounded", rounded_src, "--square", square_src,
                    "--out-dir", out_dir], check=True)
    return (os.path.join(out_dir, FONT4_BASENAME), os.path.join(out_dir, FONT5_BASENAME))


def configure(a):
    global LIVE_BASE, FONT4_TTF, FONT5_TTF, OUT_SIGNED, TMP_BUILD, ANDROID_JAR, APKSIGNER_JAR
    global ZIPALIGN, D8, BAKSMALI, SMALI, SIGN_ARGS, JAVA_TMP_OPT, PATCH_DIR
    LIVE_BASE = os.path.abspath(a.input)
    OUT_SIGNED = os.path.abspath(a.out)
    TMP_BUILD = os.path.abspath(a.work_dir)
    bt = os.path.abspath(a.build_tools)
    ZIPALIGN = os.path.join(bt, "zipalign")
    D8 = os.path.join(bt, "d8")
    APKSIGNER_JAR = os.path.join(bt, "lib", "apksigner.jar")
    ANDROID_JAR = os.path.abspath(a.android_jar)
    BAKSMALI = tool_cmd(a.baksmali, "baksmali")
    SMALI = tool_cmd(a.smali, "smali")
    JAVA_TMP_OPT = f"-Djava.io.tmpdir={a.java_tmpdir}" if a.java_tmpdir else None
    PATCH_DIR = os.path.abspath(a.emit_patches) if a.emit_patches else None
    os.makedirs(os.path.dirname(OUT_SIGNED) or ".", exist_ok=True)
    if a.fonts_dir:
        FONT4_TTF = os.path.join(a.fonts_dir, FONT4_BASENAME)
        FONT5_TTF = os.path.join(a.fonts_dir, FONT5_BASENAME)
    elif a.misans_rounded and a.misans_square:
        FONT4_TTF, FONT5_TTF = adapt_fonts(a.misans_rounded, a.misans_square,
                                           os.path.join(os.path.dirname(OUT_SIGNED) or ".", "fonts"))
    else:
        sys.exit("Give --fonts-dir (adapted fonts) or --misans-rounded + --misans-square (source fonts).")
    if a.ks:
        SIGN_ARGS = ["--ks", a.ks, "--ks-pass", a.ks_pass, "--ks-key-alias", a.ks_alias]
        if a.key_pass:
            SIGN_ARGS += ["--key-pass", a.key_pass]
    else:
        SIGN_ARGS = make_local_keystore(os.path.join(os.path.dirname(OUT_SIGNED) or ".", "misans-flex-local.p12"))
    for p, what in ((ZIPALIGN, "zipalign"), (D8, "d8"), (APKSIGNER_JAR, "apksigner.jar"), (ANDROID_JAR, "android.jar")):
        if not os.path.exists(p):
            sys.exit(f"Missing {what}: {p}")


def parse_args(argv=None):
    ap = argparse.ArgumentParser(description="Patch a stock ColorOS 17 KeyguardPersonalityClocks.apk with MiSans Flex clocks.")
    ap.add_argument("--input", "-i", required=True, help="stock KeyguardPersonalityClocks.apk (ColorOS 17)")
    ap.add_argument("--out", "-o", default="out/KeyguardPersonalityClocks_patched.apk", help="output APK")
    g = ap.add_argument_group("fonts (pick one)")
    g.add_argument("--fonts-dir", help=f"folder holding {FONT4_BASENAME} and {FONT5_BASENAME}")
    g.add_argument("--misans-rounded", help="source MiSansRoundedF.ttf (adapted automatically)")
    g.add_argument("--misans-square", help="source MiSansSquareF.ttf (adapted automatically)")
    t = ap.add_argument_group("tools")
    t.add_argument("--build-tools", required=True, help="Android SDK build-tools dir (has d8, zipalign, lib/apksigner.jar)")
    t.add_argument("--android-jar", required=True, help="platforms/android-35 (or newer)/android.jar")
    t.add_argument("--baksmali", default="baksmali", help="baksmali command or .jar")
    t.add_argument("--smali", default="smali", help="smali command or .jar")
    t.add_argument("--work-dir", default="build", help="scratch folder (wiped on each run)")
    t.add_argument("--java-tmpdir", help="java.io.tmpdir for Java tools")
    s = ap.add_argument_group("signing (default: a local self-signed key is created)")
    s.add_argument("--ks", help="keystore (.p12/.jks)")
    s.add_argument("--ks-pass", default="stdin", help="apksigner password spec, e.g. pass:..., env:VAR, file:path")
    s.add_argument("--ks-alias", help="key alias in the keystore")
    s.add_argument("--key-pass", help="key password spec if different from --ks-pass")
    ap.add_argument("--emit-patches", help="also write unified .patch files of every smali change here")
    a = ap.parse_args(argv)
    if a.ks and not a.ks_alias:
        ap.error("--ks needs --ks-alias")
    return a


def main(argv=None):
    configure(parse_args(argv))
    build()


if __name__ == "__main__":
    main()
