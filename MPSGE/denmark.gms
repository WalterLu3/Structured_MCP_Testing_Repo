*! title: Ramsey Model of Optimal Economic Growth
*! source: MCPLIB, denmark/model
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of denmark/model.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the MCPLIB folder denmark/: a Ramsey growth model for Denmark (the title).
* MCPLIB runs this model (model.gms, MPSGE model HAYASHI) for 20 scenarios, each set by a file
* of
* $setglobal lines that its run script writes; each scenario solves the model twice after a
* benchmark check. The 40 solves are the instances: run k is scenario ceil(k/2) and its first
* or
* second solve (the first is solved before the second, as in MCPLIB).
* The three solve statements lack their semicolons in MCPLIB, so the file does not compile in
* GAMS 54.3; they are added. The horizon files 2050.SET and 2100.SET are folded in (option
* HORIZN).
* The benchmark check (a solve with iterlim = 0) is commented out.
* Solver limits and option files are commented out.
* Instances, selected with --run (default 1):
*   run=1  armington (x0 = 0.5), carbon limit, TCOPT = 1
*   run=2  armington (x0 = 0.5), TCOPT = 2
*   run=3  hayashi (beta = 0.5), carbon limit, TCOPT = 1
*   run=4  hayashi (beta = 0.5), TCOPT = 2
*   run=5  ramsey, carbon limit, TCOPT = 1
*   run=6  ramsey, TCOPT = 2
*   run=7  g3 (beta = 0.3, x0 = 0.5, etrndx = 1, esubdm = 1), carbon limit, TCOPT = 1
*   run=8  g3 (beta = 0.3, x0 = 0.5, etrndx = 1, esubdm = 1), TCOPT = 2
*   run=9  johans_u (unemp = 1, xkshr = 0.9), carbon limit, TCOPT = 1
*   run=10  johans_u (unemp = 1, xkshr = 0.9), TCOPT = 2
*   run=11  bopcon (bopcon = 1), carbon limit, TCOPT = 1
*   run=12  bopcon (bopcon = 1), TCOPT = 2
*   run=13  johansen (xkshr = 0.9), carbon limit, TCOPT = 1
*   run=14  johansen (xkshr = 0.9), TCOPT = 2
*   run=15  uzawa (phi = 0.3), carbon limit, TCOPT = 1
*   run=16  uzawa (phi = 0.3), TCOPT = 2
*   run=17  ramsey_u (unemp = 1), carbon limit, TCOPT = 1
*   run=18  ramsey_u (unemp = 1), TCOPT = 2
*   run=19  mu (depr = 0.02, mu = 0.05, xkshr = 0.9), carbon limit, TCOPT = 1
*   run=20  mu (depr = 0.02, mu = 0.05, xkshr = 0.9), TCOPT = 2
*   run=21  hayashix (beta = 0.3, xkshr = 0.9), carbon limit, TCOPT = 1
*   run=22  hayashix (beta = 0.3, xkshr = 0.9), TCOPT = 2
*   run=23  beta50 (beta = 0.5), carbon limit, TCOPT = 1
*   run=24  beta50 (beta = 0.5), TCOPT = 2
*   run=25  hiarm (x0 = 0.5, etrndx = 3, esubdm = 6), carbon limit, TCOPT = 1
*   run=26  hiarm (x0 = 0.5, etrndx = 3, esubdm = 6), TCOPT = 2
*   run=27  loarm (x0 = 0.5, etrndx = 1, esubdm = 1), carbon limit, TCOPT = 1
*   run=28  loarm (x0 = 0.5, etrndx = 1, esubdm = 1), TCOPT = 2
*   run=29  xk50 (xkshr = 0.5), carbon limit, TCOPT = 1
*   run=30  xk50 (xkshr = 0.5), TCOPT = 2
*   run=31  xk75 (xkshr = 0.75), carbon limit, TCOPT = 1
*   run=32  xk75 (xkshr = 0.75), TCOPT = 2
*   run=33  lowesub (esub = 0.25), carbon limit, TCOPT = 1
*   run=34  lowesub (esub = 0.25), TCOPT = 2
*   run=35  green (green = 1), carbon limit, TCOPT = 1
*   run=36  green (green = 1), TCOPT = 2
*   run=37  phi10 (phi = 0.1), carbon limit, TCOPT = 1
*   run=38  phi10 (phi = 0.1), TCOPT = 2
*   run=39  esubdm1 (x0 = 0.5, esubdm = 1), carbon limit, TCOPT = 1
*   run=40  esubdm1 (x0 = 0.5, esubdm = 1), TCOPT = 2
$if not set run $set run 1
$ifE (%run%<1)or(%run%>40) $abort --run must be between 1 and 40
$eval scenario ceil(%run%/2)
$eval step %run%-2*(%scenario%-1)
$ifThen %scenario% == 1
$setglobal sc armington
$setglobal x0 0.5
$elseIf %scenario% == 2
$setglobal sc hayashi
$setglobal beta 0.5
$elseIf %scenario% == 3
$setglobal sc ramsey
$elseIf %scenario% == 4
$setglobal sc g3
$setglobal beta 0.3
$setglobal x0 0.5
$setglobal etrndx 1
$setglobal esubdm 1
$elseIf %scenario% == 5
$setglobal sc johans_u
$setglobal unemp 1
$setglobal xkshr 0.9
$elseIf %scenario% == 6
$setglobal sc bopcon
$setglobal bopcon 1
$elseIf %scenario% == 7
$setglobal sc johansen
$setglobal xkshr 0.9
$elseIf %scenario% == 8
$setglobal sc uzawa
$setglobal phi 0.3
$elseIf %scenario% == 9
$setglobal sc ramsey_u
$setglobal unemp 1
$elseIf %scenario% == 10
$setglobal sc mu
$setglobal depr 0.02
$setglobal mu 0.05
$setglobal xkshr 0.9
$elseIf %scenario% == 11
$setglobal sc hayashix
$setglobal beta 0.3
$setglobal xkshr 0.9
$elseIf %scenario% == 12
$setglobal sc beta50
$setglobal beta 0.5
$elseIf %scenario% == 13
$setglobal sc hiarm
$setglobal x0 0.5
$setglobal etrndx 3
$setglobal esubdm 6
$elseIf %scenario% == 14
$setglobal sc loarm
$setglobal x0 0.5
$setglobal etrndx 1
$setglobal esubdm 1
$elseIf %scenario% == 15
$setglobal sc xk50
$setglobal xkshr 0.5
$elseIf %scenario% == 16
$setglobal sc xk75
$setglobal xkshr 0.75
$elseIf %scenario% == 17
$setglobal sc lowesub
$setglobal esub 0.25
$elseIf %scenario% == 18
$setglobal sc green
$setglobal green 1
$elseIf %scenario% == 19
$setglobal sc phi10
$setglobal phi 0.1
$elseIf %scenario% == 20
$setglobal sc esubdm1
$setglobal x0 0.5
$setglobal esubdm 1
$endIf
$setglobal batch true
scalar instance_ 'solves done (testing repository: --step selects the instance)' /0/;
$TITLE  Ramsey Model of Optimal Economic Growth

