.class public final Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;
.super Ljava/lang/Object;
.source "MiSansColonOneKerningHelper.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;
    }
.end annotation


# static fields
.field private static final ANIM_DURATION_MS:J = 0x168L

.field private static final EASE_OUT:Landroid/view/animation/PathInterpolator;

.field private static final HEIGHT_RAMP_END:F = 360.0f

.field private static final HEIGHT_RAMP_START:F = 200.0f

.field private static final MISANS_MARKER:Ljava/lang/String; = "MiSansRoundedF"

.field private static final ROLLOVER_WINDOW_MS:J = 0xa0L

.field private static final SHORT_SHIFT_FRAC:F = 0.06f

.field private static final STATES:Ljava/util/WeakHashMap;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/WeakHashMap<",
            "Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;",
            "Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;",
            ">;"
        }
    .end annotation
.end field

.field private static final TALL_SHIFT_FRAC:F = 0.26f


# direct methods
.method static constructor <clinit>()V
    .registers 4

    new-instance v0, Landroid/view/animation/PathInterpolator;

    const/high16 v1, 0x3f800000    # 1.0f

    const v2, 0x3eb851ec    # 0.36f

    const v3, 0x3e6147ae    # 0.22f

    invoke-direct {v0, v3, v1, v2, v1}, Landroid/view/animation/PathInterpolator;-><init>(FFFF)V

    sput-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->EASE_OUT:Landroid/view/animation/PathInterpolator;

    new-instance v0, Ljava/util/WeakHashMap;

    invoke-direct {v0}, Ljava/util/WeakHashMap;-><init>()V

    sput-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    return-void
.end method

