.class Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;
.super Landroid/animation/AnimatorListenerAdapter;
.source "MiSansColonOneKerningHelper.java"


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

    .line 712
    iput-object p1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    iput-object p2, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;->val$containers:[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    invoke-direct {p0}, Landroid/animation/AnimatorListenerAdapter;-><init>()V

    return-void
.end method


# virtual methods
.method public onAnimationCancel(Landroid/animation/Animator;)V
    .registers 3

    .line 723
    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    iget-object v0, v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-ne v0, p1, :cond_b

    .line 724
    iget-object p1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    const/4 v0, 0x0

    iput-object v0, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 726
    :cond_b
    return-void
.end method

.method public onAnimationEnd(Landroid/animation/Animator;)V
    .registers 3

    .line 715
    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    iget-object v0, v0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    if-ne v0, p1, :cond_12

    .line 716
    iget-object p1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    const/4 v0, 0x0

    iput-object v0, p1, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->animator:Landroid/animation/ValueAnimator;

    .line 717
    iget-object p1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;->val$containers:[Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;

    iget-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$2;->val$st:Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;

    invoke-static {p1, v0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;->-$$Nest$smclearContainerTx([Lcom/oplus/keyguard/clock/digital/ui/view/DigitalTimeContainer;Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;)V

    .line 719
    :cond_12
    return-void
.end method