*	Default values appear here:

$IF NOT SETGLOBAL SC     $SETGLOBAL SC     RAMSEY
$IF NOT SETGLOBAL ESUB   $SETGLOBAL ESUB   0.5
$IF NOT SETGLOBAL ETRNDX $SETGLOBAL ETRNDX 2
$IF NOT SETGLOBAL ESUBDM $SETGLOBAL ESUBDM 2
$IF NOT SETGLOBAL UNEMP  $SETGLOBAL UNEMP  0
$IF NOT SETGLOBAL DELTA  $SETGLOBAL DELTA  0.02
$IF NOT SETGLOBAL ESUBT  $SETGLOBAL ESUBT  0.5
$IF NOT SETGLOBAL DEPR	 $SETGLOBAL DEPR   0.07
$IF NOT SETGLOBAL MU	 $SETGLOBAL MU     0.
$IF NOT SETGLOBAL BOPCON $SETGLOBAL BOPCON 0
$IF NOT SETGLOBAL PHI    $SETGLOBAL PHI    0
$IF NOT SETGLOBAL XKSHR  $SETGLOBAL XKSHR  0
$IF NOT SETGLOBAL BETA   $SETGLOBAL BETA   1
$IF NOT SETGLOBAL HORIZN $SETGLOBAL HORIZN 2100
$IF NOT SETGLOBAL GREEN  $SETGLOBAL GREEN  0
$IF NOT SETGLOBAL BSINIT $SETGLOBAL BSINIT 0.10
$IF NOT SETGLOBAL BSGROW $SETGLOBAL BSGROW 0.10
$IF NOT SETGLOBAL BSCOST $SETGLOBAL BSCOST 2
$IF NOT SETGLOBAL GR     $SETGLOBAL GR     0.02
$IF NOT SETGLOBAL E0     $SETGLOBAL E0     0.05
$IF NOT SETGLOBAL X0     $SETGLOBAL X0     1
$IF NOT SETGLOBAL KSTOCK $SETGLOBAL KSTOCK 3

