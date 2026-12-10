#!/usr/bin/env python3
"""Adapt HyperOS MiSansRoundedF.ttf (Font #4) & MiSansSquareF.ttf (Font #5) to ColorOS 17
v9.8 Sprint 2 3-axis tunable variable clock font spec:
  - unitsPerEm = 1000 (MiSansSquareF.ttf rescaled cleanly from UPM=6666 -> 1000)
  - fvar axes:
      'wght': min=1.0,  default=1000.0, max=1000.0  (mapped via avar to MiSans [150..700])
      'HGHT': min=1.0,  default=1000.0, max=1470.0
              * [1..1000]    -> 100% identical to v2 (748..4201 UPM, matching OPPOSans4.0.ttf 1:1)
              * [1000..1200] -> native Xiaomi HGHT 81.7..100.0 (4201..4900 UPM)
              * [1200..1470] -> pure vertical stem extension (4900..5840 UPM, exact 0.748 + 0.003462*h!)
                                enabling true 'super lonjong' Format 1 down to 2.5% above shortcuts
                                with ZERO stroke bloat and full horizontal stretch headroom!
      'wdth': min=10.0, default=10.0,   max=100.0   (LIVE proportional rubber width on 0-9; ZEROED on ':' & '.'!)
  - Vertical metrics:
      hhea: ascent=700, descent=-5250, lineGap=0 (ascent=700 locked -> 0 px Lock->Home top shift;
            descent=-5250 gives generous clearance below yMin ~ -5167 so HGHT=1470 NEVER clips!)
  - cmap codepoints: space (0x20), nbsp (0xA0), period (0x2E), '0'-'9', ':'
"""

import array
import copy
import os
import sys


from fontTools.otlLib.builder import buildStatTable
from fontTools.subset import Options, Subsetter
from fontTools.ttLib import TTFont, newTable
from fontTools.ttLib.tables import ttProgram
from fontTools.ttLib.tables._f_v_a_r import NamedInstance
from fontTools.ttLib.tables._g_l_y_f import Glyph, GlyphCoordinates
from fontTools.varLib.instancer import instantiateVariableFont

FONT_SPECS = [
    {
        "src": None,  # --rounded
        "out": "MiSansRoundedF_OPPOSans4.0.ttf",
        "family": "MiSans Rounded Flex",
        "psname": "MiSansRoundedFlex",
        "version": "3.000;MiSansRoundedFlex-ColorOS17-3Axis-SuperTall",
    },
    {
        "src": None,  # --square
        "out": "MiSansSquareF_OPPOSans4.0.ttf",
        "family": "MiSans Square Flex",
        "psname": "MiSansSquareFlex",
        "version": "3.000;MiSansSquareFlex-ColorOS17-3Axis-SuperTall",
    },
]

WDTH_MIN_SRC = 10.0
WDTH_MAX_SRC = 100.0
HGHT_MIN_SRC = 10.0
HGHT_DEF_SRC = 81.7
HGHT_MAX_SRC = 100.0
WGHT_MIN_SRC = 150.0
WGHT_MAX_SRC = 700.0

OPPO_H_MIN = 748.0
OPPO_H_DEF = 4201.0
HGHT_USER_MAX = 1560.0
OPPO_H_MAX = 748.0 + 3.462 * HGHT_USER_MAX  # 6148.72 UPM -> exact linear ColorOS TextFontHeightUtil formula!
TARGET_YMAX = 673
TARGET_DESCENT = -5600


