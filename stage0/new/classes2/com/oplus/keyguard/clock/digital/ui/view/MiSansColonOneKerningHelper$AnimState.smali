.class final Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;
.super Ljava/lang/Object;
.source "MiSansColonOneKerningHelper.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "AnimState"
.end annotation


# instance fields
.field animator:Landroid/animation/ValueAnimator;

.field final curTx:[F

.field final endTx:[F

.field hasLaidLeft:Z

.field final laidLeft:[I

.field lastMinuteTens:Ljava/lang/String;

.field lastRolloverMs:J

.field final startTx:[F


# direct methods
.method private constructor <init>()V
    .registers 3

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x5

    new-array v1, v0, [F

    iput-object v1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    new-array v1, v0, [F

    iput-object v1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->endTx:[F

    new-array v1, v0, [F

    iput-object v1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    new-array v0, v0, [I

    iput-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->laidLeft:[I

    return-void
.end method

.method synthetic constructor <init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$1;)V
    .registers 2

    invoke-direct {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;-><init>()V

    return-void
.end method