* --- testing repository: the MCPLIB files 2050.SET and 2100.SET, folded in
$ifThen %HORIZN% == 2050
*==>2050.SET

SET	T	Time periods /1997*2050/
	TL(T)	Time periods to be labeled 
		/2000,2010,2020,2030,2040,2050/;

PARAMETER	YEAR(T); YEAR(T) = 1996 + ORD(T);
$else
*==>2100.SET

SET	T	Time periods /1997*2100/
	TL(T)	Time periods to be labeled 
		/2000,2010,2020,2030,2040,2050,2060,2070,2080,2090,2100/;

PARAMETER	YEAR(T); YEAR(T) = 1996 + ORD(T);
$endIf

SCALAR
	BETA	Forward-looking share		/%BETA%/,
	BOPCON	Balance of payments constraint	/%BOPCON%/,
	BSCOST	Cost of carbon-free energy	/%BSCOST%/,
	BSGROW	Backstop growth rate (per yr)	/%BSGROW%/,
	BSINIT	Initial bound on backstop	/%BSINIT%/,
	DELTA	Limit on rate of wage decline	/%DELTA%/,
	DEPR	Annual depreciation rate	/%DEPR%/
	E0	Initial energy input		/%E0%/,
	X0	Initial macro exports		/%X0%/,
	ESUBT   Intertemporal elasticity	/%ESUBT%/,
	GR	Annual potential growth rate	/%GR%/,
	GREEN	Green production structure	/%GREEN%/,
	KSTOCK	Initial capital stock		/%KSTOCK%/,
	MU	Annual maintainence rate	/%MU%/,
	PHI	Adjustment speed		/%PHI%/,
	R	Annual net interest rate	/0.05/,
	UNEMP	Unemployment			/%UNEMP%/,
	XKSHR	Extant capital share		/%XKSHR%/,
	ETRNDX	Elasticity of transformation	/%ETRNDX%/,
	ESUB	Elasticity of substitution	/%ESUB%/
	ESUBDM	Elasticity of substitution	/%ESUBDM%/
	PBASE	Base year price			/1/
	RDCOST	Research and development cost	/0/
	RDIDEA	Research and development ideas ;

ABORT$(BETA EQ 0) "Forward-looking consumer share cannot be zero!", BETA;

*	Defining options for solvers

*	Set declarations

SETS	TFIRST(T)	First period
	TSECOND(T)	Second period
	TLAST(T)	Last period
	TRD(T)		Time periods in which R&D can be conducted;

*	Set definitions:

TFIRST(T)	= YES$(ORD(T) EQ 1);
TSECOND(T)	= YES$(ORD(T) EQ 2);
TLAST(T)	= YES$(ORD(T) EQ CARD(T));
TRD(T) = NO;
ALIAS (TT,T);

*	Defining scalars