def rescale_upm_to_1000(f: TTFont):
    old_upm = f["head"].unitsPerEm
    if old_upm == 1000:
        return
    sc = 1000.0 / float(old_upm)
    print(f"    Rescaling UPM {old_upm} -> 1000 (scale={sc:.6f})...")

    for tbl in ("cvt ", "fpgm", "prep", "cvar", "gasp", "hdmx", "VDMX", "LTSH"):
        if tbl in f:
            del f[tbl]

    glyf = f["glyf"]
    hmtx = f["hmtx"]
    gvar = f["gvar"]

    for gname in f.getGlyphOrder():
        g = glyf[gname]
        if g.isComposite():
            for comp in g.components:
                comp.x = int(round(getattr(comp, "x", 0) * sc))
                comp.y = int(round(getattr(comp, "y", 0) * sc))
            g.program = ttProgram.Program()
        elif g.numberOfContours > 0:
            coords, endPts, flags = g.getCoordinates(glyf)
            scaled = GlyphCoordinates([(int(round(x * sc)), int(round(y * sc))) for x, y in coords])
            g.coordinates = scaled
            g.program = ttProgram.Program()
            g.recalcBounds(glyf)
        adv, lsb = hmtx[gname]
        hmtx[gname] = (int(round(adv * sc)), int(round(lsb * sc)))

        n_pts = len(g.components) if g.isComposite() else (len(g.coordinates) if g.numberOfContours > 0 else 0)
        total_pts = n_pts + 4
        new_tvs = []
        for tv in gvar.variations.get(gname, []):
            if tv.coordinates is not None:
                c_list = list(tv.coordinates)
                if len(c_list) > total_pts:
                    c_list = c_list[:total_pts]
                elif len(c_list) < total_pts:
                    c_list.extend([None] * (total_pts - len(c_list)))
                tv.coordinates = [
                    None if pt is None else (int(round(pt[0] * sc)), int(round(pt[1] * sc)))
                    for pt in c_list
                ]
            new_tvs.append(tv)
        gvar.variations[gname] = new_tvs

    f["head"].unitsPerEm = 1000


def strip_wdth_variations_on_glyph(f: TTFont, gname: str):
    gvar = f["gvar"]
    kept = []
    for tv in gvar.variations.get(gname, []):
        w_ax = tv.axes.get("wdth")
        if w_ax is not None and any(abs(v) > 1e-6 for v in w_ax):
            continue
        kept.append(tv)
    gvar.variations[gname] = kept


def extend_positive_hght_stem(f: TTFont, target_h_max: float):
    """Scale positive-side HGHT gvar deltas (default=81.7 -> max=100.0) smoothly so max reaches target_h_max.
    Because MiSans's HGHT variation above 50 is pure vertical stem translation (dx=0, constant stroke/curves),
    scaling positive-HGHT tuples preserves exact stroke weight, corner radii, and width while unlocking true
    super-lonjong height up to target_h_max (~5837 UPM)!
    """
    h_def = measure_height(f, HGHT_DEF_SRC)
    h_native_max = measure_height(f, HGHT_MAX_SRC)
    delta_native = h_native_max - h_def
    delta_target = target_h_max - h_def
    scale_pos = delta_target / delta_native
    print(f"    Extending HGHT>def pure-vertical stem: def={h_def:.1f} nativeMax={h_native_max:.1f} -> targetMax={target_h_max:.1f} (factor={scale_pos:.4f}x)")

    gvar = f["gvar"]
    scaled_tuples = 0
    for gname, tvs in gvar.variations.items():
        for tv in tvs:
            h_ax = tv.axes.get("HGHT")
            if h_ax is None:
                continue
            # h_ax is (min, peak, max) in normalized [-1..1]; positive-side tuples have peak > 0
            if h_ax[1] > 1e-6 and tv.coordinates is not None:
                new_coords = []
                for pt in tv.coordinates:
                    if pt is None:
                        new_coords.append(None)
                    else:
                        # Only scale vertical delta (dy); keep horizontal delta (dx) untouched so width never drifts!
                        new_coords.append((pt[0], int(round(pt[1] * scale_pos))))
                tv.coordinates = new_coords
                scaled_tuples += 1
    print(f"    Scaled {scaled_tuples} positive-HGHT gvar tuple(s).")


