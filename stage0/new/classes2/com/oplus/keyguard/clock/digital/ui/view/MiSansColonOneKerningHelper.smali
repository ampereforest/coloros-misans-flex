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

.field private static final GLYPH_METRICS_CACHE:Landroid/util/LruCache;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Landroid/util/LruCache<",
            "Ljava/lang/String;",
            "[F>;"
        }
    .end annotation
.end field

.field private static final MISANS_MARKER:Ljava/lang/String; = "MiSans"

.field private static final ROLLOVER_WINDOW_MS:J = 0xa0L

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

.field private static final TAG:Ljava/lang/String; = "MiSansColonOneKerning"


# direct methods
.method static constructor <clinit>()V
    .registers 4

    .line 35
    new-instance v0, Landroid/view/animation/PathInterpolator;

    const/high16 v1, 0x3f800000    # 1.0f

    const v2, 0x3eb851ec    # 0.36f

    const v3, 0x3e6147ae    # 0.22f

    invoke-direct {v0, v3, v1, v2, v1}, Landroid/view/animation/PathInterpolator;-><init>(FFFF)V

    sput-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->EASE_OUT:Landroid/view/animation/PathInterpolator;

    .line 37
    new-instance v0, Ljava/util/WeakHashMap;

    invoke-direct {v0}, Ljava/util/WeakHashMap;-><init>()V

    sput-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    .line 39
    new-instance v0, Landroid/util/LruCache;

    const/16 v1, 0x80

    invoke-direct {v0, v1}, Landroid/util/LruCache;-><init>(I)V

    sput-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->GLYPH_METRICS_CACHE:Landroid/util/LruCache;

    return-void
.end method