SCALARS
	TCOPT	Terminal constraint option
	ETM	Etamacro production structure
	L0	Initial labor,
	K0	Initial rental capital,
	J0	Initial net investment,
	I0	Initial gross investment,
	C0	Initial consumption,
	D0	Production for the domestic market,
	M0	Base year imports
	A0	Base year Armington supply
	UBAR	Utility in benchmark
	PR_E	Price of energy			/1/,
	Y0	Initial GDP,

	CAPFLO	Capital flows (= (NOT BOPCON))
	PK0	Reference price for capital,
	PKA0	Reduced cost of investment,
	RK0	User cost of capital in benchmark;

*	ETA-Macro production?

ETM  = 1$(NOT GREEN);

*	Free capital flows?

CAPFLO = YES$(NOT BOPCON);

*============================================================================
*	Calibration
*============================================================================

*	Normalize output to unity:

Y0 = 1;

*	Domestic output:

ABORT$(X0 LT 0 OR X0 GT 1) " Invalide export share: ",X0;

X0 = ROUND(X0, 3);
D0 = ROUND(1 - X0, 3);

*	Net investment on the initial steady-state covers growth
*	plus deprecition:

J0	= (DEPR + GR) * KSTOCK;

*	Gross investment includes the adjustment cost premium:

I0	= J0 * (1 + PHI * J0/(2*KSTOCK));

*	Aggregate imports (determined by trade balance):

M0 = X0 - E0;

*	Aggregate supply:

A0 = D0 + M0;

*	Consumption equals gross output less gross investment less
*	energy costs less capital maintenance costs:

C0  = A0 - I0 - MU*KSTOCK;

DISPLAY I0, C0;

*	Price of capital stock is the marginal cost of a unit of 
*	capital plus interest:

PK0     = (1 + R) * (1+PHI*(DEPR+GR));
DISPLAY PK0;

*	Shadow price of adjustment premium for existing capital:

PKA0	= PHI*(DEPR+GR)**2/2;

*	Rental price of capital:

RK0	= PK0*(R+DEPR)/(1+R)-PKA0+MU;

*	Value of base year factor earnings:

K0	= RK0*KSTOCK;
L0	= Y0 - E0 - RK0 * KSTOCK;

ABORT$(L0<0)     "Inconsistent labor calibration!",L0;

DISPLAY PK0, PKA0, RK0, K0, L0;

*	Defining discounting and growth factors
PARAMETER	

	PREF(T)		Reference price for scaling,
	QREF(T)		Reference quantity
	CREF(T)		Reference consumption path for intertemporal consumer,
	CARBLIM(T)	Carbon target
	BS0(T)		Backstop technology stock
	KX(T)		Extant capital stock
	KXT		Terminal capital stock;

*	Reference price path is determined by the interest rate:

PREF(T)	= PBASE/(1+R)**(ORD(T)-1);

*	Reference quantity path is determined by the growth rate:

QREF(T)	= (1+GR)**(ORD(T)-1);

*	Reference consumption path for the intertemporal consumer:

CREF(T) = (C0-(1-BETA)*(L0+K0)) * QREF(T);

*	No carbon limits or backstop technologies in the reference 
*	equilibrum:

CARBLIM(T)	= 0;
BS0(T)		= 0;

*	Present value of consumption over the model horizon:

UBAR		= (C0-(1-BETA)*(L0+K0))*SUM(T,QREF(T)*PREF(T));
DISPLAY PREF, QREF, UBAR;

*	Extant capital depreciates over the model horizon:

KX(T)	= XKSHR * (RK0*KSTOCK-MU*KSTOCK) * (1-DEPR)**(ORD(T)-1);

*	Quantity of extant capital in the post-terminal period:

LOOP(TLAST(T), KXT = XKSHR * KSTOCK * (1-DEPR)**ORD(T));

*=============================================================
*	MPSGE Model Specification
*=============================================================

$ONTEXT

$MODEL:hayashi