def measure_height(font_template: TTFont, h_src: float, w_src: float = 400.0) -> float:
    f = copy.deepcopy(font_template)
    inst = instantiateVariableFont(f, {"wght": w_src, "HGHT": h_src, "wdth": WDTH_MIN_SRC}, inplace=True)
    g0 = inst["glyf"]["zero"]
    g0.recalcBounds(inst["glyf"])
    return float(g0.yMax - g0.yMin)


def build_hght_avar_segments(font_3axis: TTFont) -> dict[float, float]:
    # Negative side: [1..1000] maps u in [-1..0] -> source [10..81.7] (v in [-1..0])
    # Positive side: [1000..1470] maps u in [0..+1] -> source [81.7..100.0] (v in [0..+1])
    neg_samples = [10.0, 12.0, 15.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, HGHT_DEF_SRC]
    neg_vals = [(hs, measure_height(font_3axis, hs)) for hs in neg_samples]
    pos_samples = [HGHT_DEF_SRC, 86.0, 91.0, 96.0, HGHT_MAX_SRC]
    pos_vals = [(hs, measure_height(font_3axis, hs)) for hs in pos_samples]

    def invert_curve(vals, target_h: float) -> float:
        if target_h <= vals[0][1]:
            return vals[0][0]
        if target_h >= vals[-1][1]:
            return vals[-1][0]
        for (x0, y0), (x1, y1) in zip(vals, vals[1:]):
            if y0 <= target_h <= y1:
                t = (target_h - y0) / (y1 - y0) if y1 != y0 else 0.0
                return x0 + t * (x1 - x0)
        return vals[-1][0]

    seg = {-1.0: -1.0, 0.0: 0.0, 1.0: 1.0}
    for hu in [1.0, 20.0, 50.0, 100.0, 200.0, 350.0, 500.0, 650.0, 800.0, 900.0, 1000.0]:
        u = (hu - 1000.0) / 999.0
        target_h = OPPO_H_MIN + ((hu - 1.0) / 999.0) * (OPPO_H_DEF - OPPO_H_MIN)
        h_src = invert_curve(neg_vals, target_h)
        v = (h_src - HGHT_DEF_SRC) / (HGHT_DEF_SRC - HGHT_MIN_SRC)
        seg[round(u, 6)] = round(v, 6)

    for hu in [1050.0, 1120.0, 1200.0, 1300.0, 1380.0, HGHT_USER_MAX]:
        u = (hu - 1000.0) / (HGHT_USER_MAX - 1000.0)
        target_h = OPPO_H_DEF + ((hu - 1000.0) / (HGHT_USER_MAX - 1000.0)) * (OPPO_H_MAX - OPPO_H_DEF)
        h_src = invert_curve(pos_vals, target_h)
        v = (h_src - HGHT_DEF_SRC) / (HGHT_MAX_SRC - HGHT_DEF_SRC)
        seg[round(u, 6)] = round(v, 6)

    seg[-1.0] = -1.0
    seg[0.0] = 0.0
    seg[1.0] = 1.0
    return dict(sorted(seg.items()))


def build_wght_avar_segments() -> dict[float, float]:
    pairs = [
        (1.0, 150.0),
        (100.0, 165.0),
        (250.0, 235.0),
        (400.0, 330.0),
        (600.0, 475.0),
        (700.0, 540.0),
        (850.0, 625.0),
        (1000.0, 700.0),
    ]
    seg = {}
    for wu, ws in pairs:
        u = (wu - 1000.0) / 999.0
        v = (ws - WGHT_MAX_SRC) / (WGHT_MAX_SRC - WGHT_MIN_SRC)
        seg[round(u, 6)] = round(v, 6)
    seg[-1.0] = -1.0
    seg[0.0] = 0.0
    seg[1.0] = 1.0
    return dict(sorted(seg.items()))


