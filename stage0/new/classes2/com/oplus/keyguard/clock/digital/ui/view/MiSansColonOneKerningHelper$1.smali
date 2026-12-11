.class Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;
.super Ljava/lang/Object;
.source "MiSansColonOneKerningHelper.java"

# interfaces
.implements Landroid/animation/ValueAnimator$AnimatorUpdateListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->startOrRetargetToZeroAnimator([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;[F)V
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

    .line 698
    iput-object p1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    iput-object p2, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$containers:[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onAnimationUpdate(Landroid/animation/ValueAnimator;)V
    .registers 5

    .line 701
    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    iget v0, v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->freezeCount:I

    if-lez v0, :cond_7

    return-void

    .line 702
    :cond_7
    invoke-virtual {p1}, Landroid/animation/ValueAnimator;->getAnimatedValue()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/Float;

    invoke-virtual {p1}, Ljava/lang/Float;->floatValue()F

    move-result p1

    const/high16 v0, 0x3f800000    # 1.0f

    sub-float/2addr v0, p1

    .line 703
    const/4 p1, 0x0

    :goto_15
    const/4 v1, 0x5

    if-ge p1, v1, :cond_35

    .line 704
    iget-object v1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    iget-object v1, v1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    aget v1, v1, p1

    mul-float/2addr v1, v0

    .line 705
    iget-object v2, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    iget-object v2, v2, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    aput v1, v2, p1

    .line 706
    iget-object v2, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$containers:[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    aget-object v2, v2, p1

    if-eqz v2, :cond_32

    .line 707
    iget-object v2, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;->val$containers:[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    aget-object v2, v2, p1

    invoke-virtual {v2, v1}, Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;->setTranslationX(F)V

    .line 703
    :cond_32
    add-int/lit8 p1, p1, 0x1

    goto :goto_15

    .line 710
    :cond_35
    return-void
.end method