.method private constructor <init>()V
    .registers 1

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZ)V
    .registers 28

    move-object/from16 v0, p0

    move/from16 v1, p4

    const/4 v2, 0x5

    new-array v3, v2, [Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeHourFirstContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v4

    const/4 v5, 0x0

    aput-object v4, v3, v5

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeHourSecondContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v4

    const/4 v6, 0x1

    aput-object v4, v3, v6

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeSymbolContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v4

    const/4 v7, 0x2

    aput-object v4, v3, v7

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeMinutesFirstContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v4

    const/4 v8, 0x3

    aput-object v4, v3, v8

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeMinutesSecondContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v4

    const/4 v9, 0x4

    aput-object v4, v3, v9

    aget-object v4, v3, v5

    aget-object v10, v3, v7

    aget-object v11, v3, v8

    aget-object v12, v3, v9

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v13

    if-eqz v13, :cond_42

    const-string v14, "MiSansRoundedF"

    invoke-virtual {v13, v14}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v13

    if-eqz v13, :cond_42

    move v13, v6

    goto :goto_43

    :cond_42
    move v13, v5

    :goto_43
    sget-object v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v14, v0}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v14

    check-cast v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    const/4 v15, 0x0

    if-eqz v13, :cond_297

    if-eqz p5, :cond_52

    goto/16 :goto_297

    :cond_52
    if-nez v14, :cond_5e

    new-instance v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    invoke-direct {v14, v15}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;-><init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;)V

    sget-object v13, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v13, v0, v14}, Ljava/util/WeakHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    :cond_5e
    move v13, v7

    move/from16 v16, v8

    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J

    move-result-wide v7

    move/from16 v17, v5

    move/from16 v18, v6

    iget-wide v5, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastRolloverMs:J

    sub-long v5, v7, v5

    const-wide/16 v19, 0xa0

    cmp-long v5, v5, v19

    if-gtz v5, :cond_76

    move/from16 v5, v18

    goto :goto_78

    :cond_76
    move/from16 v5, v17

    :goto_78
    if-eqz p3, :cond_83

    invoke-static {v14}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v6

    if-nez v6, :cond_82

    if-eqz v5, :cond_83

    :cond_82
    return-void

    :cond_83
    invoke-static {v11}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getMinuteTensText(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Ljava/lang/String;

    move-result-object v6

    const-string v15, "1"

    invoke-virtual {v15, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v15

    nop

    nop

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isShowingImageDigits()Z

    move-result v19

    const/16 v20, 0x0

    if-nez v19, :cond_17f

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isCenterVerticalStyle()Z

    move-result v19

    if-nez v19, :cond_17c

    if-eqz v10, :cond_17c

    invoke-virtual {v10}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getVisibility()I

    move-result v19

    if-nez v19, :cond_179

    if-eqz v11, :cond_179

    invoke-virtual {v11}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getVisibility()I

    move-result v19

    if-nez v19, :cond_176

    if-eqz v15, :cond_176

    invoke-virtual {v10}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object v15

    invoke-virtual {v11}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object v19

    if-eqz v15, :cond_173

    if-eqz v19, :cond_173

    invoke-virtual {v15}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getVisibility()I

    move-result v19

    if-nez v19, :cond_170

    invoke-virtual {v15}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getAlpha()F

    move-result v15

    const v19, 0x3c23d70a    # 0.01f

    cmpl-float v15, v15, v19

    if-lez v15, :cond_16d

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getLayoutDirection()I

    move-result v15

    if-nez v15, :cond_16a

    invoke-static {v11}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitTextSize(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)F

    move-result v15

    cmpg-float v19, v15, v20

    if-gtz v19, :cond_de

    invoke-static {v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitTextSize(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)F

    move-result v15

    :cond_de
    cmpl-float v19, v15, v20

    if-lez v19, :cond_167

    invoke-static {v10}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getTopMargin(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I

    move-result v19

    invoke-static {v11}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getTopMargin(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I

    move-result v21

    invoke-static {v10, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I

    move-result v10

    invoke-static {v11, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I

    move-result v11

    if-nez v11, :cond_fa

    if-eqz v10, :cond_f7

    goto :goto_fa

    :cond_f7
    move/from16 v19, v9

    goto :goto_10e

    :cond_fa
    :goto_fa
    sub-int v21, v21, v19

    move/from16 v19, v9

    invoke-static/range {v21 .. v21}, Ljava/lang/Math;->abs(I)I

    move-result v9

    int-to-float v9, v9

    const v21, 0x3f266666    # 0.65f

    mul-float v21, v21, v15

    cmpg-float v9, v9, v21

    if-gtz v9, :cond_111

    if-le v11, v10, :cond_111

    :goto_10e
    move/from16 v9, v18

    goto :goto_113

    :cond_111
    move/from16 v9, v17

    :goto_113
    if-eqz v9, :cond_181

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getFontHeight()F

    move-result v9

    cmpg-float v10, v9, v20

    if-gtz v10, :cond_11f

    const/high16 v9, 0x43fa0000    # 500.0f

    :cond_11f
    invoke-static {v9}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->computeShiftFraction(F)F

    move-result v9

    mul-float/2addr v15, v9

    nop

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getWidth()I

    move-result v9

    if-gtz v9, :cond_12f

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getMeasuredWidth()I

    move-result v9

    :cond_12f
    invoke-static {v4, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I

    move-result v0

    invoke-static {v12, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I

    move-result v4

    invoke-static {v12}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitWidth(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I

    move-result v10

    add-int/2addr v4, v10

    if-lez v9, :cond_159

    if-lez v4, :cond_159

    if-lez v0, :cond_159

    sub-int v4, v9, v4

    sub-int v10, v0, v4

    invoke-static {v10}, Ljava/lang/Math;->abs(I)I

    move-result v10

    int-to-float v10, v10

    int-to-float v9, v9

    const v11, 0x3e3851ec    # 0.18f

    mul-float/2addr v9, v11

    cmpl-float v9, v10, v9

    if-lez v9, :cond_159

    if-ge v0, v4, :cond_159

    move/from16 v0, v17

    goto :goto_15b

    :cond_159
    move/from16 v0, v18

    :goto_15b
    if-eqz v0, :cond_164

    const/high16 v0, 0x3f000000    # 0.5f

    mul-float v20, v15, v0

    neg-float v4, v15

    mul-float/2addr v0, v4

    goto :goto_183

    :cond_164
    nop

    neg-float v0, v15

    goto :goto_183

    :cond_167
    move/from16 v19, v9

    goto :goto_181

    :cond_16a
    move/from16 v19, v9

    goto :goto_181

    :cond_16d
    move/from16 v19, v9

    goto :goto_181

    :cond_170
    move/from16 v19, v9

    goto :goto_181

    :cond_173
    move/from16 v19, v9

    goto :goto_181

    :cond_176
    move/from16 v19, v9

    goto :goto_181

    :cond_179
    move/from16 v19, v9

    goto :goto_181

    :cond_17c
    move/from16 v19, v9

    goto :goto_181

    :cond_17f
    move/from16 v19, v9

    :cond_181
    :goto_181
    move/from16 v0, v20

    :goto_183
    new-array v4, v2, [F

    aput v20, v4, v17

    aput v20, v4, v18

    aput v20, v4, v13

    aput v0, v4, v16

    aput v0, v4, v19

    if-eqz v6, :cond_1a0

    iget-object v0, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastMinuteTens:Ljava/lang/String;

    if-eqz v0, :cond_1a0

    iget-object v0, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastMinuteTens:Ljava/lang/String;

    invoke-virtual {v6, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1a0

    move/from16 v0, v18

    goto :goto_1a2

    :cond_1a0
    move/from16 v0, v17

    :goto_1a2
    if-eqz v6, :cond_1a6

    iput-object v6, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastMinuteTens:Ljava/lang/String;

    :cond_1a6
    move/from16 v6, v17

    :goto_1a8
    if-ge v6, v2, :cond_1bb

    aget-object v9, v3, v6

    if-eqz v9, :cond_1b8

    iget-object v9, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget-object v10, v3, v6

    invoke-virtual {v10}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getTranslationX()F

    move-result v10

    aput v10, v9, v6

    :cond_1b8
    add-int/lit8 v6, v6, 0x1

    goto :goto_1a8

    :cond_1bb
    if-eqz v1, :cond_259

    new-array v0, v2, [I

    nop

    move/from16 v1, v17

    move v6, v1

    :goto_1c3
    if-ge v1, v2, :cond_1d9

    aget-object v7, v3, v1

    move/from16 v8, v18

    invoke-static {v7, v8}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I

    move-result v7

    aput v7, v0, v1

    aget v7, v0, v1

    if-lez v7, :cond_1d4

    const/4 v6, 0x1

    :cond_1d4
    add-int/lit8 v1, v1, 0x1

    const/16 v18, 0x1

    goto :goto_1c3

    :cond_1d9
    if-eqz v6, :cond_232

    iget-boolean v1, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->hasLaidLeft:Z

    if-eqz v1, :cond_222

    if-nez v5, :cond_1e7

    invoke-static {v14}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v1

    if-eqz v1, :cond_222

    :cond_1e7
    nop

    move/from16 v1, v17

    move v8, v1

    :goto_1eb
    if-ge v1, v2, :cond_20f

    iget-object v5, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->laidLeft:[I

    aget v5, v5, v1

    aget v6, v0, v1

    sub-int/2addr v5, v6

    if-eqz v5, :cond_206

    iget-object v6, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    aget v7, v6, v1

    int-to-float v5, v5

    add-float/2addr v7, v5

    aput v7, v6, v1

    iget-object v6, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget v7, v6, v1

    add-float/2addr v7, v5

    aput v7, v6, v1

    const/4 v8, 0x1

    :cond_206
    iget-object v5, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->laidLeft:[I

    aget v6, v0, v1

    aput v6, v5, v1

    add-int/lit8 v1, v1, 0x1

    goto :goto_1eb

    :cond_20f
    if-nez v8, :cond_219

    invoke-static {v14}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v0

    if-eqz v0, :cond_218

    goto :goto_219

    :cond_218
    goto :goto_232

    :cond_219
    :goto_219
    iget-object v0, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    invoke-static {v3, v0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyTxArray([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;[F)V

    invoke-static {v3, v14, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->startOrRetargetAnimator([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[F)V

    return-void

    :cond_222
    move/from16 v1, v17

    :goto_224
    if-ge v1, v2, :cond_22f

    iget-object v5, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->laidLeft:[I

    aget v6, v0, v1

    aput v6, v5, v1

    add-int/lit8 v1, v1, 0x1

    goto :goto_224

    :cond_22f
    const/4 v1, 0x1

    iput-boolean v1, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->hasLaidLeft:Z

    :cond_232
    :goto_232
    invoke-static {v14}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v0

    if-eqz v0, :cond_23c

    invoke-static {v3, v14, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->startOrRetargetAnimator([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[F)V

    return-void

    :cond_23c
    move/from16 v5, v17

    :goto_23e
    if-ge v5, v2, :cond_255

    iget-object v0, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget v1, v4, v5

    aput v1, v0, v5

    iget-object v0, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    aget v1, v4, v5

    aput v1, v0, v5

    iget-object v0, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->endTx:[F

    aget v1, v4, v5

    aput v1, v0, v5

    add-int/lit8 v5, v5, 0x1

    goto :goto_23e

    :cond_255
    invoke-static {v3, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyTxArray([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;[F)V

    return-void

    :cond_259
    move/from16 v1, v18

    if-eqz p1, :cond_263

    if-nez p2, :cond_261

    if-eqz v0, :cond_263

    :cond_261
    move v6, v1

    goto :goto_265

    :cond_263
    move/from16 v6, v17

    :goto_265
    if-eqz v6, :cond_26d

    iput-wide v7, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastRolloverMs:J

    invoke-static {v3, v14, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->startOrRetargetAnimator([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[F)V

    return-void

    :cond_26d
    invoke-static {v14}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v0

    if-nez v0, :cond_293

    if-eqz v5, :cond_276

    goto :goto_293

    :cond_276
    move/from16 v5, v17

    :goto_278
    if-ge v5, v2, :cond_28f

    iget-object v0, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget v1, v4, v5

    aput v1, v0, v5

    iget-object v0, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    aget v1, v4, v5

    aput v1, v0, v5

    iget-object v0, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->endTx:[F

    aget v1, v4, v5

    aput v1, v0, v5

    add-int/lit8 v5, v5, 0x1

    goto :goto_278

    :cond_28f
    invoke-static {v3, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyTxArray([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;[F)V

    return-void

    :cond_293
    :goto_293
    invoke-static {v3, v14, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->startOrRetargetAnimator([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[F)V

    return-void

    :cond_297
    :goto_297
    if-eqz v14, :cond_2ae

    iget-object v1, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v1, :cond_2a4

    iget-object v1, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {v1}, Landroid/animation/ValueAnimator;->cancel()V

    iput-object v15, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    :cond_2a4
    new-array v1, v2, [F

    invoke-static {v3, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyTxArray([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;[F)V

    sget-object v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v1, v0}, Ljava/util/WeakHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    :cond_2ae
    return-void
.end method

.method private static applyTxArray([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;[F)V
    .registers 5

    const/4 v0, 0x0

    :goto_1
    const/4 v1, 0x5

    if-ge v0, v1, :cond_12

    aget-object v1, p0, v0

    if-eqz v1, :cond_f

    aget-object v1, p0, v0

    aget v2, p1, v0

    invoke-virtual {v1, v2}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->setTranslationX(F)V

    :cond_f
    add-int/lit8 v0, v0, 0x1

    goto :goto_1

    :cond_12
    return-void
.end method

.method private static computeShiftFraction(F)F
    .registers 4

    const/high16 v0, 0x43480000    # 200.0f

    cmpg-float v1, p0, v0

    const v2, 0x3d75c28f    # 0.06f

    if-gtz v1, :cond_a

    return v2

    :cond_a
    const/high16 v1, 0x43b40000    # 360.0f

    cmpl-float v1, p0, v1

    if-ltz v1, :cond_14

    const p0, 0x3e851eb8    # 0.26f

    return p0

    :cond_14
    sub-float/2addr p0, v0

    const/high16 v0, 0x43200000    # 160.0f

    div-float/2addr p0, v0

    const v0, 0x3e4ccccc    # 0.19999999f

    mul-float/2addr p0, v0

    add-float/2addr p0, v2

    return p0
.end method

.method private static getDigitTextSize(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)F
    .registers 2

    const/4 v0, 0x0

    if-nez p0, :cond_4

    return v0

    :cond_4
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    if-nez p0, :cond_b

    return v0

    :cond_b
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getVisibleTextView()Lcom/oplus/keyguard/clock/digital/widget/MyCustomizedTextView;

    move-result-object p0

    if-nez p0, :cond_12

    return v0

    :cond_12
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/widget/MyCustomizedTextView;->getTextSize()F

    move-result p0

    return p0
.end method

.method private static getDigitWidth(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I
    .registers 2

    const/4 v0, 0x0

    if-nez p0, :cond_4

    return v0

    :cond_4
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    if-nez p0, :cond_b

    return v0

    :cond_b
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getWidth()I

    move-result v0

    if-lez v0, :cond_12

    goto :goto_16

    :cond_12
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getMeasuredWidth()I

    move-result v0

    :goto_16
    return v0
.end method

.method private static getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I
    .registers 3

    const/4 v0, 0x0

    if-nez p0, :cond_4

    return v0

    :cond_4
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    if-nez p0, :cond_b

    return v0

    :cond_b
    if-eqz p1, :cond_18

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getWidth()I

    move-result p1

    if-lez p1, :cond_18

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLeft()I

    move-result p0

    return p0

    :cond_18
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object p1

    instance-of v0, p1, Landroid/widget/FrameLayout$LayoutParams;

    if-eqz v0, :cond_25

    check-cast p1, Landroid/widget/FrameLayout$LayoutParams;

    iget p0, p1, Landroid/widget/FrameLayout$LayoutParams;->leftMargin:I

    return p0

    :cond_25
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLeft()I

    move-result p0

    return p0
.end method

.method private static getMinuteTensText(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Ljava/lang/String;
    .registers 3

    const/4 v0, 0x0

    if-nez p0, :cond_4

    return-object v0

    :cond_4
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    if-nez p0, :cond_b

    return-object v0

    :cond_b
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getVisibleTextView()Lcom/oplus/keyguard/clock/digital/widget/MyCustomizedTextView;

    move-result-object p0

    if-nez p0, :cond_12

    return-object v0

    :cond_12
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/widget/MyCustomizedTextView;->getText()Ljava/lang/CharSequence;

    move-result-object p0

    if-eqz p0, :cond_28

    invoke-interface {p0}, Ljava/lang/CharSequence;->length()I

    move-result v1

    if-nez v1, :cond_1f

    goto :goto_28

    :cond_1f
    invoke-interface {p0}, Ljava/lang/CharSequence;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_28
    :goto_28
    return-object v0
.end method

.method private static getTopMargin(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I
    .registers 3

    const/4 v0, 0x0

    if-nez p0, :cond_4

    return v0

    :cond_4
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    if-nez p0, :cond_b

    return v0

    :cond_b
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v0

    instance-of v1, v0, Landroid/widget/FrameLayout$LayoutParams;

    if-eqz v1, :cond_18

    check-cast v0, Landroid/widget/FrameLayout$LayoutParams;

    iget p0, v0, Landroid/widget/FrameLayout$LayoutParams;->topMargin:I

    return p0

    :cond_18
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getTop()I

    move-result p0

    return p0
.end method

.method private static isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z
    .registers 2

    if-eqz p0, :cond_18

    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v0, :cond_18

    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {v0}, Landroid/animation/ValueAnimator;->isStarted()Z

    move-result v0

    if-nez v0, :cond_16

    iget-object p0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {p0}, Landroid/animation/ValueAnimator;->isRunning()Z

    move-result p0

    if-eqz p0, :cond_18

    :cond_16
    const/4 p0, 0x1

    goto :goto_19

    :cond_18
    const/4 p0, 0x0

    :goto_19
    return p0
.end method

.method private static isScreenInteractive(Landroid/view/View;)Z
    .registers 2

    :try_start_0
    invoke-virtual {p0}, Landroid/view/View;->getContext()Landroid/content/Context;

    move-result-object p0

    if-eqz p0, :cond_16

    const-string v0, "power"

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/os/PowerManager;

    if-eqz p0, :cond_16

    invoke-virtual {p0}, Landroid/os/PowerManager;->isInteractive()Z

    move-result p0
    :try_end_14
    .catchall {:try_start_0 .. :try_end_14} :catchall_15

    return p0

    :catchall_15
    move-exception p0

    :cond_16
    nop

    const/4 p0, 0x1

    return p0
.end method

.method public static onAnimatedTimeChange(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 8

    if-nez p0, :cond_3

    return-void

    :cond_3
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isAttachedToWindow()Z

    move-result v0

    if-eqz v0, :cond_1d

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isShown()Z

    move-result v0

    if-eqz v0, :cond_1d

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getWidth()I

    move-result v0

    if-lez v0, :cond_1d

    invoke-static {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isScreenInteractive(Landroid/view/View;)Z

    move-result v0

    if-eqz v0, :cond_1d

    const/4 v0, 0x1

    goto :goto_1e

    :cond_1d
    const/4 v0, 0x0

    :goto_1e
    move v2, v0

    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v3, 0x1

    const/4 v4, 0x0

    move-object v1, p0

    invoke-static/range {v1 .. v6}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZ)V

    return-void
.end method

.method public static onDetached(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 2

    if-nez p0, :cond_3

    return-void

    :cond_3
    sget-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v0, p0}, Ljava/util/WeakHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    if-eqz p0, :cond_19

    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v0, :cond_19

    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {v0}, Landroid/animation/ValueAnimator;->cancel()V

    const/4 v0, 0x0

    iput-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    :cond_19
    return-void
.end method

.method public static onGeometryChanged(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 7

    if-nez p0, :cond_3

    return-void

    :cond_3
    const/4 v4, 0x0

    const/4 v5, 0x0

    const/4 v1, 0x0

    const/4 v2, 0x0

    const/4 v3, 0x1

    move-object v0, p0

    invoke-static/range {v0 .. v5}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZ)V

    return-void
.end method

.method public static onImmediateUpdate(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 16

    if-nez p0, :cond_3

    return-void

    :cond_3
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v0

    const/4 v1, 0x1

    const/4 v2, 0x0

    if-eqz v0, :cond_15

    const-string v3, "MiSansRoundedF"

    invoke-virtual {v0, v3}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_15

    move v0, v1

    goto :goto_16

    :cond_15
    move v0, v2

    :goto_16
    if-nez v0, :cond_22

    const/4 v7, 0x0

    const/4 v8, 0x1

    const/4 v4, 0x0

    const/4 v5, 0x0

    const/4 v6, 0x0

    move-object v3, p0

    invoke-static/range {v3 .. v8}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZ)V

    return-void

    :cond_22
    move-object v3, p0

    invoke-virtual {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isAttachedToWindow()Z

    move-result p0

    if-eqz p0, :cond_3d

    invoke-virtual {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isShown()Z

    move-result p0

    if-eqz p0, :cond_3d

    invoke-virtual {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getWidth()I

    move-result p0

    if-lez p0, :cond_3d

    invoke-static {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isScreenInteractive(Landroid/view/View;)Z

    move-result p0

    if-eqz p0, :cond_3d

    move v10, v1

    goto :goto_3e

    :cond_3d
    move v10, v2

    :goto_3e
    const/4 v13, 0x0

    const/4 v14, 0x0

    const/4 v11, 0x0

    const/4 v12, 0x0

    move-object v9, v3

    invoke-static/range {v9 .. v14}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZ)V

    return-void
.end method

.method public static onLayout(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 8

    if-nez p0, :cond_3

    return-void

    :cond_3
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_13

    const-string v1, "MiSansRoundedF"

    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_13

    const/4 v0, 0x1

    goto :goto_14

    :cond_13
    const/4 v0, 0x0

    :goto_14
    if-nez v0, :cond_1f

    sget-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v0, p0}, Ljava/util/WeakHashMap;->containsKey(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_1f

    return-void

    :cond_1f
    const/4 v5, 0x1

    const/4 v6, 0x0

    const/4 v2, 0x0

    const/4 v3, 0x0

    const/4 v4, 0x0

    move-object v1, p0

    invoke-static/range {v1 .. v6}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZ)V

    return-void
.end method

.method public static onRefreshTimeText(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;Lcom/oplus/keyguard/clock/digital/domain/state/SingleClockViewState;Lcom/oplus/keyguard/clock/digital/domain/state/SingleClockViewState;)V
    .registers 12

    if-nez p0, :cond_3

    return-void

    :cond_3
    nop

    nop

    const/4 v0, 0x0

    if-eqz p1, :cond_13

    invoke-virtual {p1}, Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;->getToState()Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;

    move-result-object p1

    if-eqz p1, :cond_13

    invoke-virtual {p1}, Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;->isOneShotAnim()Z

    move-result p1

    goto :goto_14

    :cond_13
    move p1, v0

    :goto_14
    const/4 v1, 0x1

    if-eqz p2, :cond_27

    if-eqz p3, :cond_27

    invoke-virtual {p2}, Lcom/oplus/keyguard/clock/digital/domain/state/SingleClockViewState;->getTime()J

    move-result-wide v2

    invoke-virtual {p3}, Lcom/oplus/keyguard/clock/digital/domain/state/SingleClockViewState;->getTime()J

    move-result-wide p2

    cmp-long p2, v2, p2

    if-eqz p2, :cond_27

    move v4, v1

    goto :goto_28

    :cond_27
    move v4, v0

    :goto_28
    if-nez p1, :cond_44

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isAttachedToWindow()Z

    move-result p1

    if-eqz p1, :cond_44

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isShown()Z

    move-result p1

    if-eqz p1, :cond_44

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getWidth()I

    move-result p1

    if-lez p1, :cond_44

    invoke-static {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isScreenInteractive(Landroid/view/View;)Z

    move-result p1

    if-eqz p1, :cond_44

    move v3, v1

    goto :goto_45

    :cond_44
    move v3, v0

    :goto_45
    const/4 v6, 0x0

    const/4 v7, 0x0

    const/4 v5, 0x0

    move-object v2, p0

    invoke-static/range {v2 .. v7}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZ)V

    return-void
.end method

.method private static startOrRetargetAnimator([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[F)V
    .registers 8

    const/4 v0, 0x0

    move v1, v0

    :goto_2
    const/4 v2, 0x5

    if-ge v1, v2, :cond_e

    iget-object v2, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->endTx:[F

    aget v3, p2, v1

    aput v3, v2, v1

    add-int/lit8 v1, v1, 0x1

    goto :goto_2

    :cond_e
    invoke-static {p1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v1

    if-eqz v1, :cond_15

    return-void

    :cond_15
    nop

    move v1, v0

    :goto_17
    if-ge v1, v2, :cond_30

    iget-object v3, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget v3, v3, v1

    aget v4, p2, v1

    sub-float/2addr v3, v4

    invoke-static {v3}, Ljava/lang/Math;->abs(F)F

    move-result v3

    const/high16 v4, 0x3f000000    # 0.5f

    cmpl-float v3, v3, v4

    if-ltz v3, :cond_2d

    nop

    const/4 v1, 0x1

    goto :goto_31

    :cond_2d
    add-int/lit8 v1, v1, 0x1

    goto :goto_17

    :cond_30
    move v1, v0

    :goto_31
    if-nez v1, :cond_49

    nop

    :goto_34
    if-ge v0, v2, :cond_45

    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget v3, p2, v0

    aput v3, v1, v0

    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    aget v3, p2, v0

    aput v3, v1, v0

    add-int/lit8 v0, v0, 0x1

    goto :goto_34

    :cond_45
    invoke-static {p0, p2}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyTxArray([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;[F)V

    return-void

    :cond_49
    nop

    :goto_4a
    if-ge v0, v2, :cond_57

    iget-object p2, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget v1, v1, v0

    aput v1, p2, v0

    add-int/lit8 v0, v0, 0x1

    goto :goto_4a

    :cond_57
    iget-object p2, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    invoke-static {p0, p2}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyTxArray([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;[F)V

    const/4 p2, 0x2

    new-array p2, p2, [F

    fill-array-data p2, :array_86

    invoke-static {p2}, Landroid/animation/ValueAnimator;->ofFloat([F)Landroid/animation/ValueAnimator;

    move-result-object p2

    const-wide/16 v0, 0x168

    invoke-virtual {p2, v0, v1}, Landroid/animation/ValueAnimator;->setDuration(J)Landroid/animation/ValueAnimator;

    sget-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->EASE_OUT:Landroid/view/animation/PathInterpolator;

    invoke-virtual {p2, v0}, Landroid/animation/ValueAnimator;->setInterpolator(Landroid/animation/TimeInterpolator;)V

    new-instance v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;

    invoke-direct {v0, p1, p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;-><init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)V

    invoke-virtual {p2, v0}, Landroid/animation/ValueAnimator;->addUpdateListener(Landroid/animation/ValueAnimator$AnimatorUpdateListener;)V

    new-instance p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;

    invoke-direct {p0, p1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;-><init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)V

    invoke-virtual {p2, p0}, Landroid/animation/ValueAnimator;->addListener(Landroid/animation/Animator$AnimatorListener;)V

    iput-object p2, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {p2}, Landroid/animation/ValueAnimator;->start()V

    return-void

    :array_86
    .array-data 4
        0x0
        0x3f800000    # 1.0f
    .end array-data
.end method