$SECTORS:
	U		! Utility activity (intertemporal consumer)
	Y(T)		! Output activity 
	YX(T)$KX(T)	! Output from extant capital 
	M(T)$M0		! Imports
	X(T)		! Export
	J(T)		! Investment activity
	K(T)		! Capital activity
	C(T)		! Consumption activity
	A(T)		! Armington supply
	ME(T)		! Energy Imports
	RD(T)$TRD(T)	! Research and development
	BACKSTOP(T)$CARBLIM(T)		! Backstop energy production

$COMMODITIES:
	PU		! Price of utility
	PT		! Price of investment in the last period
	P_RD$RDIDEA	! Price of new ideas
	PFX(T)$BOPCON	! Price of foreign exchange
	PVFX$CAPFLO	! Price of foreign exchange (capital flows)
	PA(T)		! Price of domestic-import composite
	PD(T)$D0	! Price of output to the domestic market
	PM(T)$M0	! Price of imports
	PX(T)		! Price of exports
	PC(T)		! Price of consumption	
	PE(T)		! Price of energy in foreign currency
	PK(T)		! Price of capital
	RKX(T)$KX(T)	! Shadow price on extant capital
	PKA(T)$PHI	! Price of capital
	RK(T)		! Price of renting capital
	PL(T)		! Price of labor
	PBS(T)$CARBLIM(T)	! Shadow price on backstop technology
	PCARB(T)$CARBLIM(T)	! Price of emission restrictions

$CONSUMERS:
	RA
	WORKER(T)$(1-BETA)

$AUXILIARY:
	TC		! Terminal capital demand
	UR(T)$UNEMP	! Unemployment rate

$PROD:M(T)$M0
	O:PM(T)		Q:M0
	I:PFX(T)$BOPCON	Q:M0
	I:PVFX$CAPFLO	Q:(M0*PREF(T))	P:(1/PREF(T))

	
$PROD:C(T)
	O:PC(T)		Q:C0
	I:PA(T)		Q:C0

$PROD:U	s:esubt
	O:PU		Q:UBAR
	I:PC(T)		Q:CREF(T)	P:PREF(T)

$PROD:A(T)   s:esubdm
	O:PA(T)		Q:A0
	I:PM(T)		Q:M0	P:PREF(T)
	I:PD(T)		Q:D0	P:PREF(T)

$PROD:Y(T)$ETM	t:etrndx	s:esub	KL:1   
	O:PD(T)		Q:D0		P:PREF(T)
	O:PX(T)		Q:X0		P:PREF(T)
	I:PL(T)		Q:L0	KL:	P:PREF(T)
	I:RK(T)		Q:K0	KL:	P:PREF(T)
	I:PE(T)		Q:E0		P:PREF(T)

$PROD:Y(T)$GREEN  t:etrndx	s:1     KE:esub
	O:PD(T)		Q:D0		P:PREF(T)
	O:PX(T)		Q:X0		P:PREF(T)
	I:PL(T)		Q:L0		P:PREF(T)
	I:RK(T)		Q:K0	KE:	P:PREF(T)
	I:PE(T)		Q:E0	KE:	P:PREF(T)

$PROD:X(T)  
	O:PFX(T)$BOPCON	Q:X0		
	O:PVFX$CAPFLO	Q:(PREF(T)*X0)	
	I:PX(T)		Q:X0

$PROD:YX(T)$KX(T)	s:0
	O:PD(T)		Q:D0
	O:PX(T)		Q:X0
	I:PL(T)		Q:L0
	I:RKX(T)	Q:(K0-MU*KSTOCK)
	I:PA(T)		Q:(MU*KSTOCK)
	I:PE(T)		Q:E0

$PROD:BACKSTOP(T)$CARBLIM(T)
	O:PE(T)		Q:E0
	O:PBS(T+1)	Q:(E0*(1+BSGROW))
	I:PBS(T)	Q:E0
	I:PA(T)		Q:(BSCOST*E0)

$PROD:RD(T)$TRD(T)
	O:PBS(T)	Q:RDIDEA
	I:PA(T)		Q:(RDCOST*RDIDEA)
	I:P_RD		Q:RDIDEA

