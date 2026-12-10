package com.oplus.keyguard.clock.digital.util.ext;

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
