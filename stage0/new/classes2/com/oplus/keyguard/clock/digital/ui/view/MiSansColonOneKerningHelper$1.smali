.class Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;
.super Ljava/lang/Object;
.source "MiSansColonOneKerningHelper.java"

# interfaces
.implements Landroid/animation/ValueAnimator$AnimatorUpdateListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->startOrRetargetAnimator([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[F)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$containers:[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

.field final synthetic val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;


# direct methods
.method constructor <init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;)V
    .registers 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 618
    iput-object p1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    iput-object p2, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$containers:[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onAnimationUpdate(Landroid/animation/ValueAnimator;)V
    .registers 6

    .line 621
    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    iget v0, v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    if-lez v0, :cond_7

    return-void

    .line 622
    :cond_7
    invoke-virtual {p1}, Landroid/animation/ValueAnimator;->getAnimatedValue()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/Float;

    invoke-virtual {p1}, Ljava/lang/Float;->floatValue()F

    move-result p1

    .line 623
    const/4 v0, 0x0

    :goto_12
    const/4 v1, 0x5

    if-ge v0, v1, :cond_40

    .line 624
    iget-object v1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    iget-object v1, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    aget v1, v1, v0

    iget-object v2, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    iget-object v2, v2, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->endTx:[F

    aget v2, v2, v0

    iget-object v3, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    iget-object v3, v3, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    aget v3, v3, v0

    sub-float/2addr v2, v3

    mul-float/2addr v2, p1

    add-float/2addr v1, v2

    .line 625
    iget-object v2, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    iget-object v2, v2, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aput v1, v2, v0

    .line 626
    iget-object v2, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$containers:[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    aget-object v2, v2, v0

    if-eqz v2, :cond_3d

    .line 627
    iget-object v2, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$containers:[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    aget-object v2, v2, v0

    invoke-virtual {v2, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->setTranslationX(F)V

    .line 623
    :cond_3d
    add-int/lit8 v0, v0, 0x1

    goto :goto_12

    .line 630
    :cond_40
    return-void
.end method