$PROD:K(T)
	O:PK(T+1)	Q:((1-DEPR)*KSTOCK)	
	O:RK(T)		Q:(RK0*KSTOCK)
	O:PKA(T)	Q:(PKA0*KSTOCK)
	O:PT$TLAST(T)	Q:((1-DEPR)*KSTOCK)	
	I:PA(T)		Q:(MU*KSTOCK)
	I:PK(T)		Q:KSTOCK

$PROD:J(T)	s:0	ADJ:1
	O:PK(T+1)	Q:J0
	O:PT$TLAST(T)	Q:J0
	I:PA(T)		Q:J0
	I:PKA(T)	Q:(J0*PHI*(DEPR+GR)/2)	ADJ: P:PREF(T)
	I:PA(T)		Q:(J0*PHI*(DEPR+GR)/2)	ADJ: P:PREF(T)

$PROD:ME(T)
	O:PE(T)			Q:E0
	I:PCARB(T)$CARBLIM(T)	Q:E0	
	I:PVFX$CAPFLO		Q:(PR_E*PREF(T)*E0)
	I:PFX(T)$BOPCON		Q:(PR_E*E0)

$DEMAND:WORKER(T)$(1-BETA)
	E:PL(T)		Q:((1-BETA)*L0*QREF(T))
	E:PL(T)$UNEMP	Q:(-(1-BETA)*L0*QREF(T))	R:UR(T)
	E:RK(T)		Q:((1-BETA)*K0*QREF(T))
	E:PCARB(T)	Q:((1-BETA)*CARBLIM(T))
	D:PC(T)		Q:((1-BETA)*(L0+K0)*QREF(T))

$DEMAND:RA  
	D:PU		Q:UBAR		
	E:P_RD		Q:RDIDEA
	E:PCARB(T)	Q:(BETA*CARBLIM(T))
	E:PL(T)		Q:(BETA*L0*QREF(T)) 
	E:RK(T)		Q:((BETA-1)*K0*QREF(T)) 
	E:PL(T)$UNEMP	Q:(-BETA*L0*QREF(T))		R:UR(T)
	E:PK(TFIRST)	Q:((1-XKSHR)*KSTOCK)
	E:RKX(T)	Q:KX(T)
	E:PT		Q:KXT
	E:PKA(T)	Q:(KX(T)*PKA0/RK0)
	E:PT		Q:(-(J0+(1-DEPR)*KSTOCK))	R:TC

$CONSTRAINT:UR(T)$UNEMP
	PL(T) * (PA(T-1) + 1$TFIRST(T)) =G= PA(T) * 
	 ( (1-DELTA) * PL(T-1) + 1$TFIRST(T) );

$CONSTRAINT:TC
  (   SUM(T$TLAST(T+1), - PK.L(T+1) * PC.L(T) 
		    + PT      * PC.L(T+1)  ) 
  )$(TCOPT EQ 1) +
  (   SUM(T$TLAST(T+1), J(T+1) * (Y(T  )+X(T  )$XKSHR) -
		    J(T)   * (Y(T+1)+X(T+1)$XKSHR) )
  )$(TCOPT EQ 2) +
  (   SUM(T$TLAST(T+1), J(T+1)/J(T) 
		-  (Y(T+1)+X(T+1)$XKSHR) / (Y(T  )+X(T  )$XKSHR) ) 
  )$(TCOPT EQ 3) =E= 0;

$OFFTEXT
$SYSINCLUDE mpsgeset HAYASHI

*========================================================================
*	Setting the level values for activities and prices
*========================================================================

*	Activities

YX.L(T)	= XKSHR * (1-DEPR)**(ORD(T)-1);
Y.L(T)	= QREF(T) - YX.L(T);
X.L(T)	= QREF(T);
M.L(T)  = QREF(T);
A.L(T)  = QREF(T);
K.L(T)	= QREF(T) - YX.L(T);
J.L(T)	= QREF(T);
C.L(T)	= QREF(T);
ME.L(T)	= QREF(T);
U.L	= 1;
TC.L	= SUM(TLAST,QREF(TLAST));

*	Prices

