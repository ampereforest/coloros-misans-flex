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

.field final appliedDx:[I

.field final curTx:[F

.field freezeCount:I

.field hasPrevLayoutLeft:Z

.field lastLoggedShift:F

.field lastMinuteTens:Ljava/lang/String;

.field lastRolloverMs:J

.field final prevLayoutLeft:[I

.field final startTx:[F

.field final targetDx:[I


# direct methods
.method private constructor <init>()V
    .registers 3

    .line 43
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 45
    const/4 v0, 0x5

    new-array v1, v0, [I

    iput-object v1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->appliedDx:[I

    .line 46
    new-array v1, v0, [I

    iput-object v1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->targetDx:[I

    .line 47
    new-array v1, v0, [F

    iput-object v1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->curTx:[F

    .line 48
    new-array v1, v0, [F

    iput-object v1, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->startTx:[F

    .line 49
    new-array v0, v0, [I

    iput-object v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->prevLayoutLeft:[I

    .line 54
    const v0, -0x3b864000    # -999.0f

    iput v0, p0, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;->lastLoggedShift:F

    return-void
.end method

.method synthetic constructor <init>(Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper-IA;)V
    .registers 2

    invoke-direct {p0}, Lcom/oplus/keyguard/clock/digital/ui/view/MiSansColonOneKerningHelper$AnimState;-><init>()V

    return-void
.end method