def shift_glyph_y(glyf_table, gname: str, dy: int):
    g = glyf_table[gname]
    if g.isComposite():
        for comp in g.components:
            tr = getattr(comp, "transform", None)
            sy = tr[1][1] if tr is not None else 1.0
            # Referenced simple glyph already shifted by dy -> transformed shift is sy*dy;
            # add (1 - sy)*dy so the composite output shifts by exactly +dy!
            comp.y = int(round(getattr(comp, "y", 0) + (1.0 - sy) * dy))
    elif g.numberOfContours > 0:
        coords, endPts, flags = g.getCoordinates(glyf_table)
        for i in range(len(coords)):
            x, y = coords[i]
            coords[i] = (x, y + dy)
        g.coordinates = coords
    g.recalcBounds(glyf_table)


def shift_glyph_x(glyf_table, hmtx_table, gname: str, dx: int):
    g = glyf_table[gname]
    if g.isComposite():
        for comp in g.components:
            tr = getattr(comp, "transform", None)
            sx = tr[0][0] if tr is not None else 1.0
            comp.x = int(round(getattr(comp, "x", 0) + (1.0 - sx) * dx))
    elif g.numberOfContours > 0:
        coords, endPts, flags = g.getCoordinates(glyf_table)
        for i in range(len(coords)):
            x, y = coords[i]
            coords[i] = (x + dx, y)
        g.coordinates = coords
    g.recalcBounds(glyf_table)
    adv, lsb = hmtx_table[gname]
    hmtx_table[gname] = (adv, g.xMin if g.numberOfContours != 0 else lsb + dx)


def add_missing_clock_glyphs(f: TTFont):
    go = f.getGlyphOrder()
    glyf = f["glyf"]
    hmtx = f["hmtx"]
    gvar = f["gvar"]

    if "space" not in go:
        go.append("space")
        g_sp = Glyph()
        g_sp.numberOfContours = 0
        glyf["space"] = g_sp
        hmtx["space"] = (302, 0)
        gvar.variations["space"] = []
    else:
        hmtx["space"] = (302, 0)

    if "period" not in go:
        go.append("period")
        colon = glyf["colon"]
        g_per = Glyph()
        if not colon.isComposite() and colon.numberOfContours >= 2:
            coords, endPts, flags = colon.getCoordinates(glyf)
            c0_end = endPts[0]
            c0_pts = list(coords[: c0_end + 1])
            c1_pts = list(coords[c0_end + 1 : endPts[1] + 1])
            c0_avg_y = sum(p[1] for p in c0_pts) / len(c0_pts)
            c1_avg_y = sum(p[1] for p in c1_pts) / len(c1_pts)
            if c0_avg_y < c1_avg_y:
                start_i, end_i = 0, c0_end + 1
            else:
                start_i, end_i = c0_end + 1, endPts[1] + 1
            g_per.numberOfContours = 1
            g_per.coordinates = GlyphCoordinates(coords[start_i:end_i])
            g_per.flags = array.array("B", flags[start_i:end_i])
            g_per.endPtsOfContours = [end_i - start_i - 1]
            g_per.program = copy.deepcopy(colon.program)
            g_per.recalcBounds(glyf)
            per_vars = []
            for tv in gvar.variations.get("colon", []):
                tv2 = copy.deepcopy(tv)
                if tv2.coordinates is not None:
                    c_slice = tv2.coordinates[start_i:end_i]
                    phantoms = tv2.coordinates[-4:]
                    tv2.coordinates = c_slice + phantoms
                per_vars.append(tv2)
            gvar.variations["period"] = per_vars
        else:
            g_per.numberOfContours = 0
            gvar.variations["period"] = []
        glyf["period"] = g_per
        hmtx["period"] = hmtx["colon"]

    f.setGlyphOrder(go)
    for st in f["cmap"].tables:
        if st.isUnicode():
            st.cmap[0x0020] = "space"
            st.cmap[0x00A0] = "space"
            st.cmap[0x002E] = "period"