PA.L(T)	= PREF(T);
PKA.L(T)= PREF(T)$PHI;
PE.L(T)	= PREF(T);
PVFX.L  = 1;
PD.L(T) = PREF(T);
PM.L(T) = PREF(T);
PX.L(T) = PREF(T);
PFX.L(T) = PREF(T);
PC.L(T)	= PREF(T);
PK.L(T)	= PREF(T)*PK0;
RK.L(T)	= PREF(T);
RKX.L(T) = PREF(T);
PL.L(T)	= PREF(T);	
PT.L	= SUM(TLAST,PK.L(TLAST)/(1+R));
RA.L	= UBAR;

BACKSTOP.L(T) = 0;
RD.L(T) = 0;
P_RD.L = 0;
PBS.L(T) = 0;

*========================================================================
*	Solving the models: MPSGE and MCP-Ramsey
*========================================================================

DISPLAY A0, M0, D0, PA.L, PM.L, PD.L;
parameter chka;
chka(t,"pa*a") = pa.l(t)*a0;
chka(t,"pm*m") = pm.l(t)*m0;
chka(t,"pd*m") = pd.l(t)*d0;
chka(t,"total") = pa.l(t)*a0 - pd.l(t)*d0 - pm.l(t)*m0;
display chka;

RA.FX = RA.L;

RDIDEA = 0;

TCOPT = 1;
* [testing repository: commented out, a check of the benchmark or a solution]
* HAYASHI.ITERLIM=0;
* $INCLUDE HAYASHI.GEN
* SOLVE  HAYASHI USING MCP;

RDCOST = 1;
RDIDEA = E0*BSINIT;
TRD(T) = YES$(YEAR(T) LE 2015);
CARBLIM("2000") = E0 / (1+GR)**7;
LOOP(T$(YEAR(T) GE 2000),
	CARBLIM(T+1) = CARBLIM(T) * 0.99;
);
TRD(T)$(NOT CARBLIM(T)) = NO;


TC.LO = 0;
TC.UP = +INF;
TCOPT = 1;
* [testing repository: commented out, a solver limit]
* HAYASHI.ITERLIM=5000;
$INCLUDE HAYASHI.GEN
SOLVE  HAYASHI USING MCP;
instance_ = instance_ + 1; abort.noError$(instance_ = %step%) 'instance %step% solved';


TCOPT = 2;
$INCLUDE HAYASHI.GEN
SOLVE  HAYASHI USING MCP;
instance_ = instance_ + 1; abort.noError$(instance_ = %step%) 'instance %step% solved';

*========================================================================
*	Graphics
*========================================================================

PARAMETER	QUANT	Quantitative results
		GRATE	Growth rates
		PRICE	Price effects;

PARAMETER	I(T)	Gross investment
		GDP(T)	Gross domestic product
		TRDBAL	Trade balance (X-M in present value)
		CURACT	Current account (X-B-F in present value)
		PNORM	Numeraire price index;

PNORM = SUM(TFIRST, PFX.L(TFIRST))$BOPCON + PVFX.L$CAPFLO;

TRDBAL(T) = ( X0*X.L(T) - PR_E*E0*ME.L(T) - M0*M.L(T) )
	* ( (PVFX.L*PREF(T))$CAPFLO + PFX.L(T)$BOPCON )	/ PC.L(T);

TRDBAL("TOTAL") = SUM(T, TRDBAL(T)*PC.L(T));
DISPLAY TRDBAL;

CURACT(T) = SUM(TT$(YEAR(TT) LT YEAR(T)), TRDBAL(TT)*PC.L(TT))/PC.L(T) * R + TRDBAL(T);

I(T) = (J.L(T)*J0*(PK.L(T+1)+PT.L$TLAST(T)) 
	  -  PKA.L(T)*PKA0*KSTOCK*K.L(T)) / PA.L(T);

GDP(T)	=  ((1-UR.L(T))*PL.L(T)*L0*QREF(T) 
                + RK.L(T)*K.L(T)*K0 
		+ RKX.L(T)*KX(T)
		+ PCARB.L(T)*CARBLIM(T)
		+ (RD.L(T)*P_RD.L*RDIDEA)$TRD(T))/PC.L(T);