.method private constructor <init>()V
    .registers 1

    .line 55
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V
    .registers 35

    .line 244
    move-object/from16 v0, p0

    move/from16 v4, p4

    const/4 v7, 0x5

    new-array v8, v7, [Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    .line 245
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeHourFirstContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v1

    const/4 v9, 0x0

    aput-object v1, v8, v9

    .line 246
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeHourSecondContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v1

    const/4 v10, 0x1

    aput-object v1, v8, v10

    .line 247
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeSymbolContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v1

    const/4 v11, 0x2

    aput-object v1, v8, v11

    .line 248
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeMinutesFirstContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v1

    const/4 v12, 0x3

    aput-object v1, v8, v12

    .line 249
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeMinutesSecondContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v1

    const/4 v13, 0x4

    aput-object v1, v8, v13

    .line 251
    aget-object v14, v8, v9

    .line 252
    aget-object v1, v8, v10

    .line 253
    aget-object v2, v8, v11

    .line 254
    aget-object v3, v8, v12

    .line 255
    aget-object v15, v8, v13

    .line 257
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v5

    .line 258
    invoke-static {v5}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isMiSansFamily(Ljava/lang/String;)Z

    move-result v6

    .line 259
    move/from16 v23, v9

    sget-object v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v9, v0}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v9

    check-cast v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    .line 261
    move/from16 v24, v11

    const/4 v11, 0x0

    if-eqz v6, :cond_328

    if-eqz p5, :cond_4f

    goto/16 :goto_328

    .line 276
    :cond_4f
    if-nez v9, :cond_5b

    .line 277
    new-instance v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    invoke-direct {v9, v11}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;-><init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper-IA;)V

    .line 278
    sget-object v6, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v6, v0, v9}, Ljava/util/WeakHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 280
    :cond_5b
    iget v6, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    if-lez v6, :cond_60

    .line 281
    return-void

    .line 283
    :cond_60
    if-eqz p6, :cond_6d

    iget-object v6, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v6, :cond_6d

    .line 284
    iget-object v6, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {v6}, Landroid/animation/ValueAnimator;->cancel()V

    .line 285
    iput-object v11, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 288
    :cond_6d
    move/from16 v25, v12

    move/from16 v26, v13

    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J

    move-result-wide v12

    .line 289
    move/from16 v27, v10

    iget-wide v10, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastRolloverMs:J

    sub-long v10, v12, v10

    const-wide/16 v16, 0xa0

    cmp-long v6, v10, v16

    if-gtz v6, :cond_84

    move/from16 v10, v27

    goto :goto_86

    :cond_84
    move/from16 v10, v23

    .line 290
    :goto_86
    if-eqz p3, :cond_91

    invoke-static {v9}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v6

    if-nez v6, :cond_90

    if-eqz v10, :cond_91

    .line 291
    :cond_90
    return-void

    .line 294
    :cond_91
    invoke-static {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitText(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Ljava/lang/String;

    move-result-object v11

    .line 295
    const-string v6, "1"

    invoke-virtual {v6, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    .line 297
    nop

    .line 298
    nop

    .line 299
    nop

    .line 301
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isShowingImageDigits()Z

    move-result v16

    const/high16 v17, 0x3f000000    # 0.5f

    const/16 v18, 0x0

    if-nez v16, :cond_19f

    .line 302
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isCenterVerticalStyle()Z

    move-result v16

    if-nez v16, :cond_19c

    if-eqz v2, :cond_19c

    .line 303
    invoke-virtual {v2}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getVisibility()I

    move-result v16

    if-nez v16, :cond_199

    if-eqz v3, :cond_199

    .line 304
    invoke-virtual {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getVisibility()I

    move-result v16

    if-nez v16, :cond_196

    if-eqz v6, :cond_196

    .line 306
    invoke-virtual {v2}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object v6

    .line 307
    invoke-virtual {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object v16

    .line 308
    if-eqz v6, :cond_e2

    if-eqz v16, :cond_e2

    .line 309
    invoke-virtual {v6}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getVisibility()I

    move-result v16

    if-nez v16, :cond_e2

    if-nez p6, :cond_df

    .line 310
    invoke-virtual {v6}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getAlpha()F

    move-result v6

    const v16, 0x3c23d70a    # 0.01f

    cmpl-float v6, v6, v16

    if-lez v6, :cond_e2

    :cond_df
    move/from16 v6, v27

    goto :goto_e4

    :cond_e2
    move/from16 v6, v23

    .line 311
    :goto_e4
    if-eqz v6, :cond_193

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getLayoutDirection()I

    move-result v6

    if-nez v6, :cond_193

    .line 312
    invoke-static {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitTextSize(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)F

    move-result v6

    .line 313
    cmpg-float v16, v6, v18

    if-gtz v16, :cond_f8

    invoke-static {v14}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitTextSize(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)F

    move-result v6

    .line 314
    :cond_f8
    const/high16 v16, 0x3f800000    # 1.0f

    cmpl-float v16, v6, v16

    if-lez v16, :cond_190

    .line 315
    invoke-static {v2}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getTopMargin(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I

    move-result v16

    .line 316
    invoke-static {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getTopMargin(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I

    move-result v19

    .line 317
    invoke-static {v2, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I

    move-result v7

    .line 318
    invoke-static {v3, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I

    move-result v0

    .line 319
    if-nez v0, :cond_116

    if-eqz v7, :cond_113

    goto :goto_116

    :cond_113
    move-object/from16 v16, v1

    goto :goto_12a

    :cond_116
    :goto_116
    sub-int v19, v19, v16

    .line 320
    move-object/from16 v16, v1

    invoke-static/range {v19 .. v19}, Ljava/lang/Math;->abs(I)I

    move-result v1

    int-to-float v1, v1

    const v19, 0x3f266666    # 0.65f

    mul-float v19, v19, v6

    cmpg-float v1, v1, v19

    if-gtz v1, :cond_12d

    if-le v0, v7, :cond_12d

    :goto_12a
    move/from16 v0, v27

    goto :goto_12f

    :cond_12d
    move/from16 v0, v23

    .line 321
    :goto_12f
    if-eqz v0, :cond_1a1

    .line 322
    move-object/from16 v0, p0

    move-object/from16 v1, v16

    invoke-static/range {v0 .. v6}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->computeExactShift(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;ZLjava/lang/String;F)F

    move-result v2

    .line 323
    const/high16 v1, 0x3e800000    # 0.25f

    cmpl-float v1, v2, v1

    if-lez v1, :cond_18c

    .line 324
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getWidth()I

    move-result v1

    if-lez v1, :cond_14a

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getWidth()I

    move-result v0

    goto :goto_14e

    :cond_14a
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getMeasuredWidth()I

    move-result v0

    .line 325
    :goto_14e
    invoke-static {v14, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I

    move-result v1

    .line 326
    invoke-static {v15, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I

    move-result v3

    invoke-static {v15}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitWidth(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I

    move-result v6

    add-int/2addr v3, v6

    .line 327
    nop

    .line 328
    if-lez v0, :cond_179

    if-lez v3, :cond_179

    if-lez v1, :cond_179

    .line 329
    sub-int v3, v0, v3

    .line 330
    sub-int v6, v1, v3

    invoke-static {v6}, Ljava/lang/Math;->abs(I)I

    move-result v6

    int-to-float v6, v6

    const v7, 0x3e3851ec    # 0.18f

    int-to-float v0, v0

    mul-float/2addr v0, v7

    cmpl-float v0, v6, v0

    if-lez v0, :cond_179

    if-ge v1, v3, :cond_179

    .line 331
    move/from16 v0, v23

    goto :goto_17b

    .line 334
    :cond_179
    move/from16 v0, v27

    :goto_17b
    if-eqz v0, :cond_186

    .line 335
    mul-float v18, v2, v17

    .line 336
    neg-float v0, v2

    mul-float v0, v0, v17

    move v1, v0

    move/from16 v0, v18

    goto :goto_1a5

    .line 338
    :cond_186
    nop

    .line 339
    neg-float v0, v2

    move v1, v0

    move/from16 v0, v18

    goto :goto_1a5

    .line 323
    :cond_18c
    move/from16 v0, v18

    move v1, v0

    goto :goto_1a5

    .line 314
    :cond_190
    move-object/from16 v16, v1

    goto :goto_1a1

    .line 311
    :cond_193
    move-object/from16 v16, v1

    goto :goto_1a1

    .line 304
    :cond_196
    move-object/from16 v16, v1

    goto :goto_1a1

    .line 303
    :cond_199
    move-object/from16 v16, v1

    goto :goto_1a1

    .line 302
    :cond_19c
    move-object/from16 v16, v1

    goto :goto_1a1

    .line 301
    :cond_19f
    move-object/from16 v16, v1

    .line 347
    :cond_1a1
    :goto_1a1
    move/from16 v0, v18

    move v1, v0

    move v2, v1

    :goto_1a5
    iget v3, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastLoggedShift:F

    sub-float v3, v2, v3

    invoke-static {v3}, Ljava/lang/Math;->abs(F)F

    move-result v3

    cmpl-float v3, v3, v17

    if-ltz v3, :cond_1ed

    .line 348
    iput v2, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastLoggedShift:F

    .line 349
    sget-object v3, Ljava/util/Locale;->US:Ljava/util/Locale;

    .line 351
    invoke-static {v2}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object v2

    invoke-static {v0}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object v17

    invoke-static {v1}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object v18

    .line 352
    const-string v6, "-"

    if-eqz v11, :cond_1c8

    move-object/from16 v19, v11

    goto :goto_1ca

    :cond_1c8
    move-object/from16 v19, v6

    .line 353
    :goto_1ca
    invoke-static/range {v16 .. v16}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitText(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Ljava/lang/String;

    move-result-object v7

    if-eqz v7, :cond_1d4

    invoke-static/range {v16 .. v16}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitText(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Ljava/lang/String;

    move-result-object v6

    :cond_1d4
    move-object/from16 v20, v6

    .line 354
    invoke-static/range {p6 .. p6}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v21

    move-object/from16 v16, v2

    move-object/from16 v22, v5

    filled-new-array/range {v16 .. v22}, [Ljava/lang/Object;

    move-result-object v2

    .line 349
    const-string v5, "shift=%.1f txL=%.1f txR=%.1f m1=%s h2=%s snap=%b fam=%s"

    invoke-static {v3, v5, v2}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    const-string v3, "MiSansColonOneKerning"

    invoke-static {v3, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 357
    :cond_1ed
    const/4 v2, 0x5

    new-array v3, v2, [F

    aput v0, v3, v23

    aput v0, v3, v27

    aput v0, v3, v24

    aput v1, v3, v25

    aput v1, v3, v26

    .line 359
    if-eqz v11, :cond_20b

    iget-object v0, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastMinuteTens:Ljava/lang/String;

    if-eqz v0, :cond_20b

    iget-object v0, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastMinuteTens:Ljava/lang/String;

    .line 360
    invoke-virtual {v11, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_20b

    move/from16 v0, v27

    goto :goto_20d

    :cond_20b
    move/from16 v0, v23

    .line 361
    :goto_20d
    if-eqz v11, :cond_211

    .line 362
    iput-object v11, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastMinuteTens:Ljava/lang/String;

    .line 365
    :cond_211
    move/from16 v1, v23

    :goto_213
    const/4 v2, 0x5

    if-ge v1, v2, :cond_227

    .line 366
    aget-object v2, v8, v1

    if-eqz v2, :cond_224

    .line 367
    iget-object v2, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget-object v5, v8, v1

    invoke-virtual {v5}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getTranslationX()F

    move-result v5

    aput v5, v2, v1

    .line 365
    :cond_224
    add-int/lit8 v1, v1, 0x1

    goto :goto_213

    .line 371
    :cond_227
    if-eqz p6, :cond_247

    .line 372
    move/from16 v0, v23

    :goto_22b
    const/4 v2, 0x5

    if-ge v0, v2, :cond_243

    .line 373
    iget-object v1, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget v2, v3, v0

    aput v2, v1, v0

    .line 374
    iget-object v1, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    aget v2, v3, v0

    aput v2, v1, v0

    .line 375
    iget-object v1, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->endTx:[F

    aget v2, v3, v0

    aput v2, v1, v0

    .line 372
    add-int/lit8 v0, v0, 0x1

    goto :goto_22b

    .line 377
    :cond_243
    invoke-static {v8, v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyTxArray([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;[F)V

    .line 378
    return-void

    .line 381
    :cond_247
    if-eqz v4, :cond_2ea

    .line 382
    const/4 v2, 0x5

    new-array v0, v2, [I

    .line 383
    nop

    .line 384
    move/from16 v1, v23

    move v4, v1

    :goto_250
    if-ge v1, v2, :cond_267

    .line 385
    aget-object v2, v8, v1

    move/from16 v5, v27

    invoke-static {v2, v5}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I

    move-result v2

    aput v2, v0, v1

    .line 386
    aget v2, v0, v1

    if-lez v2, :cond_261

    const/4 v4, 0x1

    .line 384
    :cond_261
    add-int/lit8 v1, v1, 0x1

    const/4 v2, 0x5

    const/16 v27, 0x1

    goto :goto_250

    .line 388
    :cond_267
    if-eqz v4, :cond_2c2

    .line 389
    iget-boolean v1, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->hasLaidLeft:Z

    if-eqz v1, :cond_2b1

    if-nez v10, :cond_275

    invoke-static {v9}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v1

    if-eqz v1, :cond_2b1

    .line 390
    :cond_275
    nop

    .line 391
    move/from16 v1, v23

    move v5, v1

    :goto_279
    const/4 v2, 0x5

    if-ge v1, v2, :cond_29e

    .line 392
    iget-object v2, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->laidLeft:[I

    aget v2, v2, v1

    aget v4, v0, v1

    sub-int/2addr v2, v4

    .line 393
    if-eqz v2, :cond_295

    .line 394
    iget-object v4, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    aget v5, v4, v1

    int-to-float v2, v2

    add-float/2addr v5, v2

    aput v5, v4, v1

    .line 395
    iget-object v4, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget v5, v4, v1

    add-float/2addr v5, v2

    aput v5, v4, v1

    .line 396
    const/4 v5, 0x1

    .line 398
    :cond_295
    iget-object v2, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->laidLeft:[I

    aget v4, v0, v1

    aput v4, v2, v1

    .line 391
    add-int/lit8 v1, v1, 0x1

    goto :goto_279

    .line 400
    :cond_29e
    if-nez v5, :cond_2a8

    invoke-static {v9}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v0

    if-eqz v0, :cond_2a7

    goto :goto_2a8

    .line 405
    :cond_2a7
    goto :goto_2c2

    .line 401
    :cond_2a8
    :goto_2a8
    iget-object v0, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    invoke-static {v8, v0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyTxArray([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;[F)V

    .line 402
    invoke-static {v8, v9, v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->startOrRetargetAnimator([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[F)V

    .line 403
    return-void

    .line 406
    :cond_2b1
    move/from16 v1, v23

    :goto_2b3
    const/4 v2, 0x5

    if-ge v1, v2, :cond_2bf

    .line 407
    iget-object v2, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->laidLeft:[I

    aget v4, v0, v1

    aput v4, v2, v1

    .line 406
    add-int/lit8 v1, v1, 0x1

    goto :goto_2b3

    .line 409
    :cond_2bf
    const/4 v5, 0x1

    iput-boolean v5, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->hasLaidLeft:Z

    .line 412
    :cond_2c2
    :goto_2c2
    invoke-static {v9}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v0

    if-eqz v0, :cond_2cc

    .line 413
    invoke-static {v8, v9, v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->startOrRetargetAnimator([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[F)V

    .line 414
    return-void

    .line 416
    :cond_2cc
    move/from16 v0, v23

    :goto_2ce
    const/4 v2, 0x5

    if-ge v0, v2, :cond_2e6

    .line 417
    iget-object v1, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget v2, v3, v0

    aput v2, v1, v0

    .line 418
    iget-object v1, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    aget v2, v3, v0

    aput v2, v1, v0

    .line 419
    iget-object v1, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->endTx:[F

    aget v2, v3, v0

    aput v2, v1, v0

    .line 416
    add-int/lit8 v0, v0, 0x1

    goto :goto_2ce

    .line 421
    :cond_2e6
    invoke-static {v8, v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyTxArray([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;[F)V

    .line 422
    return-void

    .line 425
    :cond_2ea
    move/from16 v5, v27

    if-eqz p1, :cond_2f3

    if-nez p2, :cond_2f2

    if-eqz v0, :cond_2f3

    :cond_2f2
    goto :goto_2f5

    :cond_2f3
    move/from16 v5, v23

    .line 426
    :goto_2f5
    if-eqz v5, :cond_2fd

    .line 427
    iput-wide v12, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastRolloverMs:J

    .line 428
    invoke-static {v8, v9, v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->startOrRetargetAnimator([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[F)V

    .line 429
    return-void

    .line 431
    :cond_2fd
    invoke-static {v9}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v0

    if-nez v0, :cond_324

    if-eqz v10, :cond_306

    goto :goto_324

    .line 436
    :cond_306
    move/from16 v0, v23

    :goto_308
    const/4 v2, 0x5

    if-ge v0, v2, :cond_320

    .line 437
    iget-object v1, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget v2, v3, v0

    aput v2, v1, v0

    .line 438
    iget-object v1, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    aget v2, v3, v0

    aput v2, v1, v0

    .line 439
    iget-object v1, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->endTx:[F

    aget v2, v3, v0

    aput v2, v1, v0

    .line 436
    add-int/lit8 v0, v0, 0x1

    goto :goto_308

    .line 441
    :cond_320
    invoke-static {v8, v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyTxArray([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;[F)V

    .line 442
    return-void

    .line 432
    :cond_324
    :goto_324
    invoke-static {v8, v9, v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->startOrRetargetAnimator([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[F)V

    .line 433
    return-void

    .line 262
    :cond_328
    :goto_328
    if-eqz v9, :cond_347

    .line 263
    iget v1, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    if-lez v1, :cond_331

    if-nez p5, :cond_331

    .line 264
    return-void

    .line 266
    :cond_331
    iget-object v1, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v1, :cond_33c

    .line 267
    iget-object v1, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {v1}, Landroid/animation/ValueAnimator;->cancel()V

    .line 268
    iput-object v11, v9, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 270
    :cond_33c
    const/4 v2, 0x5

    new-array v1, v2, [F

    invoke-static {v8, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyTxArray([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;[F)V

    .line 271
    sget-object v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v1, v0}, Ljava/util/WeakHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 273
    :cond_347
    return-void
.end method

.method private static applyTxArray([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;[F)V
    .registers 5

    .line 652
    const/4 v0, 0x0

    :goto_1
    const/4 v1, 0x5

    if-ge v0, v1, :cond_12

    .line 653
    aget-object v1, p0, v0

    if-eqz v1, :cond_f

    .line 654
    aget-object v1, p0, v0

    aget v2, p1, v0

    invoke-virtual {v1, v2}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->setTranslationX(F)V

    .line 652
    :cond_f
    add-int/lit8 v0, v0, 0x1

    goto :goto_1

    .line 657
    :cond_12
    return-void
.end method

.method private static bumpFreeze(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;IZ)V
    .registers 10

    .line 207
    if-nez p0, :cond_3

    return-void

    .line 208
    :cond_3
    sget-object v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v1, p0}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    .line 209
    if-lez p1, :cond_38

    .line 210
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isMiSansFamily(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_1a

    if-nez v1, :cond_1a

    .line 211
    return-void

    .line 213
    :cond_1a
    const/4 v2, 0x0

    if-nez v1, :cond_27

    .line 214
    new-instance v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    invoke-direct {v1, v2}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;-><init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper-IA;)V

    .line 215
    sget-object v3, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v3, p0, v1}, Ljava/util/WeakHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 217
    :cond_27
    iget-object v0, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v0, :cond_32

    .line 218
    iget-object v0, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {v0}, Landroid/animation/ValueAnimator;->cancel()V

    .line 219
    iput-object v2, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 221
    :cond_32
    iget v0, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    add-int/2addr v0, p1

    iput v0, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    goto :goto_73

    .line 222
    :cond_38
    if-gez p1, :cond_73

    .line 223
    if-eqz v1, :cond_4a

    iget v2, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    if-lez v2, :cond_4a

    .line 224
    iget v2, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    add-int/2addr v2, p1

    const/4 v3, 0x0

    invoke-static {v3, v2}, Ljava/lang/Math;->max(II)I

    move-result v2

    iput v2, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    .line 226
    :cond_4a
    if-eqz p2, :cond_73

    if-eqz v1, :cond_52

    iget v2, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    if-nez v2, :cond_73

    .line 227
    :cond_52
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isMiSansFamily(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_67

    .line 228
    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v1, 0x0

    const/4 v2, 0x0

    const/4 v3, 0x0

    const/4 v4, 0x1

    move-object v0, p0

    invoke-static/range {v0 .. v6}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    goto :goto_73

    .line 229
    :cond_67
    if-eqz v1, :cond_73

    .line 230
    const/4 v5, 0x1

    const/4 v6, 0x0

    const/4 v1, 0x0

    const/4 v2, 0x0

    const/4 v3, 0x0

    const/4 v4, 0x0

    move-object v0, p0

    invoke-static/range {v0 .. v6}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 234
    :cond_73
    :goto_73
    return-void
.end method

.method private static computeExactShift(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;ZLjava/lang/String;F)F
    .registers 23

    .line 460
    move-object/from16 v0, p1

    move-object/from16 v1, p2

    move/from16 v2, p4

    const/4 v3, 0x0

    :try_start_7
    invoke-static {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getVisibleTextView(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Landroid/widget/TextView;

    move-result-object v4

    .line 461
    invoke-static {v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getVisibleTextView(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Landroid/widget/TextView;

    move-result-object v5

    .line 462
    invoke-static/range {p3 .. p3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getVisibleTextView(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Landroid/widget/TextView;

    move-result-object v6

    .line 463
    if-eqz v6, :cond_cf

    if-nez v5, :cond_19

    goto/16 :goto_cf

    .line 464
    :cond_19
    invoke-virtual {v6}, Landroid/widget/TextView;->getPaint()Landroid/text/TextPaint;

    move-result-object v7

    .line 465
    invoke-virtual {v5}, Landroid/widget/TextView;->getPaint()Landroid/text/TextPaint;

    move-result-object v8

    .line 466
    if-eqz v4, :cond_28

    invoke-virtual {v4}, Landroid/widget/TextView;->getPaint()Landroid/text/TextPaint;

    move-result-object v9

    goto :goto_29

    :cond_28
    move-object v9, v7

    .line 467
    :goto_29
    if-eqz v7, :cond_ce

    if-eqz v8, :cond_ce

    if-nez v9, :cond_31

    goto/16 :goto_ce

    .line 468
    :cond_31
    invoke-virtual {v7}, Landroid/graphics/Paint;->getTextSize()F

    move-result v10

    .line 469
    const/high16 v11, 0x3f800000    # 1.0f

    cmpg-float v11, v10, v11

    if-gtz v11, :cond_3d

    move/from16 v10, p6

    .line 471
    :cond_3d
    invoke-static {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitText(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Ljava/lang/String;

    move-result-object v11

    .line 472
    const/4 v12, 0x1

    const/4 v13, 0x0

    if-eqz v11, :cond_5b

    invoke-virtual {v11}, Ljava/lang/String;->length()I

    move-result v14

    if-ne v14, v12, :cond_5b

    .line 473
    invoke-virtual {v11, v13}, Ljava/lang/String;->charAt(I)C

    move-result v14

    const/16 v15, 0x30

    if-lt v14, v15, :cond_5b

    invoke-virtual {v11, v13}, Ljava/lang/String;->charAt(I)C

    move-result v14

    const/16 v15, 0x39

    if-le v14, v15, :cond_5d

    .line 474
    :cond_5b
    const-string v11, "5"

    .line 477
    :cond_5d
    move-object/from16 v14, p5

    invoke-static {v14, v9, v8, v7, v11}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getGlyphMetrics(Ljava/lang/String;Landroid/graphics/Paint;Landroid/graphics/Paint;Landroid/graphics/Paint;Ljava/lang/String;)[F

    move-result-object v7

    .line 478
    aget v8, v7, v13

    .line 479
    aget v9, v7, v12

    .line 480
    const/4 v11, 0x2

    aget v11, v7, v11

    .line 481
    const/4 v12, 0x3

    aget v12, v7, v12

    .line 482
    const/4 v13, 0x4

    aget v13, v7, v13

    .line 483
    const/4 v14, 0x5

    aget v7, v7, v14

    .line 485
    invoke-static {v0, v2}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I

    move-result v14

    .line 486
    invoke-static {v1, v2}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I

    move-result v15

    .line 487
    invoke-static/range {p3 .. p4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I

    move-result v2

    .line 490
    if-eqz v4, :cond_b8

    if-le v2, v15, :cond_b8

    if-le v15, v14, :cond_b8

    .line 491
    invoke-static {v0, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getGlyphOriginX(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Landroid/widget/TextView;)F

    move-result v0

    .line 492
    invoke-static {v1, v5}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getGlyphOriginX(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Landroid/widget/TextView;)F

    move-result v1

    .line 493
    move-object/from16 v4, p3

    invoke-static {v4, v6}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getGlyphOriginX(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Landroid/widget/TextView;)F

    move-result v4

    .line 494
    invoke-static {v0}, Ljava/lang/Float;->isNaN(F)Z

    move-result v5

    if-nez v5, :cond_b2

    invoke-static {v1}, Ljava/lang/Float;->isNaN(F)Z

    move-result v5

    if-nez v5, :cond_b2

    invoke-static {v4}, Ljava/lang/Float;->isNaN(F)Z

    move-result v5
    :try_end_a3
    .catchall {:try_start_7 .. :try_end_a3} :catchall_d0

    if-nez v5, :cond_b2

    .line 495
    int-to-float v5, v14

    add-float/2addr v5, v0

    add-float/2addr v5, v8

    .line 496
    int-to-float v0, v15

    add-float/2addr v0, v1

    add-float/2addr v11, v0

    .line 497
    add-float/2addr v0, v12

    .line 498
    int-to-float v1, v2

    add-float/2addr v1, v4

    add-float/2addr v1, v7

    .line 499
    sub-float/2addr v11, v5

    .line 500
    sub-float/2addr v1, v0

    .line 501
    goto :goto_b7

    .line 502
    :cond_b2
    sub-float/2addr v9, v8

    add-float/2addr v11, v9

    .line 503
    sub-float/2addr v13, v12

    add-float v1, v13, v7

    .line 505
    :goto_b7
    goto :goto_bd

    .line 506
    :cond_b8
    sub-float/2addr v9, v8

    add-float/2addr v11, v9

    .line 507
    sub-float/2addr v13, v12

    add-float v1, v13, v7

    .line 510
    :goto_bd
    sub-float/2addr v1, v11

    .line 511
    cmpg-float v0, v1, v3

    if-gez v0, :cond_c3

    goto :goto_c4

    :cond_c3
    move v3, v1

    .line 512
    :goto_c4
    const v0, 0x3f0ccccd    # 0.55f

    mul-float/2addr v10, v0

    .line 513
    cmpl-float v0, v3, v10

    if-lez v0, :cond_cd

    move v3, v10

    .line 514
    :cond_cd
    return v3

    .line 467
    :cond_ce
    :goto_ce
    return v3

    .line 463
    :cond_cf
    :goto_cf
    return v3

    .line 515
    :catchall_d0
    move-exception v0

    .line 516
    invoke-static {v0}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "computeExactShift err: "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "MiSansColonOneKerning"

    invoke-static {v1, v0}, Landroid/util/Log;->w(Ljava/lang/String;Ljava/lang/String;)I

    .line 517
    return v3
.end method

.method private static getDigitText(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Ljava/lang/String;
    .registers 3

    .line 683
    invoke-static {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getVisibleTextView(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Landroid/widget/TextView;

    move-result-object p0

    .line 684
    const/4 v0, 0x0

    if-nez p0, :cond_8

    return-object v0

    .line 685
    :cond_8
    invoke-virtual {p0}, Landroid/widget/TextView;->getText()Ljava/lang/CharSequence;

    move-result-object p0

    .line 686
    if-eqz p0, :cond_1e

    invoke-interface {p0}, Ljava/lang/CharSequence;->length()I

    move-result v1

    if-nez v1, :cond_15

    goto :goto_1e

    .line 687
    :cond_15
    invoke-interface {p0}, Ljava/lang/CharSequence;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 686
    :cond_1e
    :goto_1e
    return-object v0
.end method

.method private static getDigitTextSize(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)F
    .registers 1

    .line 691
    invoke-static {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getVisibleTextView(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Landroid/widget/TextView;

    move-result-object p0

    .line 692
    if-eqz p0, :cond_b

    invoke-virtual {p0}, Landroid/widget/TextView;->getTextSize()F

    move-result p0

    goto :goto_c

    :cond_b
    const/4 p0, 0x0

    :goto_c
    return p0
.end method

.method private static getDigitWidth(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I
    .registers 2

    .line 696
    const/4 v0, 0x0

    if-nez p0, :cond_4

    return v0

    .line 697
    :cond_4
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    .line 698
    if-nez p0, :cond_b

    return v0

    .line 699
    :cond_b
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getWidth()I

    move-result v0

    .line 700
    if-lez v0, :cond_12

    goto :goto_16

    :cond_12
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getMeasuredWidth()I

    move-result v0

    :goto_16
    return v0
.end method

.method private static getGlyphMetrics(Ljava/lang/String;Landroid/graphics/Paint;Landroid/graphics/Paint;Landroid/graphics/Paint;Ljava/lang/String;)[F
    .registers 16

    .line 523
    invoke-virtual {p3}, Landroid/graphics/Paint;->getTypeface()Landroid/graphics/Typeface;

    move-result-object v0

    .line 524
    invoke-virtual {p2}, Landroid/graphics/Paint;->getTypeface()Landroid/graphics/Typeface;

    move-result-object v1

    .line 525
    invoke-static {v0}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v0

    invoke-static {v1}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v1

    .line 526
    invoke-virtual {p3}, Landroid/graphics/Paint;->getTextSize()F

    move-result v2

    const/high16 v3, 0x40000000    # 2.0f

    mul-float/2addr v2, v3

    invoke-static {v2}, Ljava/lang/Math;->round(F)I

    move-result v2

    .line 527
    invoke-virtual {p2}, Landroid/graphics/Paint;->getTextSize()F

    move-result v4

    mul-float/2addr v4, v3

    invoke-static {v4}, Ljava/lang/Math;->round(F)I

    move-result v3

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v4, "|"

    invoke-virtual {p0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    .line 529
    sget-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->GLYPH_METRICS_CACHE:Landroid/util/LruCache;

    invoke-virtual {v0, p0}, Landroid/util/LruCache;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [F

    .line 530
    if-eqz v0, :cond_66

    return-object v0

    .line 532
    :cond_66
    new-instance v7, Landroid/graphics/Path;

    invoke-direct {v7}, Landroid/graphics/Path;-><init>()V

    .line 533
    new-instance v0, Landroid/graphics/RectF;

    invoke-direct {v0}, Landroid/graphics/RectF;-><init>()V

    .line 535
    invoke-virtual {p4}, Ljava/lang/String;->length()I

    move-result v4

    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v3, 0x0

    move-object v1, p1

    move-object v2, p4

    invoke-virtual/range {v1 .. v7}, Landroid/graphics/Paint;->getTextPath(Ljava/lang/String;IIFFLandroid/graphics/Path;)V

    .line 536
    const/4 p1, 0x1

    invoke-virtual {v7, v0, p1}, Landroid/graphics/Path;->computeBounds(Landroid/graphics/RectF;Z)V

    .line 537
    invoke-virtual {v1, v2}, Landroid/graphics/Paint;->measureText(Ljava/lang/String;)F

    move-result p4

    .line 538
    invoke-virtual {v0}, Landroid/graphics/RectF;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_8f

    const v1, 0x3f6147ae    # 0.88f

    mul-float/2addr v1, p4

    goto :goto_91

    :cond_8f
    iget v1, v0, Landroid/graphics/RectF;->right:F

    :goto_91
    move v8, v1

    .line 540
    invoke-virtual {v7}, Landroid/graphics/Path;->reset()V

    .line 541
    const/4 v5, 0x0

    const/4 v6, 0x0

    const-string v2, ":"

    const/4 v3, 0x0

    const/4 v4, 0x1

    move-object v1, p2

    invoke-virtual/range {v1 .. v7}, Landroid/graphics/Paint;->getTextPath(Ljava/lang/String;IIFFLandroid/graphics/Path;)V

    .line 542
    invoke-virtual {v7, v0, p1}, Landroid/graphics/Path;->computeBounds(Landroid/graphics/RectF;Z)V

    .line 543
    const-string p2, ":"

    invoke-virtual {v1, p2}, Landroid/graphics/Paint;->measureText(Ljava/lang/String;)F

    move-result p2

    .line 544
    invoke-virtual {v0}, Landroid/graphics/RectF;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_b3

    const v1, 0x3e99999a    # 0.3f

    mul-float/2addr v1, p2

    goto :goto_b5

    :cond_b3
    iget v1, v0, Landroid/graphics/RectF;->left:F

    :goto_b5
    move v9, v1

    .line 545
    invoke-virtual {v0}, Landroid/graphics/RectF;->isEmpty()Z

    move-result v1

    if-eqz v1, :cond_c1

    const v1, 0x3f333333    # 0.7f

    mul-float/2addr v1, p2

    goto :goto_c3

    :cond_c1
    iget v1, v0, Landroid/graphics/RectF;->right:F

    :goto_c3
    move v10, v1

    .line 547
    invoke-virtual {v7}, Landroid/graphics/Path;->reset()V

    .line 548
    const/4 v5, 0x0

    const/4 v6, 0x0

    const-string v2, "1"

    const/4 v3, 0x0

    const/4 v4, 0x1

    move-object v1, p3

    invoke-virtual/range {v1 .. v7}, Landroid/graphics/Paint;->getTextPath(Ljava/lang/String;IIFFLandroid/graphics/Path;)V

    .line 549
    invoke-virtual {v7, v0, p1}, Landroid/graphics/Path;->computeBounds(Landroid/graphics/RectF;Z)V

    .line 551
    invoke-virtual {v0}, Landroid/graphics/RectF;->isEmpty()Z

    move-result p3

    const/4 v2, 0x4

    if-eqz p3, :cond_e6

    .line 552
    const-string p3, "1"

    invoke-virtual {v1, p3}, Landroid/graphics/Paint;->measureText(Ljava/lang/String;)F

    move-result p3

    const v0, 0x3eb33333    # 0.35f

    mul-float/2addr p3, v0

    goto :goto_136

    .line 554
    :cond_e6
    iget p3, v0, Landroid/graphics/RectF;->bottom:F

    iget v1, v0, Landroid/graphics/RectF;->top:F

    sub-float/2addr p3, v1

    .line 555
    iget v1, v0, Landroid/graphics/RectF;->top:F

    const v3, 0x3f0ccccd    # 0.55f

    mul-float/2addr v3, p3

    add-float/2addr v1, v3

    invoke-static {v1}, Ljava/lang/Math;->round(F)I

    move-result v1

    .line 556
    iget v3, v0, Landroid/graphics/RectF;->top:F

    const v4, 0x3f47ae14    # 0.78f

    mul-float/2addr p3, v4

    add-float/2addr v3, p3

    invoke-static {v3}, Ljava/lang/Math;->round(F)I

    move-result p3

    .line 557
    if-gt p3, v1, :cond_105

    add-int/lit8 p3, v1, 0x2

    .line 558
    :cond_105
    new-instance v3, Landroid/graphics/Region;

    iget v4, v0, Landroid/graphics/RectF;->left:F

    float-to-double v4, v4

    .line 559
    invoke-static {v4, v5}, Ljava/lang/Math;->floor(D)D

    move-result-wide v4

    double-to-int v4, v4

    sub-int/2addr v4, v2

    iget v5, v0, Landroid/graphics/RectF;->right:F

    float-to-double v5, v5

    .line 560
    invoke-static {v5, v6}, Ljava/lang/Math;->ceil(D)D

    move-result-wide v5

    double-to-int v5, v5

    add-int/2addr v5, v2

    invoke-direct {v3, v4, v1, v5, p3}, Landroid/graphics/Region;-><init>(IIII)V

    .line 561
    new-instance p3, Landroid/graphics/Region;

    invoke-direct {p3}, Landroid/graphics/Region;-><init>()V

    .line 562
    invoke-virtual {p3, v7, v3}, Landroid/graphics/Region;->setPath(Landroid/graphics/Path;Landroid/graphics/Region;)Z

    .line 563
    invoke-virtual {p3}, Landroid/graphics/Region;->getBounds()Landroid/graphics/Rect;

    move-result-object p3

    .line 564
    if-eqz p3, :cond_134

    invoke-virtual {p3}, Landroid/graphics/Rect;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_134

    iget p3, p3, Landroid/graphics/Rect;->left:I

    int-to-float p3, p3

    goto :goto_136

    :cond_134
    iget p3, v0, Landroid/graphics/RectF;->left:F

    .line 567
    :goto_136
    const/4 v0, 0x6

    new-array v0, v0, [F

    const/4 v1, 0x0

    aput v8, v0, v1

    aput p4, v0, p1

    const/4 p1, 0x2

    aput v9, v0, p1

    const/4 p1, 0x3

    aput v10, v0, p1

    aput p2, v0, v2

    const/4 p1, 0x5

    aput p3, v0, p1

    .line 568
    sget-object p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->GLYPH_METRICS_CACHE:Landroid/util/LruCache;

    invoke-virtual {p1, p0, v0}, Landroid/util/LruCache;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 569
    return-object v0
.end method

.method private static getGlyphOriginX(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Landroid/widget/TextView;)F
    .registers 6

    .line 573
    const/high16 v0, 0x7fc00000    # Float.NaN

    if-eqz p0, :cond_64

    if-nez p1, :cond_7

    goto :goto_64

    .line 574
    :cond_7
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    .line 575
    if-nez p0, :cond_e

    return v0

    .line 576
    :cond_e
    invoke-virtual {p1}, Landroid/widget/TextView;->getLayout()Landroid/text/Layout;

    move-result-object v1

    .line 577
    if-eqz v1, :cond_20

    invoke-virtual {v1}, Landroid/text/Layout;->getLineCount()I

    move-result v2

    if-lez v2, :cond_20

    const/4 v2, 0x0

    invoke-virtual {v1, v2}, Landroid/text/Layout;->getLineLeft(I)F

    move-result v2

    goto :goto_21

    :cond_20
    const/4 v2, 0x0

    .line 578
    :goto_21
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getWidth()I

    move-result v3

    if-lez v3, :cond_3a

    invoke-virtual {p1}, Landroid/widget/TextView;->getWidth()I

    move-result v3

    if-lez v3, :cond_3a

    .line 579
    invoke-virtual {p1}, Landroid/widget/TextView;->getLeft()I

    move-result p0

    int-to-float p0, p0

    invoke-virtual {p1}, Landroid/widget/TextView;->getCompoundPaddingLeft()I

    move-result p1

    int-to-float p1, p1

    add-float/2addr p0, p1

    add-float/2addr p0, v2

    return p0

    .line 581
    :cond_3a
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getMeasuredWidth()I

    move-result v3

    if-lez v3, :cond_63

    invoke-virtual {p1}, Landroid/widget/TextView;->getMeasuredWidth()I

    move-result v3

    if-lez v3, :cond_63

    if-eqz v1, :cond_63

    .line 582
    invoke-virtual {v1}, Landroid/text/Layout;->getLineCount()I

    move-result v1

    if-lez v1, :cond_63

    .line 583
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getMeasuredWidth()I

    move-result p0

    invoke-virtual {p1}, Landroid/widget/TextView;->getMeasuredWidth()I

    move-result v0

    sub-int/2addr p0, v0

    int-to-float p0, p0

    const/high16 v0, 0x3f000000    # 0.5f

    mul-float/2addr p0, v0

    .line 584
    invoke-virtual {p1}, Landroid/widget/TextView;->getCompoundPaddingLeft()I

    move-result p1

    int-to-float p1, p1

    add-float/2addr p0, p1

    add-float/2addr p0, v2

    .line 583
    return p0

    .line 586
    :cond_63
    return v0

    .line 573
    :cond_64
    :goto_64
    return v0
.end method

.method private static getLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Z)I
    .registers 3

    .line 704
    const/4 v0, 0x0

    if-nez p0, :cond_4

    return v0

    .line 705
    :cond_4
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    .line 706
    if-nez p0, :cond_b

    return v0

    .line 707
    :cond_b
    if-eqz p1, :cond_18

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getWidth()I

    move-result p1

    if-lez p1, :cond_18

    .line 708
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLeft()I

    move-result p0

    return p0

    .line 710
    :cond_18
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object p1

    .line 711
    instance-of v0, p1, Landroid/widget/FrameLayout$LayoutParams;

    if-eqz v0, :cond_25

    .line 712
    check-cast p1, Landroid/widget/FrameLayout$LayoutParams;

    iget p0, p1, Landroid/widget/FrameLayout$LayoutParams;->leftMargin:I

    return p0

    .line 714
    :cond_25
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLeft()I

    move-result p0

    return p0
.end method

.method private static getTopMargin(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I
    .registers 3

    .line 718
    const/4 v0, 0x0

    if-nez p0, :cond_4

    return v0

    .line 719
    :cond_4
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    .line 720
    if-nez p0, :cond_b

    return v0

    .line 721
    :cond_b
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v0

    .line 722
    instance-of v1, v0, Landroid/widget/FrameLayout$LayoutParams;

    if-eqz v1, :cond_18

    .line 723
    check-cast v0, Landroid/widget/FrameLayout$LayoutParams;

    iget p0, v0, Landroid/widget/FrameLayout$LayoutParams;->topMargin:I

    return p0

    .line 725
    :cond_18
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getTop()I

    move-result p0

    return p0
.end method

.method private static getVisibleTextView(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Landroid/widget/TextView;
    .registers 2

    .line 676
    const/4 v0, 0x0

    if-nez p0, :cond_4

    return-object v0

    .line 677
    :cond_4
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    .line 678
    if-nez p0, :cond_b

    return-object v0

    .line 679
    :cond_b
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getVisibleTextView()Lcom/oplus/keyguard/clock/digital/widget/MyCustomizedTextView;

    move-result-object p0

    return-object p0
.end method

.method private static isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z
    .registers 2

    .line 660
    if-eqz p0, :cond_18

    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v0, :cond_18

    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 661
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

    .line 660
    :goto_19
    return p0
.end method

.method private static isMiSansFamily(Ljava/lang/String;)Z
    .registers 2

    .line 58
    if-eqz p0, :cond_c

    const-string v0, "MiSans"

    invoke-virtual {p0, v0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p0

    if-eqz p0, :cond_c

    const/4 p0, 0x1

    goto :goto_d

    :cond_c
    const/4 p0, 0x0

    :goto_d
    return p0
.end method

.method private static isScreenInteractive(Landroid/view/View;)Z
    .registers 2

    .line 666
    :try_start_0
    invoke-virtual {p0}, Landroid/view/View;->getContext()Landroid/content/Context;

    move-result-object p0

    .line 667
    if-eqz p0, :cond_16

    .line 668
    const-string v0, "power"

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/os/PowerManager;

    .line 669
    if-eqz p0, :cond_16

    invoke-virtual {p0}, Landroid/os/PowerManager;->isInteractive()Z

    move-result p0
    :try_end_14
    .catchall {:try_start_0 .. :try_end_14} :catchall_15

    return p0

    .line 671
    :catchall_15
    move-exception p0

    :cond_16
    nop

    .line 672
    const/4 p0, 0x1

    return p0
.end method

.method public static onAnimatedTimeChange(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 9

    .line 86
    if-nez p0, :cond_3

    return-void

    .line 87
    :cond_3
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isAttachedToWindow()Z

    move-result v0

    if-eqz v0, :cond_1d

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isShown()Z

    move-result v0

    if-eqz v0, :cond_1d

    .line 88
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

    .line 89
    const/4 v6, 0x0

    const/4 v7, 0x0

    const/4 v3, 0x1

    const/4 v4, 0x0

    const/4 v5, 0x0

    move-object v1, p0

    invoke-static/range {v1 .. v7}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 90
    return-void
.end method

.method public static onDetached(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 2

    .line 113
    if-nez p0, :cond_3

    return-void

    .line 114
    :cond_3
    sget-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v0, p0}, Ljava/util/WeakHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    .line 115
    if-eqz p0, :cond_19

    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v0, :cond_19

    .line 116
    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {v0}, Landroid/animation/ValueAnimator;->cancel()V

    .line 117
    const/4 v0, 0x0

    iput-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 119
    :cond_19
    return-void
.end method

.method public static onGeometryChanged(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 8

    .line 81
    if-nez p0, :cond_3

    return-void

    .line 82
    :cond_3
    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v1, 0x0

    const/4 v2, 0x0

    const/4 v3, 0x1

    const/4 v4, 0x0

    move-object v0, p0

    invoke-static/range {v0 .. v6}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 83
    return-void
.end method

.method public static onImmediateUpdate(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 16

    .line 62
    if-nez p0, :cond_3

    return-void

    .line 63
    :cond_3
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isMiSansFamily(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_18

    .line 64
    const/4 v6, 0x1

    const/4 v7, 0x0

    const/4 v2, 0x0

    const/4 v3, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x0

    move-object v1, p0

    invoke-static/range {v1 .. v7}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 65
    return-void

    .line 67
    :cond_18
    move-object v1, p0

    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isAttachedToWindow()Z

    move-result p0

    if-eqz p0, :cond_33

    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isShown()Z

    move-result p0

    if-eqz p0, :cond_33

    .line 68
    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getWidth()I

    move-result p0

    if-lez p0, :cond_33

    invoke-static {v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isScreenInteractive(Landroid/view/View;)Z

    move-result p0

    if-eqz p0, :cond_33

    const/4 p0, 0x1

    goto :goto_34

    :cond_33
    const/4 p0, 0x0

    :goto_34
    move v9, p0

    .line 69
    const/4 v13, 0x0

    const/4 v14, 0x0

    const/4 v10, 0x0

    const/4 v11, 0x0

    const/4 v12, 0x0

    move-object v8, v1

    invoke-static/range {v8 .. v14}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 70
    return-void
.end method

.method public static onLayout(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 9

    .line 73
    if-nez p0, :cond_3

    return-void

    .line 74
    :cond_3
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isMiSansFamily(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_16

    sget-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v0, p0}, Ljava/util/WeakHashMap;->containsKey(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_16

    .line 75
    return-void

    .line 77
    :cond_16
    const/4 v6, 0x0

    const/4 v7, 0x0

    const/4 v2, 0x0

    const/4 v3, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x1

    move-object v1, p0

    invoke-static/range {v1 .. v7}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 78
    return-void
.end method

.method public static onRefreshTimeText(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;Lcom/oplus/keyguard/clock/digital/domain/state/SingleClockViewState;Lcom/oplus/keyguard/clock/digital/domain/state/SingleClockViewState;)V
    .registers 13

    .line 97
    if-nez p0, :cond_3

    return-void

    .line 98
    :cond_3
    nop

    .line 99
    const/4 v0, 0x0

    if-eqz p1, :cond_12

    .line 100
    invoke-virtual {p1}, Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;->getToState()Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;

    move-result-object p1

    .line 101
    if-eqz p1, :cond_12

    .line 102
    invoke-virtual {p1}, Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;->isOneShotAnim()Z

    move-result p1

    goto :goto_13

    .line 105
    :cond_12
    move p1, v0

    :goto_13
    const/4 v1, 0x1

    if-eqz p2, :cond_26

    if-eqz p3, :cond_26

    .line 106
    invoke-virtual {p2}, Lcom/oplus/keyguard/clock/digital/domain/state/SingleClockViewState;->getTime()J

    move-result-wide v2

    invoke-virtual {p3}, Lcom/oplus/keyguard/clock/digital/domain/state/SingleClockViewState;->getTime()J

    move-result-wide p2

    cmp-long p2, v2, p2

    if-eqz p2, :cond_26

    move v4, v1

    goto :goto_27

    :cond_26
    move v4, v0

    .line 107
    :goto_27
    if-nez p1, :cond_43

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isAttachedToWindow()Z

    move-result p1

    if-eqz p1, :cond_43

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isShown()Z

    move-result p1

    if-eqz p1, :cond_43

    .line 108
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getWidth()I

    move-result p1

    if-lez p1, :cond_43

    invoke-static {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isScreenInteractive(Landroid/view/View;)Z

    move-result p1

    if-eqz p1, :cond_43

    move v3, v1

    goto :goto_44

    :cond_43
    move v3, v0

    .line 109
    :goto_44
    const/4 v7, 0x0

    const/4 v8, 0x0

    const/4 v5, 0x0

    const/4 v6, 0x0

    move-object v2, p0

    invoke-static/range {v2 .. v8}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 110
    return-void
.end method

.method public static onTransitionCancel(Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;Z)V
    .registers 7

    .line 196
    const/4 v0, 0x0

    if-eqz p0, :cond_8

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;->getClockTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    move-result-object p0

    goto :goto_9

    :cond_8
    move-object p0, v0

    .line 197
    :goto_9
    if-eqz p1, :cond_f

    invoke-virtual {p1}, Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;->getClockTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    move-result-object v0

    .line 198
    :cond_f
    sget-object p1, Ljava/util/Locale;->US:Ljava/util/Locale;

    .line 199
    invoke-static {p0}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v1

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-static {v0}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v2

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-static {p2}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v3

    filled-new-array {v1, v2, v3}, [Ljava/lang/Object;

    move-result-object v1

    .line 198
    const-string v2, "txCancel: from=%x to=%x active=%b"

    invoke-static {p1, v2, v1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    const-string v1, "MiSansColonOneKerning"

    invoke-static {v1, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 200
    xor-int/lit8 p1, p2, 0x1

    const/4 v1, -0x1

    invoke-static {p0, v1, p1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->bumpFreeze(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;IZ)V

    .line 201
    if-eqz v0, :cond_43

    if-eq v0, p0, :cond_43

    .line 202
    xor-int/lit8 p0, p2, 0x1

    invoke-static {v0, v1, p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->bumpFreeze(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;IZ)V

    .line 204
    :cond_43
    return-void
.end method

.method public static onTransitionEnd(Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;)V
    .registers 5

    .line 178
    const/4 v0, 0x0

    if-eqz p0, :cond_8

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;->getClockTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    move-result-object p0

    goto :goto_9

    :cond_8
    move-object p0, v0

    .line 179
    :goto_9
    if-eqz p1, :cond_f

    invoke-virtual {p1}, Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;->getClockTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    move-result-object v0

    .line 180
    :cond_f
    sget-object p1, Ljava/util/Locale;->US:Ljava/util/Locale;

    .line 181
    invoke-static {p0}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v1

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-static {v0}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v2

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    filled-new-array {v1, v2}, [Ljava/lang/Object;

    move-result-object v1

    .line 180
    const-string v2, "txEnd: from=%x to=%x"

    invoke-static {p1, v2, v1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    const-string v1, "MiSansColonOneKerning"

    invoke-static {v1, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 182
    const/4 p1, -0x1

    const/4 v1, 0x1

    invoke-static {p0, p1, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->bumpFreeze(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;IZ)V

    .line 183
    if-eqz v0, :cond_3c

    if-eq v0, p0, :cond_3c

    .line 184
    invoke-static {v0, p1, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->bumpFreeze(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;IZ)V

    .line 186
    :cond_3c
    return-void
.end method

.method public static onTransitionStart(Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;)V
    .registers 5

    .line 163
    const/4 v0, 0x0

    if-eqz p0, :cond_8

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;->getClockTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    move-result-object p0

    goto :goto_9

    :cond_8
    move-object p0, v0

    .line 164
    :goto_9
    if-eqz p1, :cond_f

    invoke-virtual {p1}, Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;->getClockTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    move-result-object v0

    .line 165
    :cond_f
    sget-object p1, Ljava/util/Locale;->US:Ljava/util/Locale;

    .line 166
    invoke-static {p0}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v1

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    invoke-static {v0}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v2

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    filled-new-array {v1, v2}, [Ljava/lang/Object;

    move-result-object v1

    .line 165
    const-string v2, "txStart: from=%x to=%x"

    invoke-static {p1, v2, v1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    const-string v1, "MiSansColonOneKerning"

    invoke-static {v1, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 167
    const/4 p1, 0x1

    invoke-static {p0, p1, p1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->bumpFreeze(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;IZ)V

    .line 168
    if-eqz v0, :cond_3b

    if-eq v0, p0, :cond_3b

    .line 169
    invoke-static {v0, p1, p1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->bumpFreeze(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;IZ)V

    .line 171
    :cond_3b
    return-void
.end method

.method private static startOrRetargetAnimator([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[F)V
    .registers 8

    .line 591
    nop

    .line 592
    const/4 v0, 0x0

    move v1, v0

    :goto_3
    const/4 v2, 0x5

    if-ge v1, v2, :cond_1d

    .line 593
    iget-object v3, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget v3, v3, v1

    aget v4, p2, v1

    sub-float/2addr v3, v4

    invoke-static {v3}, Ljava/lang/Math;->abs(F)F

    move-result v3

    const/high16 v4, 0x3f000000    # 0.5f

    cmpl-float v3, v3, v4

    if-lez v3, :cond_1a

    .line 594
    nop

    .line 595
    move v1, v0

    goto :goto_1e

    .line 592
    :cond_1a
    add-int/lit8 v1, v1, 0x1

    goto :goto_3

    :cond_1d
    const/4 v1, 0x1

    .line 598
    :goto_1e
    if-eqz v1, :cond_42

    invoke-static {p1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v1

    if-nez v1, :cond_42

    .line 599
    nop

    :goto_27
    if-ge v0, v2, :cond_3e

    .line 600
    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget v3, p2, v0

    aput v3, v1, v0

    .line 601
    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    aget v3, p2, v0

    aput v3, v1, v0

    .line 602
    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->endTx:[F

    aget v3, p2, v0

    aput v3, v1, v0

    .line 599
    add-int/lit8 v0, v0, 0x1

    goto :goto_27

    .line 604
    :cond_3e
    invoke-static {p0, p2}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyTxArray([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;[F)V

    .line 605
    return-void

    .line 607
    :cond_42
    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v1, :cond_4e

    .line 608
    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {v1}, Landroid/animation/ValueAnimator;->cancel()V

    .line 609
    const/4 v1, 0x0

    iput-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 611
    :cond_4e
    nop

    :goto_4f
    if-ge v0, v2, :cond_62

    .line 612
    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    iget-object v3, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget v3, v3, v0

    aput v3, v1, v0

    .line 613
    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->endTx:[F

    aget v3, p2, v0

    aput v3, v1, v0

    .line 611
    add-int/lit8 v0, v0, 0x1

    goto :goto_4f

    .line 615
    :cond_62
    const/4 p2, 0x2

    new-array p2, p2, [F

    fill-array-data p2, :array_8c

    invoke-static {p2}, Landroid/animation/ValueAnimator;->ofFloat([F)Landroid/animation/ValueAnimator;

    move-result-object p2

    .line 616
    const-wide/16 v0, 0x168

    invoke-virtual {p2, v0, v1}, Landroid/animation/ValueAnimator;->setDuration(J)Landroid/animation/ValueAnimator;

    .line 617
    sget-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->EASE_OUT:Landroid/view/animation/PathInterpolator;

    invoke-virtual {p2, v0}, Landroid/animation/ValueAnimator;->setInterpolator(Landroid/animation/TimeInterpolator;)V

    .line 618
    new-instance v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;

    invoke-direct {v0, p1, p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;-><init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)V

    invoke-virtual {p2, v0}, Landroid/animation/ValueAnimator;->addUpdateListener(Landroid/animation/ValueAnimator$AnimatorUpdateListener;)V

    .line 632
    new-instance p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;

    invoke-direct {p0, p1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;-><init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)V

    invoke-virtual {p2, p0}, Landroid/animation/ValueAnimator;->addListener(Landroid/animation/Animator$AnimatorListener;)V

    .line 647
    iput-object p2, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 648
    invoke-virtual {p2}, Landroid/animation/ValueAnimator;->start()V

    .line 649
    return-void

    :array_8c
    .array-data 4
        0x0
        0x3f800000    # 1.0f
    .end array-data
.end method

.method public static syncForSnapshotAndGetOffsetX(Landroid/view/View;)F
    .registers 10

    .line 130
    instance-of v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    const/4 v1, 0x0

    if-nez v0, :cond_6

    return v1

    .line 131
    :cond_6
    invoke-virtual {p0}, Landroid/view/View;->getParent()Landroid/view/ViewParent;

    move-result-object p0

    .line 132
    instance-of v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    if-nez v0, :cond_f

    return v1

    .line 133
    :cond_f
    check-cast p0, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    .line 134
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getParent()Landroid/view/ViewParent;

    move-result-object v0

    .line 135
    instance-of v1, v0, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    if-eqz v1, :cond_85

    .line 136
    move-object v2, v0

    check-cast v2, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    .line 137
    sget-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v0, v2}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    .line 138
    if-eqz v0, :cond_2c

    iget v1, v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    if-lez v1, :cond_2c

    const/4 v1, 0x1

    goto :goto_2d

    :cond_2c
    const/4 v1, 0x0

    .line 139
    :goto_2d
    if-nez v1, :cond_4e

    .line 140
    invoke-virtual {v2}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isMiSansFamily(Ljava/lang/String;)Z

    move-result v3

    if-eqz v3, :cond_43

    .line 141
    const/4 v7, 0x0

    const/4 v8, 0x1

    const/4 v3, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x0

    const/4 v6, 0x1

    invoke-static/range {v2 .. v8}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    goto :goto_4e

    .line 142
    :cond_43
    if-eqz v0, :cond_4e

    .line 143
    const/4 v7, 0x1

    const/4 v8, 0x1

    const/4 v3, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x0

    const/4 v6, 0x0

    invoke-static/range {v2 .. v8}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 146
    :cond_4e
    :goto_4e
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getTranslationX()F

    move-result v0

    .line 147
    invoke-virtual {v2}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeMinutesFirstContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v3

    if-ne p0, v3, :cond_84

    invoke-static {v0}, Ljava/lang/Math;->abs(F)F

    move-result p0

    const v3, 0x3dcccccd    # 0.1f

    cmpl-float p0, p0, v3

    if-lez p0, :cond_84

    .line 148
    sget-object p0, Ljava/util/Locale;->US:Ljava/util/Locale;

    .line 149
    invoke-static {v0}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object v3

    invoke-static {v1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v1

    invoke-static {v2}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v2

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    filled-new-array {v3, v1, v2}, [Ljava/lang/Object;

    move-result-object v1

    .line 148
    const-string v2, "snapM1: tx=%.1f frozen=%b ctv=%x"

    invoke-static {p0, v2, v1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    const-string v1, "MiSansColonOneKerning"

    invoke-static {v1, p0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 151
    :cond_84
    return v0

    .line 153
    :cond_85
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getTranslationX()F

    move-result p0

    return p0
.end method