def adapt_one(spec: dict):
    src = spec["src"]
    out = spec["out"]
    print(f"\n=== Adapting v3 {os.path.basename(src)} -> {os.path.basename(out)} ===")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    f = TTFont(src)

    for g in f.getGlyphOrder():
        f["gvar"].variations.setdefault(g, [])
    opts = Options()
    opts.glyph_names = True
    opts.layout_features = []
    opts.notdef_outline = True
    opts.name_IDs = "*"
    subsetter = Subsetter(options=opts)
    subsetter.populate(unicodes=[0x20, 0xA0] + [ord(c) for c in "0123456789:"])
    subsetter.subset(f)

    for tbl in ("DSIG", "GSUB", "GPOS"):
        if tbl in f:
            del f[tbl]

    rescale_upm_to_1000(f)

    # Keep ALL 3 axes alive AND retain full native HGHT [10, default=81.7, max=100.0]!
    instantiateVariableFont(
        f,
        {
            "wght": (WGHT_MIN_SRC, WGHT_MAX_SRC, WGHT_MAX_SRC),
            "HGHT": (HGHT_MIN_SRC, HGHT_DEF_SRC, HGHT_MAX_SRC),
            "wdth": (WDTH_MIN_SRC, WDTH_MIN_SRC, WDTH_MAX_SRC),
        },
        inplace=True,
    )
    for g in f.getGlyphOrder():
        f["gvar"].variations.setdefault(g, [])

    # Freeze ':' across wdth
    strip_wdth_variations_on_glyph(f, "colon")

    # Extend positive-HGHT pure-vertical stem smoothly up to OPPO_H_MAX (5837 UPM @ HGHT=1470)!
    extend_positive_hght_stem(f, OPPO_H_MAX)

    # Build exact piecewise-linear avar curves for both [-1..0] (1..1000) and [0..+1] (1000..1470)
    hght_seg = build_hght_avar_segments(f)
    wght_seg = build_wght_avar_segments()

    g0 = f["glyf"]["zero"]
    g0.recalcBounds(f["glyf"])
    y_shift = TARGET_YMAX - int(g0.yMax)
    print(f"    zero.yMax={g0.yMax} -> Y_SHIFT={y_shift} (target={TARGET_YMAX})")

    glyf = f["glyf"]
    hmtx = f["hmtx"]
    glyph_order = [g for g in f.getGlyphOrder() if g != ".notdef"]
    # Shift simple glyphs first so composite recalcBounds() sees final component positions
    glyph_order.sort(key=lambda gn: 1 if glyf[gn].isComposite() else 0)
    for gname in glyph_order:
        g = glyf[gname]
        if g.numberOfContours != 0:
            shift_glyph_y(glyf, gname, y_shift)
            pad = 24 if gname == "colon" else 36
            shift_glyph_x(glyf, hmtx, gname, pad)
            adv, lsb = hmtx[gname]
            hmtx[gname] = (adv + pad * 2, lsb)

    add_missing_clock_glyphs(f)
    strip_wdth_variations_on_glyph(f, "period")

    for ax in f["fvar"].axes:
        if ax.axisTag == "wght":
            ax.minValue = 1.0
            ax.defaultValue = 1000.0
            ax.maxValue = 1000.0
        elif ax.axisTag == "HGHT":
            ax.minValue = 1.0
            ax.defaultValue = 1000.0
            ax.maxValue = HGHT_USER_MAX
        elif ax.axisTag == "wdth":
            ax.minValue = 10.0
            ax.defaultValue = 10.0
            ax.maxValue = 100.0

    name_tbl = f["name"]
    new_instances = []
    for label, wv, hv, dv in [
        ("W1H1D10", 1.0, 1.0, 10.0),
        ("W700H500D10", 700.0, 500.0, 10.0),
        ("W700H500D100", 700.0, 500.0, 100.0),
        ("W1000H1000D10", 1000.0, 1000.0, 10.0),
        ("W1000H1470D10", 1000.0, HGHT_USER_MAX, 10.0),
    ]:
        nid = name_tbl.addName(label)
        ni = NamedInstance()
        ni.subfamilyNameID = nid
        ni.coordinates = {"wght": wv, "HGHT": hv, "wdth": dv}
        new_instances.append(ni)
    f["fvar"].instances = new_instances

    avar = newTable("avar")
    avar.segments = {
        "wght": wght_seg,
        "HGHT": hght_seg,
        "wdth": {-1.0: -1.0, 0.0: 0.0, 1.0: 1.0},
    }
    f["avar"] = avar

    if "STAT" in f:
        del f["STAT"]
    buildStatTable(
        f,
        axes=[
            {"tag": "wght", "name": "Weight", "values": [
                {"value": 1, "name": "Thin"},
                {"value": 400, "name": "Regular", "flags": 0x2},
                {"value": 700, "name": "Bold"},
                {"value": 1000, "name": "Heavy"},
            ]},
            {"tag": "HGHT", "name": "Height", "values": [
                {"value": 1, "name": "Normal", "flags": 0x2},
                {"value": 500, "name": "Tall"},
                {"value": 1000, "name": "Max"},
                {"value": int(HGHT_USER_MAX), "name": "SuperTall"},
            ]},
            {"tag": "wdth", "name": "Width", "values": [
                {"value": 10, "name": "Normal", "flags": 0x2},
                {"value": 55, "name": "Wide"},
                {"value": 100, "name": "Expanded"},
            ]},
        ],
    )

    notdef = Glyph()
    notdef.numberOfContours = 2
    notdef.coordinates = GlyphCoordinates([
        (68, -30), (68, 700), (299, 700), (299, -30),
        (108, 10), (259, 10), (259, 660), (108, 660),
    ])
    notdef.flags = array.array("B", [1] * 8)
    notdef.endPtsOfContours = [3, 7]
    notdef.program = ttProgram.Program()
    notdef.recalcBounds(f["glyf"])
    f["glyf"][".notdef"] = notdef
    f["hmtx"][".notdef"] = (368, 68)
    f["gvar"].variations[".notdef"] = []

    f["hhea"].ascent = 700
    f["hhea"].descent = TARGET_DESCENT
    f["hhea"].lineGap = 0
    os2 = f["OS/2"]
    os2.version = 4
    os2.fsSelection = 0x0040
    os2.usWeightClass = 400
    os2.usWidthClass = 5
    os2.sTypoAscender = 700
    os2.sTypoDescender = TARGET_DESCENT
    os2.sTypoLineGap = 0
    os2.usWinAscent = 700
    os2.usWinDescent = abs(TARGET_DESCENT)
    os2.sCapHeight = 661
    os2.sxHeight = 0

    for nid, val in [
        (1, spec["family"]),
        (2, "Regular"),
        (3, spec["version"]),
        (4, spec["family"]),
        (6, spec["psname"]),
        (16, spec["family"]),
        (17, "Regular"),
    ]:
        name_tbl.setName(val, nid, 3, 1, 0x409)
        name_tbl.setName(val, nid, 1, 0, 0)

    f.recalcBBoxes = False
    f["head"].xMin = 10
    f["head"].yMin = TARGET_DESCENT
    f["head"].xMax = 1120
    f["head"].yMax = 700

    f.save(out)
    print(f"    Saved {out} ({os.path.getsize(out)} B)")

    vf = TTFont(out)
    assert vf["head"].unitsPerEm == 1000
    assert vf["hhea"].ascent == 700 and vf["hhea"].descent == TARGET_DESCENT
    colon_ws = set()
    w_by_wdth = {}
    for wd in (10.0, 55.0, 100.0):
        for hg in (1.0, 500.0, 1000.0, 1200.0, HGHT_USER_MAX):
            fi = copy.deepcopy(vf)
            instantiateVariableFont(fi, {"wght": 700.0, "HGHT": hg, "wdth": wd}, inplace=True)
            g0 = fi["glyf"]["zero"]; g0.recalcBounds(fi["glyf"])
            gc = fi["glyf"]["colon"]; gc.recalcBounds(fi["glyf"])
            w0 = g0.xMax - g0.xMin
            h0 = g0.yMax - g0.yMin
            wc = gc.xMax - gc.xMin
            if hg == 500.0:
                colon_ws.add(wc)
                w_by_wdth[wd] = w0
            expected = 748.0 + 3.462 * hg
            print(f"    VERIFY wdth={wd:5.1f} HGHT={hg:6.1f} | '0' W={w0:4d} adv={fi['hmtx']['zero'][0]:4d} y=[{g0.yMin:5d},{g0.yMax:3d}] H={h0:4d} (exp {expected:6.1f}) | ':' W={wc:3d}")
    assert len(colon_ws) == 1, f"Colon width changed across wdth! {colon_ws}"
    assert w_by_wdth[100.0] > w_by_wdth[10.0] * 1.45, f"Insufficient wdth rubber stretch! {w_by_wdth}"
    print(f"    PASS: '0' rubber stretch {w_by_wdth[10.0]} -> {w_by_wdth[100.0]}, colon locked at {colon_ws}!")


