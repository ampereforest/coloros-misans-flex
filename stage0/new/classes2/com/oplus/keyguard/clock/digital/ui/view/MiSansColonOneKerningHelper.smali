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

.field private static final ZERO_DX:[I


# direct methods
.method static bridge synthetic -$$Nest$smclearContainerTx([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)V
    .registers 2

    invoke-static {p0, p1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->clearContainerTx([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)V

    return-void
.end method

.method static constructor <clinit>()V
    .registers 4

    .line 35
    new-instance v0, Landroid/view/animation/PathInterpolator;

    const/high16 v1, 0x3f800000    # 1.0f

    const v2, 0x3eb851ec    # 0.36f

    const v3, 0x3e6147ae    # 0.22f

    invoke-direct {v0, v3, v1, v2, v1}, Landroid/view/animation/PathInterpolator;-><init>(FFFF)V

    sput-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->EASE_OUT:Landroid/view/animation/PathInterpolator;

    .line 36
    const/4 v0, 0x5

    new-array v0, v0, [I

    sput-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->ZERO_DX:[I

    .line 38
    new-instance v0, Ljava/util/WeakHashMap;

    invoke-direct {v0}, Ljava/util/WeakHashMap;-><init>()V

    sput-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    .line 40
    new-instance v0, Landroid/util/LruCache;

    const/16 v1, 0x80

    invoke-direct {v0, v1}, Landroid/util/LruCache;-><init>(I)V

    sput-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->GLYPH_METRICS_CACHE:Landroid/util/LruCache;

    return-void
.end method

.method private constructor <init>()V
    .registers 1

    .line 57
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V
    .registers 30

    .line 303
    move-object/from16 v0, p0

    move/from16 v5, p4

    invoke-static {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getContainers(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v8

    .line 304
    const/4 v9, 0x0

    aget-object v10, v8, v9

    .line 305
    const/4 v11, 0x1

    aget-object v1, v8, v11

    .line 306
    const/4 v2, 0x2

    aget-object v3, v8, v2

    .line 307
    const/4 v4, 0x3

    aget-object v6, v8, v4

    .line 308
    const/4 v12, 0x4

    aget-object v13, v8, v12

    .line 310
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v20

    .line 311
    invoke-static/range {v20 .. v20}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isMiSansFamily(Ljava/lang/String;)Z

    move-result v7

    .line 312
    sget-object v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v14, v0}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v14

    check-cast v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    .line 314
    const/4 v15, 0x0

    if-eqz v7, :cond_2d5

    if-eqz p5, :cond_2f

    move-object v1, v15

    goto/16 :goto_2d6

    .line 330
    :cond_2f
    if-nez v14, :cond_3b

    .line 331
    new-instance v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    invoke-direct {v14, v15}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;-><init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper-IA;)V

    .line 332
    sget-object v7, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v7, v0, v14}, Ljava/util/WeakHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 334
    :cond_3b
    iget v7, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    if-lez v7, :cond_40

    .line 335
    return-void

    .line 337
    :cond_40
    if-eqz p6, :cond_4d

    iget-object v7, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v7, :cond_4d

    .line 338
    iget-object v7, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {v7}, Landroid/animation/ValueAnimator;->cancel()V

    .line 339
    iput-object v15, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 342
    :cond_4d
    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J

    move-result-wide v11

    .line 343
    move-object/from16 v17, v10

    iget-wide v9, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastRolloverMs:J

    sub-long v9, v11, v9

    const-wide/16 v18, 0xa0

    cmp-long v7, v9, v18

    if-gtz v7, :cond_5f

    const/4 v9, 0x1

    goto :goto_60

    :cond_5f
    const/4 v9, 0x0

    .line 344
    :goto_60
    if-eqz p3, :cond_6b

    invoke-static {v14}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v7

    if-nez v7, :cond_6a

    if-eqz v9, :cond_6b

    .line 345
    :cond_6a
    return-void

    .line 348
    :cond_6b
    invoke-static {v6}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitText(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Ljava/lang/String;

    move-result-object v10

    .line 349
    const-string v7, "1"

    invoke-virtual {v7, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    .line 351
    nop

    .line 352
    nop

    .line 353
    nop

    .line 355
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isShowingImageDigits()Z

    move-result v18

    const/16 v22, 0x0

    if-nez v18, :cond_16b

    .line 356
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isCenterVerticalStyle()Z

    move-result v18

    if-nez v18, :cond_169

    if-eqz v3, :cond_169

    .line 357
    invoke-virtual {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getVisibility()I

    move-result v18

    if-nez v18, :cond_167

    if-eqz v6, :cond_167

    .line 358
    invoke-virtual {v6}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getVisibility()I

    move-result v18

    if-nez v18, :cond_165

    if-eqz v7, :cond_165

    .line 360
    invoke-virtual {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object v7

    .line 361
    invoke-virtual {v6}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object v18

    .line 362
    if-eqz v7, :cond_b9

    if-eqz v18, :cond_b9

    .line 363
    invoke-virtual {v7}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getVisibility()I

    move-result v18

    if-nez v18, :cond_b9

    if-nez p6, :cond_b7

    .line 364
    invoke-virtual {v7}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getAlpha()F

    move-result v7

    const v18, 0x3c23d70a    # 0.01f

    cmpl-float v7, v7, v18

    if-lez v7, :cond_b9

    :cond_b7
    const/4 v7, 0x1

    goto :goto_ba

    :cond_b9
    const/4 v7, 0x0

    .line 365
    :goto_ba
    if-eqz v7, :cond_163

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getLayoutDirection()I

    move-result v7

    if-nez v7, :cond_163

    .line 366
    invoke-static {v6}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitTextSize(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)F

    move-result v7

    .line 367
    cmpg-float v18, v7, v22

    if-gtz v18, :cond_ce

    invoke-static/range {v17 .. v17}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitTextSize(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)F

    move-result v7

    .line 368
    :cond_ce
    const/high16 v18, 0x3f800000    # 1.0f

    cmpl-float v18, v7, v18

    if-lez v18, :cond_161

    .line 369
    invoke-static {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getTopMargin(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I

    move-result v18

    .line 370
    invoke-static {v6}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getTopMargin(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I

    move-result v19

    .line 371
    invoke-static {v3, v2, v14, v5}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getRawLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;ILcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;Z)I

    move-result v2

    .line 372
    invoke-static {v6, v4, v14, v5}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getRawLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;ILcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;Z)I

    move-result v4

    .line 373
    if-nez v4, :cond_e8

    if-eqz v2, :cond_fa

    :cond_e8
    sub-int v19, v19, v18

    .line 374
    invoke-static/range {v19 .. v19}, Ljava/lang/Math;->abs(I)I

    move-result v15

    int-to-float v15, v15

    const v19, 0x3f266666    # 0.65f

    mul-float v19, v19, v7

    cmpg-float v15, v15, v19

    if-gtz v15, :cond_fc

    if-le v4, v2, :cond_fc

    :cond_fa
    const/4 v2, 0x1

    goto :goto_fd

    :cond_fc
    const/4 v2, 0x0

    .line 375
    :goto_fd
    if-eqz v2, :cond_15f

    .line 376
    move-object v2, v3

    move-object v3, v6

    move-object v4, v14

    move-object/from16 v6, v20

    invoke-static/range {v0 .. v7}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->computeExactShift(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;ZLjava/lang/String;F)F

    move-result v2

    .line 377
    const/high16 v3, 0x3e800000    # 0.25f

    cmpl-float v3, v2, v3

    if-lez v3, :cond_15c

    .line 378
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getWidth()I

    move-result v3

    if-lez v3, :cond_119

    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getWidth()I

    move-result v0

    goto :goto_11d

    :cond_119
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getMeasuredWidth()I

    move-result v0

    .line 379
    :goto_11d
    move-object/from16 v3, v17

    const/4 v6, 0x0

    invoke-static {v3, v6, v4, v5}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getRawLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;ILcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;Z)I

    move-result v3

    .line 380
    const/4 v6, 0x4

    invoke-static {v13, v6, v4, v5}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getRawLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;ILcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;Z)I

    move-result v6

    invoke-static {v13}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitWidth(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I

    move-result v7

    add-int/2addr v6, v7

    .line 381
    nop

    .line 382
    if-lez v0, :cond_14b

    if-lez v6, :cond_14b

    if-lez v3, :cond_14b

    .line 383
    sub-int v6, v0, v6

    .line 384
    sub-int v7, v3, v6

    invoke-static {v7}, Ljava/lang/Math;->abs(I)I

    move-result v7

    int-to-float v7, v7

    const v13, 0x3e3851ec    # 0.18f

    int-to-float v0, v0

    mul-float/2addr v0, v13

    cmpl-float v0, v7, v0

    if-lez v0, :cond_14b

    if-ge v3, v6, :cond_14b

    .line 385
    const/4 v0, 0x0

    goto :goto_14c

    .line 388
    :cond_14b
    const/4 v0, 0x1

    :goto_14c
    invoke-static {v2}, Ljava/lang/Math;->round(F)I

    move-result v3

    .line 389
    if-eqz v0, :cond_157

    .line 390
    div-int/lit8 v0, v3, 0x2

    .line 391
    sub-int/2addr v3, v0

    neg-int v3, v3

    goto :goto_170

    .line 393
    :cond_157
    nop

    .line 394
    neg-int v0, v3

    move v3, v0

    const/4 v0, 0x0

    goto :goto_170

    .line 377
    :cond_15c
    const/4 v0, 0x0

    const/4 v3, 0x0

    goto :goto_170

    .line 375
    :cond_15f
    move-object v4, v14

    goto :goto_16c

    .line 368
    :cond_161
    move-object v4, v14

    goto :goto_16c

    .line 365
    :cond_163
    move-object v4, v14

    goto :goto_16c

    .line 358
    :cond_165
    move-object v4, v14

    goto :goto_16c

    .line 357
    :cond_167
    move-object v4, v14

    goto :goto_16c

    .line 356
    :cond_169
    move-object v4, v14

    goto :goto_16c

    .line 355
    :cond_16b
    move-object v4, v14

    .line 402
    :goto_16c
    move/from16 v2, v22

    const/4 v0, 0x0

    const/4 v3, 0x0

    :goto_170
    iget v6, v4, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastLoggedShift:F

    sub-float v6, v2, v6

    invoke-static {v6}, Ljava/lang/Math;->abs(F)F

    move-result v6

    const/high16 v7, 0x3f000000    # 0.5f

    cmpl-float v6, v6, v7

    if-ltz v6, :cond_1b8

    .line 403
    iput v2, v4, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastLoggedShift:F

    .line 404
    sget-object v6, Ljava/util/Locale;->US:Ljava/util/Locale;

    .line 406
    invoke-static {v2}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object v14

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v15

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v16

    .line 407
    const-string v2, "-"

    if-eqz v10, :cond_195

    move-object/from16 v17, v10

    goto :goto_197

    :cond_195
    move-object/from16 v17, v2

    .line 408
    :goto_197
    invoke-static {v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitText(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Ljava/lang/String;

    move-result-object v13

    if-eqz v13, :cond_1a1

    invoke-static {v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitText(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Ljava/lang/String;

    move-result-object v2

    .line 409
    :cond_1a1
    invoke-static/range {p6 .. p6}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v19

    move-object/from16 v18, v2

    const/4 v1, 0x0

    filled-new-array/range {v14 .. v20}, [Ljava/lang/Object;

    move-result-object v2

    .line 404
    const-string v13, "shift=%.1f dxL=%d dxR=%d m1=%s h2=%s snap=%b fam=%s"

    invoke-static {v6, v13, v2}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v2

    const-string v6, "MiSansColonOneKerning"

    invoke-static {v6, v2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    goto :goto_1b9

    .line 402
    :cond_1b8
    const/4 v1, 0x0

    .line 412
    :goto_1b9
    filled-new-array {v0, v0, v0, v3, v3}, [I

    move-result-object v0

    .line 414
    if-eqz v10, :cond_1cd

    iget-object v2, v4, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastMinuteTens:Ljava/lang/String;

    if-eqz v2, :cond_1cd

    iget-object v2, v4, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastMinuteTens:Ljava/lang/String;

    .line 415
    invoke-virtual {v10, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-nez v2, :cond_1cd

    const/4 v6, 0x1

    goto :goto_1ce

    :cond_1cd
    const/4 v6, 0x0

    .line 416
    :goto_1ce
    if-eqz v10, :cond_1d2

    .line 417
    iput-object v10, v4, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastMinuteTens:Ljava/lang/String;

    .line 421
    :cond_1d2
    const/4 v2, 0x5

    new-array v3, v2, [F

    .line 422
    nop

    .line 423
    const/4 v10, 0x0

    const/4 v13, 0x0

    :goto_1d8
    if-ge v10, v2, :cond_232

    .line 424
    aget-object v14, v8, v10

    if-eqz v14, :cond_1e5

    aget-object v14, v8, v10

    invoke-virtual {v14}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getTranslationX()F

    move-result v14

    goto :goto_1e7

    :cond_1e5
    move/from16 v14, v22

    .line 425
    :goto_1e7
    iget-object v15, v4, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aput v14, v15, v10

    .line 426
    aget-object v15, v8, v10

    if-eqz v15, :cond_1f6

    aget-object v15, v8, v10

    invoke-virtual {v15}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object v15

    goto :goto_1f7

    :cond_1f6
    move-object v15, v1

    .line 427
    :goto_1f7
    if-eqz v5, :cond_209

    move/from16 p0, v7

    iget-boolean v7, v4, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->hasPrevLayoutLeft:Z

    if-eqz v7, :cond_20b

    .line 428
    iget-object v7, v4, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->prevLayoutLeft:[I

    aget v7, v7, v10

    int-to-float v7, v7

    add-float/2addr v7, v14

    aput v7, v3, v10

    .line 429
    const/4 v13, 0x1

    goto :goto_22d

    .line 427
    :cond_209
    move/from16 p0, v7

    .line 430
    :cond_20b
    if-eqz v15, :cond_21d

    invoke-virtual {v15}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getWidth()I

    move-result v7

    if-lez v7, :cond_21d

    .line 431
    invoke-virtual {v15}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLeft()I

    move-result v7

    int-to-float v7, v7

    add-float/2addr v7, v14

    aput v7, v3, v10

    .line 432
    const/4 v13, 0x1

    goto :goto_22d

    .line 434
    :cond_21d
    aget-object v7, v8, v10

    const/4 v15, 0x0

    invoke-static {v7, v10, v4, v15}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getRawLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;ILcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;Z)I

    move-result v7

    iget-object v15, v4, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->appliedDx:[I

    aget v15, v15, v10

    add-int/2addr v7, v15

    int-to-float v7, v7

    add-float/2addr v7, v14

    aput v7, v3, v10

    .line 423
    :goto_22d
    add-int/lit8 v10, v10, 0x1

    move/from16 v7, p0

    goto :goto_1d8

    .line 439
    :cond_232
    move/from16 p0, v7

    invoke-static {v8, v4, v0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyOffsetsImmediate([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[I)V

    .line 441
    new-array v0, v2, [I

    .line 442
    nop

    .line 443
    const/4 v7, 0x0

    const/4 v10, 0x0

    :goto_23c
    if-ge v7, v2, :cond_26f

    .line 444
    aget-object v14, v8, v7

    if-eqz v14, :cond_249

    aget-object v14, v8, v7

    invoke-virtual {v14}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object v15

    goto :goto_24a

    :cond_249
    move-object v15, v1

    .line 445
    :goto_24a
    if-eqz v15, :cond_25e

    invoke-virtual {v15}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getWidth()I

    move-result v14

    if-lez v14, :cond_25e

    .line 446
    invoke-virtual {v15}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLeft()I

    move-result v14

    aput v14, v0, v7

    .line 447
    aget v14, v0, v7

    if-lez v14, :cond_26c

    const/4 v10, 0x1

    goto :goto_26c

    .line 449
    :cond_25e
    aget-object v14, v8, v7

    const/4 v15, 0x0

    invoke-static {v14, v7, v4, v15}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getRawLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;ILcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;Z)I

    move-result v14

    iget-object v15, v4, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->targetDx:[I

    aget v15, v15, v7

    add-int/2addr v14, v15

    aput v14, v0, v7

    .line 443
    :cond_26c
    :goto_26c
    add-int/lit8 v7, v7, 0x1

    goto :goto_23c

    .line 452
    :cond_26f
    if-eqz v10, :cond_281

    .line 453
    const/4 v1, 0x0

    :goto_272
    if-ge v1, v2, :cond_27d

    .line 454
    iget-object v7, v4, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->prevLayoutLeft:[I

    aget v10, v0, v1

    aput v10, v7, v1

    .line 453
    add-int/lit8 v1, v1, 0x1

    goto :goto_272

    .line 456
    :cond_27d
    const/4 v1, 0x1

    iput-boolean v1, v4, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->hasPrevLayoutLeft:Z

    goto :goto_282

    .line 452
    :cond_281
    const/4 v1, 0x1

    .line 459
    :goto_282
    if-eqz p6, :cond_288

    .line 460
    invoke-static {v8, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->clearContainerTx([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)V

    .line 461
    return-void

    .line 464
    :cond_288
    if-nez v5, :cond_292

    if-eqz p1, :cond_292

    if-nez p2, :cond_290

    if-eqz v6, :cond_292

    :cond_290
    move v6, v1

    goto :goto_293

    :cond_292
    const/4 v6, 0x0

    .line 465
    :goto_293
    if-eqz v6, :cond_297

    .line 466
    iput-wide v11, v4, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastRolloverMs:J

    .line 469
    :cond_297
    if-eqz v13, :cond_2a5

    if-nez v6, :cond_2a3

    invoke-static {v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v5

    if-nez v5, :cond_2a3

    if-eqz v9, :cond_2a5

    :cond_2a3
    move v6, v1

    goto :goto_2a6

    :cond_2a5
    const/4 v6, 0x0

    .line 470
    :goto_2a6
    if-eqz v6, :cond_2d1

    .line 471
    new-array v5, v2, [F

    .line 472
    nop

    .line 473
    const/4 v9, 0x0

    const/16 v21, 0x0

    :goto_2ae
    if-ge v9, v2, :cond_2c5

    .line 474
    aget v6, v3, v9

    aget v7, v0, v9

    int-to-float v7, v7

    sub-float/2addr v6, v7

    .line 475
    aput v6, v5, v9

    .line 476
    invoke-static {v6}, Ljava/lang/Math;->abs(F)F

    move-result v6

    cmpl-float v6, v6, p0

    if-lez v6, :cond_2c2

    .line 477
    move/from16 v21, v1

    .line 473
    :cond_2c2
    add-int/lit8 v9, v9, 0x1

    goto :goto_2ae

    .line 480
    :cond_2c5
    if-nez v21, :cond_2cd

    invoke-static {v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z

    move-result v0

    if-eqz v0, :cond_2d1

    .line 481
    :cond_2cd
    invoke-static {v8, v4, v5}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->startOrRetargetToZeroAnimator([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[F)V

    .line 482
    return-void

    .line 486
    :cond_2d1
    invoke-static {v8, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->clearContainerTx([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)V

    .line 487
    return-void

    .line 314
    :cond_2d5
    move-object v1, v15

    .line 315
    :goto_2d6
    if-eqz v14, :cond_2f7

    .line 316
    iget v2, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    if-lez v2, :cond_2df

    if-nez p5, :cond_2df

    .line 317
    return-void

    .line 319
    :cond_2df
    iget-object v2, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v2, :cond_2ea

    .line 320
    iget-object v2, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {v2}, Landroid/animation/ValueAnimator;->cancel()V

    .line 321
    iput-object v1, v14, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 323
    :cond_2ea
    invoke-static {v8, v14}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->clearContainerTx([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)V

    .line 324
    sget-object v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->ZERO_DX:[I

    invoke-static {v8, v14, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyOffsetsImmediate([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[I)V

    .line 325
    sget-object v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v1, v0}, Ljava/util/WeakHashMap;->remove(Ljava/lang/Object;)Ljava/lang/Object;

    .line 327
    :cond_2f7
    return-void
.end method

.method private static applyOffsetsImmediate([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[I)V
    .registers 8

    .line 491
    const/4 v0, 0x0

    :goto_1
    const/4 v1, 0x5

    if-ge v0, v1, :cond_34

    .line 492
    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->targetDx:[I

    aget v2, p2, v0

    aput v2, v1, v0

    .line 493
    aget-object v1, p0, v0

    .line 494
    if-nez v1, :cond_f

    goto :goto_31

    .line 495
    :cond_f
    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object v2

    .line 496
    if-nez v2, :cond_16

    goto :goto_31

    .line 497
    :cond_16
    invoke-virtual {v2}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getWidth()I

    move-result v3

    if-lez v3, :cond_31

    .line 498
    aget v3, p2, v0

    iget-object v4, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->appliedDx:[I

    aget v4, v4, v0

    sub-int/2addr v3, v4

    .line 499
    if-eqz v3, :cond_31

    .line 500
    invoke-virtual {v2, v3}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->offsetLeftAndRight(I)V

    .line 501
    iget-object v2, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->appliedDx:[I

    aget v3, p2, v0

    aput v3, v2, v0

    .line 502
    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->invalidate()V

    .line 491
    :cond_31
    :goto_31
    add-int/lit8 v0, v0, 0x1

    goto :goto_1

    .line 506
    :cond_34
    return-void
.end method

.method private static bumpFreeze(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;IZ)V
    .registers 10

    .line 255
    if-nez p0, :cond_3

    return-void

    .line 256
    :cond_3
    sget-object v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v1, p0}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    .line 257
    if-lez p1, :cond_3f

    .line 258
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isMiSansFamily(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_1a

    if-nez v1, :cond_1a

    .line 259
    return-void

    .line 261
    :cond_1a
    const/4 v2, 0x0

    if-nez v1, :cond_27

    .line 262
    new-instance v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    invoke-direct {v1, v2}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;-><init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper-IA;)V

    .line 263
    sget-object v3, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v3, p0, v1}, Ljava/util/WeakHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 265
    :cond_27
    iget-object v3, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v3, :cond_32

    .line 266
    iget-object v3, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {v3}, Landroid/animation/ValueAnimator;->cancel()V

    .line 267
    iput-object v2, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 269
    :cond_32
    invoke-static {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getContainers(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v0

    invoke-static {v0, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->clearContainerTx([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)V

    .line 270
    iget v0, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    add-int/2addr v0, p1

    iput v0, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    goto :goto_7a

    .line 271
    :cond_3f
    if-gez p1, :cond_7a

    .line 272
    if-eqz v1, :cond_51

    iget v2, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    if-lez v2, :cond_51

    .line 273
    iget v2, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    add-int/2addr v2, p1

    const/4 v3, 0x0

    invoke-static {v3, v2}, Ljava/lang/Math;->max(II)I

    move-result v2

    iput v2, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    .line 275
    :cond_51
    if-eqz p2, :cond_7a

    if-eqz v1, :cond_59

    iget v2, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    if-nez v2, :cond_7a

    .line 276
    :cond_59
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isMiSansFamily(Ljava/lang/String;)Z

    move-result v2

    if-eqz v2, :cond_6e

    .line 277
    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v1, 0x0

    const/4 v2, 0x0

    const/4 v3, 0x0

    const/4 v4, 0x1

    move-object v0, p0

    invoke-static/range {v0 .. v6}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    goto :goto_7a

    .line 278
    :cond_6e
    if-eqz v1, :cond_7a

    .line 279
    const/4 v5, 0x1

    const/4 v6, 0x0

    const/4 v1, 0x0

    const/4 v2, 0x0

    const/4 v3, 0x0

    const/4 v4, 0x0

    move-object v0, p0

    invoke-static/range {v0 .. v6}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 283
    :cond_7a
    :goto_7a
    return-void
.end method

.method private static clearContainerTx([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)V
    .registers 7

    .line 509
    const/4 v0, 0x0

    :goto_1
    const/4 v1, 0x5

    if-ge v0, v1, :cond_28

    .line 510
    const/4 v1, 0x0

    if-eqz p1, :cond_f

    .line 511
    iget-object v2, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aput v1, v2, v0

    .line 512
    iget-object v2, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    aput v1, v2, v0

    .line 514
    :cond_f
    aget-object v2, p0, v0

    .line 515
    if-eqz v2, :cond_25

    invoke-virtual {v2}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getTranslationX()F

    move-result v3

    invoke-static {v3}, Ljava/lang/Math;->abs(F)F

    move-result v3

    const v4, 0x3a83126f    # 0.001f

    cmpl-float v3, v3, v4

    if-lez v3, :cond_25

    .line 516
    invoke-virtual {v2, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->setTranslationX(F)V

    .line 509
    :cond_25
    add-int/lit8 v0, v0, 0x1

    goto :goto_1

    .line 519
    :cond_28
    return-void
.end method

.method private static computeExactShift(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;ZLjava/lang/String;F)F
    .registers 26

    .line 538
    move-object/from16 v0, p1

    move-object/from16 v1, p2

    move-object/from16 v2, p3

    move-object/from16 v3, p4

    move/from16 v4, p5

    :try_start_a
    invoke-static {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getVisibleTextView(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Landroid/widget/TextView;

    move-result-object v6

    .line 539
    invoke-static {v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getVisibleTextView(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Landroid/widget/TextView;

    move-result-object v7

    .line 540
    invoke-static {v2}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getVisibleTextView(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Landroid/widget/TextView;

    move-result-object v8

    .line 541
    if-eqz v8, :cond_f0

    if-nez v7, :cond_1e

    const/16 p0, 0x0

    goto/16 :goto_f2

    .line 542
    :cond_1e
    invoke-virtual {v8}, Landroid/widget/TextView;->getPaint()Landroid/text/TextPaint;

    move-result-object v9

    .line 543
    invoke-virtual {v7}, Landroid/widget/TextView;->getPaint()Landroid/text/TextPaint;

    move-result-object v10

    .line 544
    if-eqz v6, :cond_2d

    invoke-virtual {v6}, Landroid/widget/TextView;->getPaint()Landroid/text/TextPaint;

    move-result-object v11

    goto :goto_2e

    :cond_2d
    move-object v11, v9

    .line 545
    :goto_2e
    if-eqz v9, :cond_ed

    if-eqz v10, :cond_ed

    if-nez v11, :cond_38

    const/16 p0, 0x0

    goto/16 :goto_ef

    .line 546
    :cond_38
    invoke-virtual {v9}, Landroid/graphics/Paint;->getTextSize()F

    move-result v12

    .line 547
    const/high16 v13, 0x3f800000    # 1.0f

    cmpg-float v13, v12, v13

    if-gtz v13, :cond_44

    move/from16 v12, p7

    .line 549
    :cond_44
    invoke-static {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getDigitText(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Ljava/lang/String;

    move-result-object v13
    :try_end_48
    .catchall {:try_start_a .. :try_end_48} :catchall_f3

    .line 550
    const/4 v14, 0x0

    const/4 v15, 0x1

    if-eqz v13, :cond_6a

    const/16 p0, 0x0

    :try_start_4e
    invoke-virtual {v13}, Ljava/lang/String;->length()I

    move-result v5

    if-ne v5, v15, :cond_67

    .line 551
    invoke-virtual {v13, v14}, Ljava/lang/String;->charAt(I)C

    move-result v5

    move/from16 p7, v15

    const/16 v15, 0x30

    if-lt v5, v15, :cond_6e

    invoke-virtual {v13, v14}, Ljava/lang/String;->charAt(I)C

    move-result v5

    const/16 v15, 0x39

    if-le v5, v15, :cond_70

    goto :goto_6e

    .line 550
    :cond_67
    move/from16 p7, v15

    goto :goto_6e

    :cond_6a
    move/from16 p7, v15

    const/16 p0, 0x0

    .line 552
    :cond_6e
    :goto_6e
    const-string v13, "5"

    .line 555
    :cond_70
    move-object/from16 v5, p6

    invoke-static {v5, v11, v10, v9, v13}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getGlyphMetrics(Ljava/lang/String;Landroid/graphics/Paint;Landroid/graphics/Paint;Landroid/graphics/Paint;Ljava/lang/String;)[F

    move-result-object v5

    .line 556
    aget v9, v5, v14

    .line 557
    aget v10, v5, p7

    .line 558
    const/4 v11, 0x2

    aget v13, v5, v11

    .line 559
    const/4 v14, 0x3

    aget v15, v5, v14

    .line 560
    const/16 v16, 0x4

    aget v16, v5, v16

    .line 561
    const/16 v17, 0x5

    aget v5, v5, v17

    .line 563
    move/from16 v14, p7

    invoke-static {v0, v14, v3, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getRawLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;ILcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;Z)I

    move-result v14

    .line 564
    invoke-static {v1, v11, v3, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getRawLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;ILcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;Z)I

    move-result v11

    .line 565
    move/from16 p7, v5

    const/4 v5, 0x3

    invoke-static {v2, v5, v3, v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getRawLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;ILcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;Z)I

    move-result v3

    .line 568
    if-eqz v6, :cond_d2

    if-le v3, v11, :cond_d2

    if-le v11, v14, :cond_d2

    .line 569
    invoke-static {v0, v6}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getGlyphOriginX(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Landroid/widget/TextView;)F

    move-result v0

    .line 570
    invoke-static {v1, v7}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getGlyphOriginX(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Landroid/widget/TextView;)F

    move-result v1

    .line 571
    invoke-static {v2, v8}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getGlyphOriginX(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Landroid/widget/TextView;)F

    move-result v2

    .line 572
    invoke-static {v0}, Ljava/lang/Float;->isNaN(F)Z

    move-result v4

    if-nez v4, :cond_cb

    invoke-static {v1}, Ljava/lang/Float;->isNaN(F)Z

    move-result v4

    if-nez v4, :cond_cb

    invoke-static {v2}, Ljava/lang/Float;->isNaN(F)Z

    move-result v4
    :try_end_bb
    .catchall {:try_start_4e .. :try_end_bb} :catchall_eb

    if-nez v4, :cond_cb

    .line 573
    int-to-float v4, v14

    add-float/2addr v4, v0

    add-float/2addr v4, v9

    .line 574
    int-to-float v0, v11

    add-float/2addr v0, v1

    add-float/2addr v13, v0

    .line 575
    add-float/2addr v0, v15

    .line 576
    int-to-float v1, v3

    add-float/2addr v1, v2

    add-float v1, v1, p7

    .line 577
    sub-float/2addr v13, v4

    .line 578
    sub-float/2addr v1, v0

    .line 579
    goto :goto_d1

    .line 580
    :cond_cb
    sub-float/2addr v10, v9

    add-float/2addr v13, v10

    .line 581
    sub-float v16, v16, v15

    add-float v1, v16, p7

    .line 583
    :goto_d1
    goto :goto_d8

    .line 584
    :cond_d2
    sub-float/2addr v10, v9

    add-float/2addr v13, v10

    .line 585
    sub-float v16, v16, v15

    add-float v1, v16, p7

    .line 588
    :goto_d8
    sub-float/2addr v1, v13

    .line 589
    cmpg-float v0, v1, p0

    if-gez v0, :cond_e0

    move/from16 v5, p0

    goto :goto_e1

    :cond_e0
    move v5, v1

    .line 590
    :goto_e1
    const v0, 0x3f0ccccd    # 0.55f

    mul-float/2addr v12, v0

    .line 591
    cmpl-float v0, v5, v12

    if-lez v0, :cond_ea

    move v5, v12

    .line 592
    :cond_ea
    return v5

    .line 593
    :catchall_eb
    move-exception v0

    goto :goto_f6

    .line 545
    :cond_ed
    const/16 p0, 0x0

    :goto_ef
    return p0

    .line 541
    :cond_f0
    const/16 p0, 0x0

    :goto_f2
    return p0

    .line 593
    :catchall_f3
    move-exception v0

    const/16 p0, 0x0

    .line 594
    :goto_f6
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

    .line 595
    return p0
.end method

.method private static findContainerIndex(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I
    .registers 3

    .line 64
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeHourFirstContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v0

    if-ne p1, v0, :cond_8

    const/4 p0, 0x0

    return p0

    .line 65
    :cond_8
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeHourSecondContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v0

    if-ne p1, v0, :cond_10

    const/4 p0, 0x1

    return p0

    .line 66
    :cond_10
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeSymbolContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v0

    if-ne p1, v0, :cond_18

    const/4 p0, 0x2

    return p0

    .line 67
    :cond_18
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeMinutesFirstContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v0

    if-ne p1, v0, :cond_20

    const/4 p0, 0x3

    return p0

    .line 68
    :cond_20
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeMinutesSecondContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object p0

    if-ne p1, p0, :cond_28

    const/4 p0, 0x4

    return p0

    .line 69
    :cond_28
    const/4 p0, -0x1

    return p0
.end method

.method private static getContainers(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;
    .registers 4

    .line 286
    const/4 v0, 0x5

    new-array v0, v0, [Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    .line 287
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeHourFirstContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v1

    const/4 v2, 0x0

    aput-object v1, v0, v2

    .line 288
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeHourSecondContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v1

    const/4 v2, 0x1

    aput-object v1, v0, v2

    .line 289
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeSymbolContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v1

    const/4 v2, 0x2

    aput-object v1, v0, v2

    .line 290
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeMinutesFirstContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v1

    const/4 v2, 0x3

    aput-object v1, v0, v2

    .line 291
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeMinutesSecondContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object p0

    const/4 v1, 0x4

    aput-object p0, v0, v1

    .line 286
    return-object v0
.end method

.method private static getDigitText(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Ljava/lang/String;
    .registers 3

    .line 756
    invoke-static {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getVisibleTextView(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Landroid/widget/TextView;

    move-result-object p0

    .line 757
    const/4 v0, 0x0

    if-nez p0, :cond_8

    return-object v0

    .line 758
    :cond_8
    invoke-virtual {p0}, Landroid/widget/TextView;->getText()Ljava/lang/CharSequence;

    move-result-object p0

    .line 759
    if-eqz p0, :cond_1e

    invoke-interface {p0}, Ljava/lang/CharSequence;->length()I

    move-result v1

    if-nez v1, :cond_15

    goto :goto_1e

    .line 760
    :cond_15
    invoke-interface {p0}, Ljava/lang/CharSequence;->toString()Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 759
    :cond_1e
    :goto_1e
    return-object v0
.end method

.method private static getDigitTextSize(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)F
    .registers 1

    .line 764
    invoke-static {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getVisibleTextView(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Landroid/widget/TextView;

    move-result-object p0

    .line 765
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

    .line 769
    const/4 v0, 0x0

    if-nez p0, :cond_4

    return v0

    .line 770
    :cond_4
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    .line 771
    if-nez p0, :cond_b

    return v0

    .line 772
    :cond_b
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getWidth()I

    move-result v0

    .line 773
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

    .line 601
    invoke-virtual {p3}, Landroid/graphics/Paint;->getTypeface()Landroid/graphics/Typeface;

    move-result-object v0

    .line 602
    invoke-virtual {p2}, Landroid/graphics/Paint;->getTypeface()Landroid/graphics/Typeface;

    move-result-object v1

    .line 603
    invoke-static {v0}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v0

    invoke-static {v1}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v1

    .line 604
    invoke-virtual {p3}, Landroid/graphics/Paint;->getTextSize()F

    move-result v2

    const/high16 v3, 0x40000000    # 2.0f

    mul-float/2addr v2, v3

    invoke-static {v2}, Ljava/lang/Math;->round(F)I

    move-result v2

    .line 605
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

    .line 607
    sget-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->GLYPH_METRICS_CACHE:Landroid/util/LruCache;

    invoke-virtual {v0, p0}, Landroid/util/LruCache;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [F

    .line 608
    if-eqz v0, :cond_66

    return-object v0

    .line 610
    :cond_66
    new-instance v7, Landroid/graphics/Path;

    invoke-direct {v7}, Landroid/graphics/Path;-><init>()V

    .line 611
    new-instance v0, Landroid/graphics/RectF;

    invoke-direct {v0}, Landroid/graphics/RectF;-><init>()V

    .line 613
    invoke-virtual {p4}, Ljava/lang/String;->length()I

    move-result v4

    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v3, 0x0

    move-object v1, p1

    move-object v2, p4

    invoke-virtual/range {v1 .. v7}, Landroid/graphics/Paint;->getTextPath(Ljava/lang/String;IIFFLandroid/graphics/Path;)V

    .line 614
    const/4 p1, 0x1

    invoke-virtual {v7, v0, p1}, Landroid/graphics/Path;->computeBounds(Landroid/graphics/RectF;Z)V

    .line 615
    invoke-virtual {v1, v2}, Landroid/graphics/Paint;->measureText(Ljava/lang/String;)F

    move-result p4

    .line 616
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

    .line 618
    invoke-virtual {v7}, Landroid/graphics/Path;->reset()V

    .line 619
    const/4 v5, 0x0

    const/4 v6, 0x0

    const-string v2, ":"

    const/4 v3, 0x0

    const/4 v4, 0x1

    move-object v1, p2

    invoke-virtual/range {v1 .. v7}, Landroid/graphics/Paint;->getTextPath(Ljava/lang/String;IIFFLandroid/graphics/Path;)V

    .line 620
    invoke-virtual {v7, v0, p1}, Landroid/graphics/Path;->computeBounds(Landroid/graphics/RectF;Z)V

    .line 621
    const-string p2, ":"

    invoke-virtual {v1, p2}, Landroid/graphics/Paint;->measureText(Ljava/lang/String;)F

    move-result p2

    .line 622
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

    .line 623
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

    .line 625
    invoke-virtual {v7}, Landroid/graphics/Path;->reset()V

    .line 626
    const/4 v5, 0x0

    const/4 v6, 0x0

    const-string v2, "1"

    const/4 v3, 0x0

    const/4 v4, 0x1

    move-object v1, p3

    invoke-virtual/range {v1 .. v7}, Landroid/graphics/Paint;->getTextPath(Ljava/lang/String;IIFFLandroid/graphics/Path;)V

    .line 627
    invoke-virtual {v7, v0, p1}, Landroid/graphics/Path;->computeBounds(Landroid/graphics/RectF;Z)V

    .line 629
    invoke-virtual {v0}, Landroid/graphics/RectF;->isEmpty()Z

    move-result p3

    const/4 v2, 0x4

    if-eqz p3, :cond_e6

    .line 630
    const-string p3, "1"

    invoke-virtual {v1, p3}, Landroid/graphics/Paint;->measureText(Ljava/lang/String;)F

    move-result p3

    const v0, 0x3eb33333    # 0.35f

    mul-float/2addr p3, v0

    goto :goto_136

    .line 632
    :cond_e6
    iget p3, v0, Landroid/graphics/RectF;->bottom:F

    iget v1, v0, Landroid/graphics/RectF;->top:F

    sub-float/2addr p3, v1

    .line 633
    iget v1, v0, Landroid/graphics/RectF;->top:F

    const v3, 0x3f0ccccd    # 0.55f

    mul-float/2addr v3, p3

    add-float/2addr v1, v3

    invoke-static {v1}, Ljava/lang/Math;->round(F)I

    move-result v1

    .line 634
    iget v3, v0, Landroid/graphics/RectF;->top:F

    const v4, 0x3f47ae14    # 0.78f

    mul-float/2addr p3, v4

    add-float/2addr v3, p3

    invoke-static {v3}, Ljava/lang/Math;->round(F)I

    move-result p3

    .line 635
    if-gt p3, v1, :cond_105

    add-int/lit8 p3, v1, 0x2

    .line 636
    :cond_105
    new-instance v3, Landroid/graphics/Region;

    iget v4, v0, Landroid/graphics/RectF;->left:F

    float-to-double v4, v4

    .line 637
    invoke-static {v4, v5}, Ljava/lang/Math;->floor(D)D

    move-result-wide v4

    double-to-int v4, v4

    sub-int/2addr v4, v2

    iget v5, v0, Landroid/graphics/RectF;->right:F

    float-to-double v5, v5

    .line 638
    invoke-static {v5, v6}, Ljava/lang/Math;->ceil(D)D

    move-result-wide v5

    double-to-int v5, v5

    add-int/2addr v5, v2

    invoke-direct {v3, v4, v1, v5, p3}, Landroid/graphics/Region;-><init>(IIII)V

    .line 639
    new-instance p3, Landroid/graphics/Region;

    invoke-direct {p3}, Landroid/graphics/Region;-><init>()V

    .line 640
    invoke-virtual {p3, v7, v3}, Landroid/graphics/Region;->setPath(Landroid/graphics/Path;Landroid/graphics/Region;)Z

    .line 641
    invoke-virtual {p3}, Landroid/graphics/Region;->getBounds()Landroid/graphics/Rect;

    move-result-object p3

    .line 642
    if-eqz p3, :cond_134

    invoke-virtual {p3}, Landroid/graphics/Rect;->isEmpty()Z

    move-result v1

    if-nez v1, :cond_134

    iget p3, p3, Landroid/graphics/Rect;->left:I

    int-to-float p3, p3

    goto :goto_136

    :cond_134
    iget p3, v0, Landroid/graphics/RectF;->left:F

    .line 645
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

    .line 646
    sget-object p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->GLYPH_METRICS_CACHE:Landroid/util/LruCache;

    invoke-virtual {p1, p0, v0}, Landroid/util/LruCache;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 647
    return-object v0
.end method

.method private static getGlyphOriginX(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Landroid/widget/TextView;)F
    .registers 6

    .line 651
    const/high16 v0, 0x7fc00000    # Float.NaN

    if-eqz p0, :cond_64

    if-nez p1, :cond_7

    goto :goto_64

    .line 652
    :cond_7
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    .line 653
    if-nez p0, :cond_e

    return v0

    .line 654
    :cond_e
    invoke-virtual {p1}, Landroid/widget/TextView;->getLayout()Landroid/text/Layout;

    move-result-object v1

    .line 655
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

    .line 656
    :goto_21
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getWidth()I

    move-result v3

    if-lez v3, :cond_3a

    invoke-virtual {p1}, Landroid/widget/TextView;->getWidth()I

    move-result v3

    if-lez v3, :cond_3a

    .line 657
    invoke-virtual {p1}, Landroid/widget/TextView;->getLeft()I

    move-result p0

    int-to-float p0, p0

    invoke-virtual {p1}, Landroid/widget/TextView;->getCompoundPaddingLeft()I

    move-result p1

    int-to-float p1, p1

    add-float/2addr p0, p1

    add-float/2addr p0, v2

    return p0

    .line 659
    :cond_3a
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getMeasuredWidth()I

    move-result v3

    if-lez v3, :cond_63

    invoke-virtual {p1}, Landroid/widget/TextView;->getMeasuredWidth()I

    move-result v3

    if-lez v3, :cond_63

    if-eqz v1, :cond_63

    .line 660
    invoke-virtual {v1}, Landroid/text/Layout;->getLineCount()I

    move-result v1

    if-lez v1, :cond_63

    .line 661
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getMeasuredWidth()I

    move-result p0

    invoke-virtual {p1}, Landroid/widget/TextView;->getMeasuredWidth()I

    move-result v0

    sub-int/2addr p0, v0

    int-to-float p0, p0

    const/high16 v0, 0x3f000000    # 0.5f

    mul-float/2addr p0, v0

    .line 662
    invoke-virtual {p1}, Landroid/widget/TextView;->getCompoundPaddingLeft()I

    move-result p1

    int-to-float p1, p1

    add-float/2addr p0, p1

    add-float/2addr p0, v2

    .line 661
    return p0

    .line 664
    :cond_63
    return v0

    .line 651
    :cond_64
    :goto_64
    return v0
.end method

.method private static getRawLeftPos(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;ILcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;Z)I
    .registers 5

    .line 777
    const/4 v0, 0x0

    if-nez p0, :cond_4

    return v0

    .line 778
    :cond_4
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    .line 779
    if-nez p0, :cond_b

    return v0

    .line 780
    :cond_b
    if-eqz p2, :cond_11

    iget-object p2, p2, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->appliedDx:[I

    aget v0, p2, p1

    .line 781
    :cond_11
    if-eqz p3, :cond_1f

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getWidth()I

    move-result p1

    if-lez p1, :cond_1f

    .line 782
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLeft()I

    move-result p0

    sub-int/2addr p0, v0

    return p0

    .line 784
    :cond_1f
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object p1

    .line 785
    instance-of p2, p1, Landroid/widget/FrameLayout$LayoutParams;

    if-eqz p2, :cond_2c

    .line 786
    check-cast p1, Landroid/widget/FrameLayout$LayoutParams;

    iget p0, p1, Landroid/widget/FrameLayout$LayoutParams;->leftMargin:I

    return p0

    .line 788
    :cond_2c
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLeft()I

    move-result p0

    sub-int/2addr p0, v0

    return p0
.end method

.method private static getTopMargin(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I
    .registers 3

    .line 792
    const/4 v0, 0x0

    if-nez p0, :cond_4

    return v0

    .line 793
    :cond_4
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    .line 794
    if-nez p0, :cond_b

    return v0

    .line 795
    :cond_b
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLayoutParams()Landroid/view/ViewGroup$LayoutParams;

    move-result-object v0

    .line 796
    instance-of v1, v0, Landroid/widget/FrameLayout$LayoutParams;

    if-eqz v1, :cond_18

    .line 797
    check-cast v0, Landroid/widget/FrameLayout$LayoutParams;

    iget p0, v0, Landroid/widget/FrameLayout$LayoutParams;->topMargin:I

    return p0

    .line 799
    :cond_18
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getTop()I

    move-result p0

    return p0
.end method

.method private static getVisibleTextView(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)Landroid/widget/TextView;
    .registers 2

    .line 749
    const/4 v0, 0x0

    if-nez p0, :cond_4

    return-object v0

    .line 750
    :cond_4
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object p0

    .line 751
    if-nez p0, :cond_b

    return-object v0

    .line 752
    :cond_b
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getVisibleTextView()Lcom/oplus/keyguard/clock/digital/widget/MyCustomizedTextView;

    move-result-object p0

    return-object p0
.end method

.method private static isAnimActive(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)Z
    .registers 2

    .line 733
    if-eqz p0, :cond_18

    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v0, :cond_18

    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 734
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

    .line 733
    :goto_19
    return p0
.end method

.method private static isMiSansFamily(Ljava/lang/String;)Z
    .registers 2

    .line 60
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

    .line 739
    :try_start_0
    invoke-virtual {p0}, Landroid/view/View;->getContext()Landroid/content/Context;

    move-result-object p0

    .line 740
    if-eqz p0, :cond_16

    .line 741
    const-string v0, "power"

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/os/PowerManager;

    .line 742
    if-eqz p0, :cond_16

    invoke-virtual {p0}, Landroid/os/PowerManager;->isInteractive()Z

    move-result p0
    :try_end_14
    .catchall {:try_start_0 .. :try_end_14} :catchall_15

    return p0

    .line 744
    :catchall_15
    move-exception p0

    :cond_16
    nop

    .line 745
    const/4 p0, 0x1

    return p0
.end method

.method public static onAnimatedTimeChange(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 9

    .line 134
    if-nez p0, :cond_3

    return-void

    .line 135
    :cond_3
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isAttachedToWindow()Z

    move-result v0

    if-eqz v0, :cond_1d

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isShown()Z

    move-result v0

    if-eqz v0, :cond_1d

    .line 136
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

    .line 137
    const/4 v6, 0x0

    const/4 v7, 0x0

    const/4 v3, 0x1

    const/4 v4, 0x0

    const/4 v5, 0x0

    move-object v1, p0

    invoke-static/range {v1 .. v7}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 138
    return-void
.end method

.method public static onContainerLayout(Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)V
    .registers 6

    .line 80
    if-nez p0, :cond_3

    return-void

    .line 81
    :cond_3
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getDigitalTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    move-result-object v0

    .line 82
    if-nez v0, :cond_a

    return-void

    .line 83
    :cond_a
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getParent()Landroid/view/ViewParent;

    move-result-object v1

    .line 84
    instance-of v2, v1, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    if-nez v2, :cond_13

    return-void

    .line 85
    :cond_13
    check-cast v1, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    .line 86
    invoke-static {v1, p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->findContainerIndex(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)I

    move-result p0

    .line 87
    if-gez p0, :cond_1c

    return-void

    .line 89
    :cond_1c
    sget-object v2, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v2, v1}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    .line 90
    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isMiSansFamily(Ljava/lang/String;)Z

    move-result v3

    const/4 v4, 0x0

    if-nez v3, :cond_3a

    .line 91
    if-eqz v2, :cond_39

    .line 92
    iget-object v0, v2, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->appliedDx:[I

    aput v4, v0, p0

    .line 93
    iget-object v0, v2, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->targetDx:[I

    aput v4, v0, p0

    .line 95
    :cond_39
    return-void

    .line 97
    :cond_3a
    if-nez v2, :cond_47

    .line 98
    new-instance v2, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    const/4 v3, 0x0

    invoke-direct {v2, v3}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;-><init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper-IA;)V

    .line 99
    sget-object v3, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v3, v1, v2}, Ljava/util/WeakHashMap;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 101
    :cond_47
    iget-object v1, v2, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->appliedDx:[I

    aput v4, v1, p0

    .line 102
    iget-object v1, v2, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->targetDx:[I

    aget v1, v1, p0

    .line 103
    if-eqz v1, :cond_58

    .line 104
    invoke-virtual {v0, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->offsetLeftAndRight(I)V

    .line 105
    iget-object v0, v2, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->appliedDx:[I

    aput v1, v0, p0

    .line 107
    :cond_58
    return-void
.end method

.method public static onDetached(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 3

    .line 166
    if-nez p0, :cond_3

    return-void

    .line 167
    :cond_3
    sget-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v0, p0}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    .line 168
    if-eqz v0, :cond_20

    .line 169
    iget-object v1, v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v1, :cond_19

    .line 170
    iget-object v1, v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {v1}, Landroid/animation/ValueAnimator;->cancel()V

    .line 171
    const/4 v1, 0x0

    iput-object v1, v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 173
    :cond_19
    invoke-static {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->getContainers(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object p0

    invoke-static {p0, v0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->clearContainerTx([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)V

    .line 175
    :cond_20
    return-void
.end method

.method public static onGeometryChanged(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 8

    .line 129
    if-nez p0, :cond_3

    return-void

    .line 130
    :cond_3
    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v1, 0x0

    const/4 v2, 0x0

    const/4 v3, 0x1

    const/4 v4, 0x0

    move-object v0, p0

    invoke-static/range {v0 .. v6}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 131
    return-void
.end method

.method public static onImmediateUpdate(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 16

    .line 110
    if-nez p0, :cond_3

    return-void

    .line 111
    :cond_3
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isMiSansFamily(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_18

    .line 112
    const/4 v6, 0x1

    const/4 v7, 0x0

    const/4 v2, 0x0

    const/4 v3, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x0

    move-object v1, p0

    invoke-static/range {v1 .. v7}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 113
    return-void

    .line 115
    :cond_18
    move-object v1, p0

    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isAttachedToWindow()Z

    move-result p0

    if-eqz p0, :cond_33

    invoke-virtual {v1}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isShown()Z

    move-result p0

    if-eqz p0, :cond_33

    .line 116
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

    .line 117
    const/4 v13, 0x0

    const/4 v14, 0x0

    const/4 v10, 0x0

    const/4 v11, 0x0

    const/4 v12, 0x0

    move-object v8, v1

    invoke-static/range {v8 .. v14}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 118
    return-void
.end method

.method public static onLayout(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;)V
    .registers 9

    .line 121
    if-nez p0, :cond_3

    return-void

    .line 122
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

    .line 123
    return-void

    .line 125
    :cond_16
    const/4 v6, 0x0

    const/4 v7, 0x0

    const/4 v2, 0x0

    const/4 v3, 0x0

    const/4 v4, 0x0

    const/4 v5, 0x1

    move-object v1, p0

    invoke-static/range {v1 .. v7}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 126
    return-void
.end method

.method public static onRefreshTimeText(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;Lcom/oplus/keyguard/clock/digital/domain/state/SingleClockViewState;Lcom/oplus/keyguard/clock/digital/domain/state/SingleClockViewState;)V
    .registers 13

    .line 145
    if-nez p0, :cond_3

    return-void

    .line 146
    :cond_3
    nop

    .line 147
    const/4 v0, 0x0

    if-eqz p1, :cond_12

    .line 148
    invoke-virtual {p1}, Lcom/oplus/keyguard/clock/digital/ui/pipeline/RenderPipelineContext;->getToState()Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;

    move-result-object p1

    .line 149
    if-eqz p1, :cond_12

    .line 150
    invoke-virtual {p1}, Lcom/oplus/keyguard/clock/digital/domain/state/ClockViewRootState;->isOneShotAnim()Z

    move-result p1

    goto :goto_13

    .line 153
    :cond_12
    move p1, v0

    :goto_13
    const/4 v1, 0x1

    if-eqz p2, :cond_26

    if-eqz p3, :cond_26

    .line 154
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

    .line 155
    :goto_27
    if-nez p1, :cond_43

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isAttachedToWindow()Z

    move-result p1

    if-eqz p1, :cond_43

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->isShown()Z

    move-result p1

    if-eqz p1, :cond_43

    .line 156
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

    .line 157
    :goto_44
    const/4 v7, 0x0

    const/4 v8, 0x0

    const/4 v5, 0x0

    const/4 v6, 0x0

    move-object v2, p0

    invoke-static/range {v2 .. v8}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 158
    return-void
.end method

.method public static onTransitionCancel(Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;Z)V
    .registers 7

    .line 244
    const/4 v0, 0x0

    if-eqz p0, :cond_8

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;->getClockTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    move-result-object p0

    goto :goto_9

    :cond_8
    move-object p0, v0

    .line 245
    :goto_9
    if-eqz p1, :cond_f

    invoke-virtual {p1}, Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;->getClockTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    move-result-object v0

    .line 246
    :cond_f
    sget-object p1, Ljava/util/Locale;->US:Ljava/util/Locale;

    .line 247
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

    .line 246
    const-string v2, "txCancel: from=%x to=%x active=%b"

    invoke-static {p1, v2, v1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    const-string v1, "MiSansColonOneKerning"

    invoke-static {v1, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 248
    xor-int/lit8 p1, p2, 0x1

    const/4 v1, -0x1

    invoke-static {p0, v1, p1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->bumpFreeze(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;IZ)V

    .line 249
    if-eqz v0, :cond_43

    if-eq v0, p0, :cond_43

    .line 250
    xor-int/lit8 p0, p2, 0x1

    invoke-static {v0, v1, p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->bumpFreeze(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;IZ)V

    .line 252
    :cond_43
    return-void
.end method

.method public static onTransitionEnd(Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;)V
    .registers 5

    .line 233
    const/4 v0, 0x0

    if-eqz p0, :cond_8

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;->getClockTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    move-result-object p0

    goto :goto_9

    :cond_8
    move-object p0, v0

    .line 234
    :goto_9
    if-eqz p1, :cond_f

    invoke-virtual {p1}, Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;->getClockTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    move-result-object v0

    .line 235
    :cond_f
    sget-object p1, Ljava/util/Locale;->US:Ljava/util/Locale;

    .line 236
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

    .line 235
    const-string v2, "txEnd: from=%x to=%x"

    invoke-static {p1, v2, v1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    const-string v1, "MiSansColonOneKerning"

    invoke-static {v1, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 237
    const/4 p1, -0x1

    const/4 v1, 0x1

    invoke-static {p0, p1, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->bumpFreeze(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;IZ)V

    .line 238
    if-eqz v0, :cond_3c

    if-eq v0, p0, :cond_3c

    .line 239
    invoke-static {v0, p1, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->bumpFreeze(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;IZ)V

    .line 241
    :cond_3c
    return-void
.end method

.method public static onTransitionStart(Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;)V
    .registers 5

    .line 222
    const/4 v0, 0x0

    if-eqz p0, :cond_8

    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;->getClockTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    move-result-object p0

    goto :goto_9

    :cond_8
    move-object p0, v0

    .line 223
    :goto_9
    if-eqz p1, :cond_f

    invoke-virtual {p1}, Lcom/oplus/keyguard/clock/digital/ui/view/SingleClockView;->getClockTimeView()Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    move-result-object v0

    .line 224
    :cond_f
    sget-object p1, Ljava/util/Locale;->US:Ljava/util/Locale;

    .line 225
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

    .line 224
    const-string v2, "txStart: from=%x to=%x"

    invoke-static {p1, v2, v1}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    const-string v1, "MiSansColonOneKerning"

    invoke-static {v1, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 226
    const/4 p1, 0x1

    invoke-static {p0, p1, p1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->bumpFreeze(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;IZ)V

    .line 227
    if-eqz v0, :cond_3b

    if-eq v0, p0, :cond_3b

    .line 228
    invoke-static {v0, p1, p1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->bumpFreeze(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;IZ)V

    .line 230
    :cond_3b
    return-void
.end method

.method private static startOrRetargetToZeroAnimator([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[F)V
    .registers 8

    .line 669
    nop

    .line 670
    const/4 v0, 0x0

    move v1, v0

    :goto_3
    const/4 v2, 0x5

    if-ge v1, v2, :cond_18

    .line 671
    aget v3, p2, v1

    invoke-static {v3}, Ljava/lang/Math;->abs(F)F

    move-result v3

    const/high16 v4, 0x3f000000    # 0.5f

    cmpl-float v3, v3, v4

    if-lez v3, :cond_15

    .line 672
    nop

    .line 673
    const/4 v1, 0x1

    goto :goto_19

    .line 670
    :cond_15
    add-int/lit8 v1, v1, 0x1

    goto :goto_3

    :cond_18
    move v1, v0

    .line 676
    :goto_19
    const/4 v3, 0x0

    if-nez v1, :cond_2b

    .line 677
    iget-object p2, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz p2, :cond_27

    .line 678
    iget-object p2, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {p2}, Landroid/animation/ValueAnimator;->cancel()V

    .line 679
    iput-object v3, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 681
    :cond_27
    invoke-static {p0, p1}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->clearContainerTx([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)V

    .line 682
    return-void

    .line 684
    :cond_2b
    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-eqz v1, :cond_36

    .line 685
    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    invoke-virtual {v1}, Landroid/animation/ValueAnimator;->cancel()V

    .line 686
    iput-object v3, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 688
    :cond_36
    nop

    :goto_37
    if-ge v0, v2, :cond_53

    .line 689
    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    aget v3, p2, v0

    aput v3, v1, v0

    .line 690
    iget-object v1, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aget v3, p2, v0

    aput v3, v1, v0

    .line 691
    aget-object v1, p0, v0

    if-eqz v1, :cond_50

    .line 692
    aget-object v1, p0, v0

    aget v3, p2, v0

    invoke-virtual {v1, v3}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->setTranslationX(F)V

    .line 688
    :cond_50
    add-int/lit8 v0, v0, 0x1

    goto :goto_37

    .line 695
    :cond_53
    const/4 p2, 0x2

    new-array p2, p2, [F

    fill-array-data p2, :array_7e

    invoke-static {p2}, Landroid/animation/ValueAnimator;->ofFloat([F)Landroid/animation/ValueAnimator;

    move-result-object p2

    .line 696
    const-wide/16 v0, 0x168

    invoke-virtual {p2, v0, v1}, Landroid/animation/ValueAnimator;->setDuration(J)Landroid/animation/ValueAnimator;

    .line 697
    sget-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->EASE_OUT:Landroid/view/animation/PathInterpolator;

    invoke-virtual {p2, v0}, Landroid/animation/ValueAnimator;->setInterpolator(Landroid/animation/TimeInterpolator;)V

    .line 698
    new-instance v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;

    invoke-direct {v0, p1, p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;-><init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)V

    invoke-virtual {p2, v0}, Landroid/animation/ValueAnimator;->addUpdateListener(Landroid/animation/ValueAnimator$AnimatorUpdateListener;)V

    .line 712
    new-instance v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;

    invoke-direct {v0, p1, p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;-><init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)V

    invoke-virtual {p2, v0}, Landroid/animation/ValueAnimator;->addListener(Landroid/animation/Animator$AnimatorListener;)V

    .line 728
    iput-object p2, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 729
    invoke-virtual {p2}, Landroid/animation/ValueAnimator;->start()V

    .line 730
    return-void

    nop

    :array_7e
    .array-data 4
        0x0
        0x3f800000    # 1.0f
    .end array-data
.end method

.method public static syncForSnapshotAndGetOffsetX(Landroid/view/View;)F
    .registers 13

    .line 186
    instance-of v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    const/4 v1, 0x0

    if-nez v0, :cond_6

    return v1

    .line 187
    :cond_6
    check-cast p0, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;

    .line 188
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getParent()Landroid/view/ViewParent;

    move-result-object v0

    .line 189
    instance-of v2, v0, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    if-nez v2, :cond_11

    return v1

    .line 190
    :cond_11
    check-cast v0, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    .line 191
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getParent()Landroid/view/ViewParent;

    move-result-object v1

    .line 192
    instance-of v2, v1, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    if-eqz v2, :cond_af

    .line 193
    move-object v3, v1

    check-cast v3, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;

    .line 194
    sget-object v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v1, v3}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    .line 195
    const/4 v2, 0x0

    if-eqz v1, :cond_30

    iget v4, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    if-lez v4, :cond_30

    const/4 v4, 0x1

    move v10, v4

    goto :goto_31

    :cond_30
    move v10, v2

    .line 196
    :goto_31
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLeft()I

    move-result v11

    .line 197
    if-nez v10, :cond_56

    .line 198
    invoke-virtual {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getConfigFamilyName()Ljava/lang/String;

    move-result-object v4

    invoke-static {v4}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->isMiSansFamily(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_4b

    .line 199
    const/4 v8, 0x0

    const/4 v9, 0x1

    const/4 v4, 0x0

    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v7, 0x1

    invoke-static/range {v3 .. v9}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    goto :goto_56

    .line 200
    :cond_4b
    if-eqz v1, :cond_56

    .line 201
    const/4 v8, 0x1

    const/4 v9, 0x1

    const/4 v4, 0x0

    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v7, 0x0

    invoke-static/range {v3 .. v9}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->applyInternal(Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;ZZZZZZ)V

    .line 204
    :cond_56
    :goto_56
    invoke-virtual {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeView;->getLeft()I

    move-result p0

    .line 205
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getTranslationX()F

    move-result v1

    .line 206
    sub-int/2addr p0, v11

    .line 207
    invoke-virtual {v3}, Lcom/oplus/keyguard/clock/digital/ui/view/ClockTimeView;->getTimeMinutesFirstContainer()Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    move-result-object v4

    if-ne v0, v4, :cond_ac

    .line 208
    sget-object v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->STATES:Ljava/util/WeakHashMap;

    invoke-virtual {v0, v3}, Ljava/util/WeakHashMap;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    .line 209
    if-eqz v0, :cond_74

    iget-object v0, v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->appliedDx:[I

    const/4 v2, 0x3

    aget v2, v0, v2

    .line 210
    :cond_74
    if-nez v2, :cond_83

    if-nez p0, :cond_83

    invoke-static {v1}, Ljava/lang/Math;->abs(F)F

    move-result v0

    const v4, 0x3dcccccd    # 0.1f

    cmpl-float v0, v0, v4

    if-lez v0, :cond_ac

    .line 211
    :cond_83
    sget-object v0, Ljava/util/Locale;->US:Ljava/util/Locale;

    .line 213
    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    invoke-static {p0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    invoke-static {v1}, Ljava/lang/Float;->valueOf(F)Ljava/lang/Float;

    move-result-object v5

    invoke-static {v10}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v6

    invoke-static {v3}, Ljava/lang/System;->identityHashCode(Ljava/lang/Object;)I

    move-result v3

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    filled-new-array {v2, v4, v5, v6, v3}, [Ljava/lang/Object;

    move-result-object v2

    .line 211
    const-string v3, "snapM1: dx=%d delta=%d tx=%.1f frozen=%b ctv=%x"

    invoke-static {v0, v3, v2}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    const-string v2, "MiSansColonOneKerning"

    invoke-static {v2, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 216
    :cond_ac
    int-to-float p0, p0

    add-float/2addr p0, v1

    return p0

    .line 218
    :cond_af
    invoke-virtual {v0}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->getTranslationX()F

    move-result p0

    return p0
.end method