GRATE(T,"G_C") = 100 * (C.L(T+1)/C.L(T)-1);
GRATE(T,"G_E") = 100 * ( (ME.L(T+1)+BACKSTOP.L(T+1)$CARBLIM(T+1)) /
			(ME.L(T)   +BACKSTOP.L(T)$CARBLIM(T)) - 1);
GRATE(T,"G_K") = 100 * ( (K.L(T+1)+KX(T+1)/(RK0*KSTOCK)) / 
			 (K.L(T)  +KX(T  )/(RK0*KSTOCK)) - 1);
GRATE(T,"G_Y") = 100 * ( (Y.L(T+1)+YX.L(T+1))/(Y.L(T)+YX.L(T)) - 1);
GRATE(T,"G_J")$J.L(T) = 100 * ( J.L(T+1)/J.L(T) - 1);

GRATE(TLAST,"G_C") = 0;
GRATE(TLAST,"G_E") = 100 * GR;
GRATE(TLAST,"G_K") = 100 * GR;
GRATE(TLAST,"G_Y") = 100 * GR;
GRATE(TLAST,"G_J") = 100 * GR;

QUANT(T,"E")	= 100*( (ME.L(T)+BACKSTOP.L(T)$CARBLIM(T)) / QREF(T)-1);
QUANT(T,"B")    = 100 * TRDBAL(T) / GDP(T);
QUANT(T,"A")    = 100 * CURACT(T) / GDP(T);
QUANT(T,"GDP")	= 100 * (GDP(T) / (QREF(T)*(C0+I0)) - 1);
QUANT(T,"UR")$UNEMP = 100*UR.L(T);
QUANT(T,"C")	= 100*(C.L(T)/QREF(T)-1);
QUANT(T,"C_w")$(1-beta)	= 100*(WORKER.L(T)/((1-BETA)*(L0+K0)*QREF(T)*PC.L(T))-1);
QUANT(T,"C_o")$(1-beta)	= 100*((C0*C.L(T)-WORKER.L(T)/PC.L(T))/(QREF(T)*(C0-(1-BETA)*(L0+K0)))-1);
QUANT(T,"Y")	= 100*((Y.L(T)+YX.L(T))/QREF(T)-1);
QUANT(T,"K")	= 100*((K.L(T)+KX(T)/(RK0*KSTOCK))/QREF(T)-1);
QUANT(T,"J")	= 100*(J.L(T)/QREF(T)-1);
QUANT(T,"RD")	= 100*RD.L(T);
QUANT(T,"BS")   = 100*BACKSTOP.L(T)/QREF(T);

PRICE(T,"PCARB") = (PCARB.L(T)/PC.L(T))$CARBLIM(T);
PRICE(T,"R")$PC.L(T+1)  = 100*(PC.L(T)/PC.L(T+1)-1);
PRICE(T,"PX")$D0 = 100 * (PX.L(T)/PD.L(T) - 1);
PRICE(T,"PL")   = 100*(PL.L(T)/PC.L(T)-1);
PRICE(T,"PE")   = 100*(PE.L(T)/PC.L(T)-1);
PRICE(T,"PBS")  = 100*PBS.L(T)/PE.L(T);
PRICE(T,"RK")   = 100*(RK.L(T)/PC.L(T)-1);
PRICE(T,"VK")   = 100* (
	( KSTOCK*K.L(T)*PK.L(T) + SUM(TT$(YEAR(TT) GE YEAR(T)), 
   RKX.L(TT)*KX(TT) + PKA.L(TT)*KX(T)*PKA0/RK0 )$XKSHR + (PT.L*KXT)$XKSHR )
	   / (KSTOCK*QREF(T)*PK0*PC.L(T)) - 1);
PRICE(T,"RKX")$KX(T)   = 100*(RKX.L(T)/PC.L(T)-1);

FILE KREP / %SC%.REP/; PUT KREP;
$SETGLOBAL PREFIX '"%SC%."'

$IF SETGLOBAL BATCH $EXIT
$SETGLOBAL GP_XL TL