def render_preview(out_img):
    from PIL import Image, ImageDraw, ImageFont
    os.makedirs(os.path.dirname(out_img), exist_ok=True)
    img = Image.new("RGB", (1600, 1120), (14, 16, 22))
    draw = ImageDraw.Draw(img)
    for col, spec in enumerate(FONT_SPECS):
        x0 = 24 + col * 790
        draw.text((x0, 10), f"Font #{4+col}: {spec['family']} ({os.path.getsize(spec['out'])} B)", fill=(255, 220, 120))
        vf = TTFont(spec["out"])
        ax_order = [ax.axisTag for ax in vf["fvar"].axes]

        def make_font(sz, wg, hg, wd):
            ft = ImageFont.truetype(spec["out"], sz)
            vals = [{"wght": wg, "HGHT": hg, "wdth": wd}[t] for t in ax_order]
            ft.set_variation_by_axes(vals)
            return ft

        y = 38
        for lbl, sz, wg, hg, wd, txt in [
            ("Normal H=50 D=10", 54, 700, 50, 10, "0123456789:"),
            ("Wide   H=50 D=100", 48, 700, 50, 100, "10:53 08:29"),
            ("Tall   H=1000 D=10", 52, 700, 1000, 10, "0123456789"),
            ("Super  H=1470 D=10 (Super Lonjong!)", 48, 700, 1470, 10, "0123456789"),
            ("SuperW H=1470 D=70 + colon", 42, 700, 1470, 70, "10:53 19:48"),
        ]:
            draw.text((x0, y), lbl, fill=(140, 210, 255))
            ft = make_font(sz, wg, hg, wd)
            draw.text((x0, y + 16), txt, font=ft, fill=(245, 245, 255))
            bb = ft.getbbox("0")
            h_px = (bb[3] - bb[1]) if bb else 0
            y += max(88, h_px + 36)
    img.save(out_img)
    print("PREVIEW SAVED:", out_img)


def main(argv=None):
    import argparse
    ap = argparse.ArgumentParser(description="Adapt HyperOS MiSans Rounded/Square fonts to the ColorOS 17 3-axis clock font spec.")
    ap.add_argument("--rounded", required=True, help="source MiSansRoundedF.ttf")
    ap.add_argument("--square", required=True, help="source MiSansSquareF.ttf")
    ap.add_argument("--out-dir", default="fonts", help="output folder")
    ap.add_argument("--preview", help="optional PNG preview path (needs Pillow)")
    a = ap.parse_args(argv)
    os.makedirs(a.out_dir, exist_ok=True)
    FONT_SPECS[0]["src"], FONT_SPECS[1]["src"] = a.rounded, a.square
    for s in FONT_SPECS:
        s["out"] = os.path.join(a.out_dir, os.path.basename(s["out"]))
        adapt_one(s)
    if a.preview:
        render_preview(a.preview)


if __name__ == "__main__":
    main()
