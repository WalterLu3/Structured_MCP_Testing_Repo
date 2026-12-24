*! title: Dynamic electricity model with knowledge spillovers in wind power (Rasmussen)
*! source: MCPLIB, spill1
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of spill1.gms to spill5.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Tobias N. Rasmussen, MobiDK Project (the message quoted below).
* MCPLIB's spill1 to spill5 differ only in ASCALE (1 to 5), the scaling factor in knowledge
* accumulation; they are the instances, with ASCALE = run.
* Solver limits and option files are commented out.
* Email address, telephone and fax numbers in the quoted message are removed.
* Instances, selected with --run (default 1):
*   run=1  ASCALE = 1 (spill1)
*   run=2  ASCALE = 2 (spill2)
*   run=3  ASCALE = 3 (spill3)
*   run=4  ASCALE = 4 (spill4)
*   run=5  ASCALE = 5 (spill5)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>5) $abort --run must be between 1 and 5
$ontext
Attached is a template GAMS model I developed that has problems solving. The
model has increasing returns spillovers which are often a problem. However,
it is a dynamic model and the spillovers are become insignificant towards
the end of the model horizon - so I am fairly confident that a unique
solution exists. PATH starts having problems when ASCALE (set at the top of
the program) reaches a value of about 1. Below that value there it solves
quickly, but when ASCALE is 3 or more it does not solve at all.

Tobias N. Rasmussen, Ph.D. Student
MobiDK Project
Ministry of Business and Industry
Slotsholmsgade 10-12, DK-1216 Copenhagen K, Denmark
E-mail: [address removed]     Tel: [number removed]
Web: www.mobidk.dk    Fax: [number removed]
$offtext

*       Default values appear here:

* "Scaling factor in knowledge accumulation (0 = no accum)"	0
$SETGLOBAL ASCALE  %run%
* "Knowledge spillover in wind (0 = none)"			0
$SETGLOBAL SIGMA   0.05  
* "Stepping on toes effect(1 = none)"				1
$SETGLOBAL LAMDA   0.5  
* "Standing on shoulders effect (0 = none)"			0
$SETGLOBAL PHI     -0.5  
* "Depreciation rate for knowledge"				0.07
$SETGLOBAL DEPRA   0	   
* "Optimal emission reduction profile" 	YES
$SETGLOBAL OPTRED  NO   

$SETGLOBAL HORIZON 2030

SET	
  HORI	      Horizon				/1999*%HORIZON%/,					       	 
  TP	      Time periods in the model		/2000*%HORIZON%/,					       	 
  TP_RED(TP)  Emisssion reduction periods	/2000*2010/,					       	 
  TP_NEW(TP)  Periods with reduced emissions	/2011*%HORIZON%/,					       	 
  TPLOT(HORI) Periods to be dumped for plots	/1999*%HORIZON%/,
  TL(*)       Time periods to be labeled	/2000,2010,2020,2030/,
  TPL	      TP leaded one period		      
  TFIRST(TP)  First period, 
  TLAST(TP)   Last period;


TFIRST(TP) = YES$(ORD(TP) EQ 1);
TLAST(TP)  = YES$(ORD(TP) EQ CARD(TP));

ALIAS (TP,TPP);

SCALAR
  OPTRED     Flag for optimal emission reduction profile		/0/,
  ASCALE     Scaling factor in knowledge accumulation			/%ASCALE%/,
  SIGMA      Knowledge spillover in wind				/%SIGMA%/,
  LAMDA      Stepping on toes effect					/%LAMDA%/,
  PHI	     Standing on shoulders effect				/%PHI%/,
  DEPRA	     Depreciation rate for knowledge				/%DEPRA%/,
  LIMCAP     Target emissions reduction relative to 1999		/0.2/,
  G0	     Steady state growth rate					/0.02/,
  R0	     Steady state interest rate					/0.05/,
  DEPRK	     Depreciation rate for ordinary non-windmill capital	/0.07/,
  DEPRW	     Depreciation rate for windmill capital			/0.07/,
  ALPHA	     Capital value share in R&D					/0.5/,
  ESHARE     Energy value share Y					/0.05/,
  WINDCOST   Initial cost disadvantage of wind relative to coal		/0.5/,
  WINDSHR    Initial share of windmill electricity			/0.1/,
  WKXSHR     Initial export share of windmill capital			/0.5/;

$IF %OPTRED% == "YES"		OPTRED	= 1;

PARAMETER	
  PREF	     Reference prices
  QREF	     Reference quantities
  DREF	     Reference depreciation profile
  EMIS	     Emissions profile (1999=100)
  REDCAP     Emissions limit for reduction period
  CO2CAP     Target emissions cap;
 
PREF(TP)     = (1/(1+R0))**(ORD(TP)-1);
QREF(TP)     = (1+G0)**(ORD(TP)-1);
DREF(TP)     = (1-DEPRA)**(ORD(TP)-1);
EMIS(TP)     = 1/(1+G0);
EMIS(TP_RED) = (1-ORD(TP_RED)*LIMCAP/CARD(TP_RED))/(1+G0);
EMIS(TP_NEW) = (1-LIMCAP)/(1+G0);

*============================================================================
*       Calibration
*============================================================================

SCALAR
  Y0	  Initial output to domestic market
  YL0	  Initial labor in output
  YK0	  Initial ordinary capital in output
  C0	  Initial coal electricity production
  CIMP0	  Initial coal imports
  YX0	  Initial Y exports   
  WE0	  Initial wind electricity
  WSUB0   Initial subsidy to wind electricity 
  WIND0	  Initial windmill capital production
  WEXPSHR Initial windmill capital export share
  WINDX0  Initial windmill capital exports 
  WINDL0  Initial labor in windmill capital production 
  WINDK0  Initial ordinary capital in windmill capital production
  E0      Initial electricity input in Y
  IT0	  Initial total investment
  I0	  Initial ordinary capital investment
  WI0	  Initial windmill capital investment
  CONS0	  Initial consumption
  KS0	  Initial ordinary capital stock
  WKS0	  Initial domestic windmill capital stock
  L0	  Initial total labor earnings
  K0	  Initial ordinary capital earnings
  WK0	  Initial windmill capital earnings 
  UBAR    Initial utility;

*       Read output, investment and electricity levels:
Y0	= 100;
IT0	= 20;
E0	= ESHARE*Y0;

*       Define wind and coal electricity output:
WE0	= WINDSHR*ESHARE*Y0;
C0	= E0-WE0;

*       Cost disadvantage of wind electricity determines subsidy and factor earnings:
WSUB0	= WINDCOST*WE0;
WK0	= (1+WINDCOST)*WE0;

*	Steady state conditions for windmill capital:

*		Return to domestic windmill capital stock covers interst plus depreciation
WKS0		= WK0 / (R0 + DEPRW);

*		Investment covers growth plus deprecition
WI0		= (G0 + DEPRW) * WKS0;

*	Determine ordinary capital investment:
I0	= IT0 - WI0;

*	Steady state conditions for ordinary capital:

*		Ordinary capital investment covers growth plus deprecition
KS0		= I0/(G0 + DEPRK);

*		Rental value of ordinary capital stock covers interst plus depreciation
K0		= (R0 + DEPRK) * KS0;

*	Trade levels:
WEXPSHR = 1;
WINDX0	= WEXPSHR*WI0;
CIMP0	= C0 - WSUB0;
YX0	= CIMP0 - WINDX0;

*	Windmill capital production:

*		Production level covers investment plus next period exports
WIND0	= WI0+WINDX0;

*		Determine input levels
WINDK0	= ALPHA * WIND0;
WINDL0	= (1-ALPHA) * WIND0;

*	Consumption equals output less investment:
CONS0	= Y0 - I0;

*       Present value of consumption over the model horizon:
UBAR    = CONS0*SUM(TP,QREF(TP)*PREF(TP));

*       Base year factor earnings:
YK0	= K0 - WINDK0;
YL0     = Y0 + YX0 - E0 - YK0;
L0      = YL0 + WINDL0;

PARAMETER
  SAM	   Initial SAM;

SET
  ACTIVITY Activities	/Y, C, WK, I, W, CONS/,
  MARKET   Markets	/PY, PFX, PE, WSUB, PI, PL, RK, RWK/;

SAM("PY","Y")		=  Y0;
SAM("PY","I")		= -I0;
SAM("PY","CONS")	= -CONS0;
SAM("PFX","Y")		=  YX0;
SAM("PFX","C")		= -CIMP0;
SAM("PE","Y")		= -E0;
SAM("PE","C")		=  C0;
SAM("PE","WK")		=  WE0;
SAM("WSUB","C")		= -WSUB0;
SAM("WSUB","WK")	=  WSUB0;
SAM("PI","I")		=  I0;
SAM("PFX","W")		=  WINDX0;
SAM("PI","W")		=  WI0;
SAM("PI","CONS")	= -IT0;
SAM("PL","Y")		= -YL0;
SAM("PL","W")		= -WINDL0;
SAM("PL","CONS")	=  L0;
SAM("RK","Y")		= -YK0;
SAM("RK","W")		= -WINDK0;
SAM("RK","CONS")	=  K0;
SAM("RWK","WK")		= -WK0;
SAM("RWK","CONS")	=  WK0;

SAM("ROW",ACTIVITY)  =  SUM(MARKET, SAM(MARKET,ACTIVITY));
SAM(MARKET,"COL")    =  SUM(ACTIVITY, SAM(MARKET,ACTIVITY));

DISPLAY SAM, KS0, WKS0, UBAR;

*========================================================================
*	Model
*========================================================================

$ONTEXT

$MODEL:RANDD

$SECTORS:
        U            ! Intertemporal utility 
	Y(TP)	     ! Consumtion good
	YEXP(TP)     ! Y exports
	COAL(TP)     ! Fossil-fuel electricity from coal import
	K(TP)	     ! Ordinary non-windmill capital 
	I(TP)	     ! Investment in ordinary non-windmill capital
	WK(TP)       ! Domestic windmill capital 
	WIND(TP)     ! Windmill capital production
	WINDIN(TP)   ! Inputs in windmill capital production
	WINDOUT(TP)  ! Windmill capital output
	WKLEAD(TP)$(NOT TLAST(TP)) ! Accounting for next period windmill capital 
	CO2(TP_RED)$OPTRED	   ! Reduction period CO2 emissions

$COMMODITIES:
        PU           ! Price of utility
	PFX	     ! Price of foreign exchange
	PY(TP)	     ! Price of consumtion good
	PEXP(TP)     ! Price of exports
	PE(TP)       ! Price of electricity
	PCO2(TP)     ! Price of carbon permits
	PL(TP)	     ! Wage rate
	RK(TP)	     ! Rental price on physical capital
	PK(TP)	     ! Purchase price of ordinary non-windmill capital
	PKT	     ! Price of ordinary non-windmill capital
	PWKT	     ! Price of post-terminal wind electricity capital
	PWINDOUT(TP) ! Price of windmill capital output composite
	PWINDIN(TP)  ! Price of windmill capital inputs
	PWK(TP)	     ! Purchase price of wind electricity capital
	PWK_(TP)$(NOT TFIRST(TP))   ! Purchase price of next period wind electricity capital
	PCO2RED$OPTRED		    ! Price of carbon endowment for reduction period 

$CONSUMER:
	RA	     ! Representative agent

$AUXILIARY:
	WKT	     ! Terminal stock of windmill capital
	KT	     ! Terminal stock of ordinary non-windmill capital
	ASTOCK(TP)   ! Knowledge stock
	EEQ(TP)	     ! External economy adjustment of windmill capital quantity  
	EEP(TP)	     ! External economy adjustment of windmill capital price  

*======================================================================
*	Final good production

$PROD:Y(TP)       t:2	s:0.3	
	O:PY(TP)	Q:Y0						     
	O:PEXP(TP)	Q:YX0						     
	I:PL(TP)	Q:YL0
	I:RK(TP)	Q:YK0	
	I:PE(TP)	Q:E0	

*======================================================================
*	Trade:

*		Import of coal for electricity production

$PROD:COAL(TP)
	O:PE(TP)	Q:C0	A:RA	T:(WSUB0/C0) P:(1-WSUB0/C0)
	I:PFX		Q:(PREF(TP)*CIMP0)	
	I:PCO2(TP)	Q:CIMP0		

*		Export of final good

$PROD:YEXP(TP)
	O:PFX		Q:(PREF(TP)*YX0)
	I:PEXP(TP)	Q:YX0

*======================================================================
*	Windmill capital: export and backstop technology for electricity

*		One unit of windmill capital produces X units of electricity each period
$PROD:WK(TP)
	O:PE(TP)	 Q:(WKS0*(R0+DEPRW)/(1+WINDCOST)) A:RA  T:(-WSUB0*(1+WINDCOST)/(WKS0*(R0+DEPRW)))
	O:PWK(TP+1)	 Q:(WKS0*(1-DEPRW))	
	O:PWKT$TLAST(TP) Q:(WKS0*(1-DEPRW))	
	I:PWK(TP)	 Q:WKS0

*		Accounting for next period windmill capital
$PROD:WKLEAD(TP)$(NOT TLAST(TP))
	O:PWK(TP+1)	 Q:WI0
	I:PWK_(TP+1)	 Q:WI0

*		Windmill production outputs for export or next period domestic windmill capital
$PROD:WINDOUT(TP) t:4 kap:0
	O:PFX		 Q:(WINDX0*PREF(TP))		     	
	O:PWK_(TP+1)	 Q:WI0			kap:
	O:PWKT$TLAST(TP) Q:WI0			kap: 
	I:PWINDOUT(TP)	 Q:(WI0+WINDX0)

*		Windmill production: Learning-by-doing spillovers reduce production costs over time
$PROD:WIND(TP)   
	O:PWINDOUT(TP)	 Q:(WI0+WINDX0)			A:RA  N:EEP(TP)  M:(-1) 
	I:PWINDIN(TP)	 Q:(WI0+WINDX0)

*		Windmill production inputs

$PROD:WINDIN(TP) s:1
	O:PWINDIN(TP)	Q:(WI0+WINDX0)	
	I:PL(TP)	Q:WINDL0
	I:RK(TP)	Q:WINDK0

*======================================================================
*	Ordinary capital

$PROD:K(TP)
	O:RK(TP)	Q:(KS0*(R0+DEPRK))
	O:PK(TP+1)	Q:(KS0*(1-DEPRK))
	O:PKT$TLAST(TP)	Q:(KS0*(1-DEPRK))
	I:PK(TP)	Q:KS0

$PROD:I(TP)
	O:PK(TP+1)	Q:I0
	O:PKT$TLAST(TP)	Q:I0
	I:PY(TP)	Q:I0

*======================================================================
*	Representative agent

$PROD:U s:0.5
        O:PU            Q:UBAR
        I:PY(TP)        Q:(CONS0*QREF(TP))	P:PREF(TP)

$PROD:CO2(TP_RED)$OPTRED 
        O:PCO2(TP_RED)	Q:CIMP0
        I:PCO2RED	Q:CIMP0	

$DEMAND:RA s:0.5
	D:PU			Q:UBAR
	E:PL(TP)		Q:(L0*QREF(TP))
	E:PCO2(TP)		Q:CO2CAP(TP)
	E:PCO2RED$OPTRED	Q:REDCAP
	E:PWINDOUT(TP)		Q:1			R:EEQ(TP)
	E:PKT			Q:(-1)			R:KT
	E:PWKT			Q:(-1)			R:WKT
	E:PK(TP)$TFIRST(TP)	Q:KS0
	E:PWK(TP)$TFIRST(TP)	Q:WKS0

*======================================================================
*	Report variables

$REPORT:
	V:EYL(TP)	I:PE(TP)	PROD:Y(TP)
	V:ECL(TP)	O:PE(TP)	PROD:COAL(TP)
	V:CO2L(TP)	I:PCO2(TP)	PROD:COAL(TP)
	V:EWL(TP)	O:PE(TP)	PROD:WK(TP)
	V:WKL(TP)	I:PWK(TP)	PROD:WK(TP)
	V:WINPL(TP)	I:PWINDIN(TP)	PROD:WIND(TP)
	V:WINDEXPL(TP)	O:PFX		PROD:WIND(TP)
	V:WINDINPL(TP)	I:PWINDIN(TP) 	PROD:WIND(TP)

*======================================================================
*	Constraints:

*		Terminal ordinary capital stock

$CONSTRAINT:KT
	SUM(TP$TLAST(TP+1), I(TP+1)/I(TP) - Y(TP+1)/Y(TP)) =E= 0;

*		Terminal windmill capital stock

$CONSTRAINT:WKT
	SUM(TP$TLAST(TP+1), WIND(TP+1)/(WIND(TP) + 1E-10) - Y(TP+1)/Y(TP)) =E= 0;

*		Knowledge stock

$CONSTRAINT:ASTOCK(TP)
	ASTOCK(TP) =E= 1$TFIRST(TP)
		     + (1-DEPRA)*ASTOCK(TP-1)$(NOT TFIRST(TP)) 
		     + ASCALE*(((WIND(TP-1)*(WI0+WINDX0))**LAMDA) 
		             *(1+(((1-DEPRA)*ASTOCK(TP-1))**PHI)$(NOT TFIRST(TP))));
*	ASTOCK(TP) =E= 1$TFIRST(TP)
*		     + (1-DEPRA)*ASTOCK(TP-1)$(NOT TFIRST(TP)) 
*		     + ASCALE*(WIND(TP-1)*(WI0+WINDX0))**LAMDA * ((1-DEPRA)*ASTOCK(TP-1))**PHI;

*		External economies

$CONSTRAINT:EEQ(TP)
	EEQ(TP) =E= (ASTOCK(TP)**SIGMA -1) * WIND(TP)*(WI0+WINDX0);

$CONSTRAINT:EEP(TP)
	EEP(TP)=E= (ASTOCK(TP)**SIGMA -1);

*========================================================================
*	End MPSGE model
*========================================================================

$OFFTEXT
$SYSINCLUDE mpsgeset RANDD

*========================================================================
*       Set level values for activities and prices in steady state equilibrium:

*		No spillovers and constant knowledge level

ASCALE		= 0;
DEPRA		= 0;
EEQ.L(TP)	= 0;
EEP.L(TP)	= 0;

*		Activities

Y.L(TP)			= QREF(TP);
YEXP.L(TP)		= QREF(TP);
COAL.L(TP)		= QREF(TP);
CO2.L(TP_RED)$OPTRED	= QREF(TP_RED);
K.L(TP)			= QREF(TP);
I.L(TP)			= QREF(TP);
KT.L			= KS0*SUM(TP$TLAST(TP),QREF(TP)*(1+G0));
WK.L(TP)		= QREF(TP);
WKLEAD.L(TP)$(NOT TLAST(TP))	= QREF(TP);
WINDOUT.L(TP)		= QREF(TP);
WIND.L(TP)		= QREF(TP);
WINDIN.L(TP)		= QREF(TP);
WKT.L			= WKS0*SUM(TP$TLAST(TP),QREF(TP)*(1+G0));
ASTOCK.L(TP)		= 1;
U.L			= 1;

*		Prices

PFX.L		= 1;
PU.L		= 1;
PY.L(TP)	= PREF(TP);
PEXP.L(TP)	= PREF(TP);
PE.L(TP)	= PREF(TP);
PL.L(TP)	= PREF(TP);
RK.L(TP)	= PREF(TP);
PK.L(TP)	= PREF(TP)*(1+R0);
PWINDOUT.L(TP)  = PREF(TP);
PWINDIN.L(TP)   = PREF(TP);
PKT.L		= SUM(TP$TLAST(TP),PREF(TP));
PWKT.L		= SUM(TP$TLAST(TP),PREF(TP));
PWK.L(TP)	= PREF(TP)*(1+R0);
PWK_.L(TP)$(NOT TFIRST(TP))	= PREF(TP)*(1+R0);

*		Non-binding emissions constraint

REDCAP$OPTRED		= SUM(TP_RED,QREF(TP_RED)*2*CIMP0/(1+G0));
CO2CAP(TP_NEW)$OPTRED	= 2*QREF(TP_NEW)*CIMP0/(1+G0);
CO2CAP(TP)$(NOT OPTRED) = 2*QREF(TP)*CIMP0/(1+G0);
PCO2.L(TP)		= 0;
PCO2RED.L$OPTRED	= 0;

*		Non-binding emissions constraint

* TSM: Fix lower bounds (problems with ASTOCK derivatives when WIND=0)
WIND.LO(TP) = 1e-6;
*========================================================================
*       Scenario Steady State

* RANDD.ITERLIM = 0;
* $INCLUDE RANDD.GEN
* SOLVE RANDD USING MCP;
*$ontext
$IF %BMCHECK% == "YES"	$EXIT
*======================================================================
*	Engage spillovers and knowledge growth

ASCALE	= %ASCALE%;
DEPRA	= %DEPRA%;
SIGMA	= %SIGMA%;
LAMDA	= %LAMDA%;
PHI	= %PHI%;	

*======================================================================
*	Scenario BAU: Only spillovers and knowledge growth

*	Solve scenario:
$ONTEXT
*RANDD.OPTFILE=1;
* [testing repository: commented out, a solver limit]
* RANDD.ITERLIM = 10000;
$INCLUDE RANDD.GEN
SOLVE RANDD USING MCP;
$OFFTEXT
*======================================================================
*	Scenario Emissions Cap: Emissions constraint and no wind subsidies

*	Scenario definition: Emissions constraint and no wind subsidies

REDCAP$OPTRED		= SUM(TP_RED,EMIS(TP_RED)*CIMP0);
CO2CAP(TP_NEW)$OPTRED	= EMIS(TP_NEW)*CIMP0;
CO2CAP(TP)$(NOT OPTRED)	= EMIS(TP)*CIMP0;
WSUB0			= 0;

*	Solve scenario:

*RANDD.OPTFILE=1;
* [testing repository: commented out, a solver limit]
* RANDD.ITERLIM = 100000;
$INCLUDE RANDD.GEN
SOLVE RANDD USING MCP;
*========================================================================
*       Reporting:

PARAMETER       
  SOL1	   Plot 1,
  SOL2	   Plot 2,
  SOL3	   Plot 3,

  WELFARE  Welfare index (pct Hicksian EV),
  QY	   Y output index,
  QE	   Total electricity demand,
  QCOAL	   Coal electricity output,
  QCO2	   CO2 emissions by period,
  QCO2RED  Total CO2 emissions in reduction periods,
  QCO2CAP  Total CO2 emissions after reduction periods,
  QCO2TOT  Total CO2 emissions in all periods,
  QEW	   Wind electricity output,
  QEWNEW   Wind electricity output from new windmill capital,
  QADOT	   Knowledge production,
  QWINDIN  Total inputs to windmill capital production
 
  PCO2L    Price of carbon permits,
  PYL	   Price of Y,
  PFXL	   Price of foreign currency,
  PEL      Price of electricity,
  PWKL	   Purchase price of windmill capital,
  PWINDINL Price windmill capital production inputs,
	   
  ASTOCKL  Stock of knowledge capital,
  WSTOCKL  Stock of windmill capital,
  KSTOCKL  Stock of ordinary non-windmill capital,
  EEQL     Increase in windmill capital due to knowledge spillover,
  EEPL	   Implied "subsidy" to windmill capital production due to knowledge spillover,
	   
  WTAX	   Tax on coal electricity,
  WTAXRATE Tax rate on coal electricity,
  WSUB     Subsidy to wind electricity,
  WSUBRATE Subsidy rate to wind electricity,
  EECHK    Check that EEP exhausts EEQ,
  PWCHK    Unit profit in windmill capital production;

*	Aggregate results
 
WELFARE		= 100*(U.L-1);

*       Result profiles
 
QY("1999")      = 1/(1+G0);
QY(TP)          = Y.L(TP);
QE("1999")      = E0/(1+G0);
QE(TP)          = EYL.L(TP);
QEW("1999")     = WE0/(1+G0);
QEW(TP)         = EWL.L(TP);
QEWNEW("1999")  = ((R0+DEPRW)/(1+WINDCOST))*WI0/(1+G0);
QEWNEW("2000")  = ((R0+DEPRW)/(1+WINDCOST))*WI0;
QEWNEW(TP+1)    = ((R0+DEPRW)/(1+WINDCOST))*(WKLEAD.L(TP)*WI0 + EEQ.L(TP));
QCOAL("1999")   = C0/(1+G0);
QCOAL(TP)       = COAL.L(TP)*C0;
QCO2("1999")    = CIMP0/(1+G0);
QCO2(TP)        = CO2L.L(TP);
QCO2RED         = 1E-6 + (SUM(TP_RED,EMIS(TP_RED)*CIMP0))$OPTRED;
QCO2CAP         = SUM(TP,CO2CAP(TP));
QCO2TOT		= SUM(TP,CO2L.L(TP));
QWINDIN("1999") = (WINDL0+WINDK0)/(1+G0);
QWINDIN(TP)	= (WINDIN.L(TP)*(WINDL0+WINDK0));

PCO2L("1999")   = 1E-6;
PCO2L(TP)       = PCO2.L(TP)/(PU.L*PREF(TP));
PYL("1999")     = 1;
PYL(TP)         = PY.L(TP)/(PU.L*PREF(TP));
PFXL("1999")    = 1;
PFXL(TP)        = PFX.L/PU.L;
PEL("1999")     = 1;
PEL(TP)         = PE.L(TP)/(PU.L*PREF(TP));
PWKL("1999")    = 1+R0;
PWKL(TP)	= PWK.L(TP)/(PU.L*PREF(TP));

ASTOCKL("1999")	= 1;
ASTOCKL("2000")	= 1;
ASTOCKL(TP)	= ASTOCK.L(TP);
QADOT("1999")   = 1E-6;
QADOT("2000")   = ASTOCKL("2000") -1;
QADOT(TP+1)     = ASTOCKL(TP+1) - ASTOCKL(TP);

WSTOCKL("1999")	= WKS0/(1+G0);
*WSTOCKL("2000")	= WKS0;
*WSTOCKL(TP+1)	= WIND.L(TP)*WIND0 + WK.L(TP)*WKS0*(1-DEPRW);
WSTOCKL(TP)	= WK.L(TP)*WKS0;

KSTOCKL("1999")	= KS0/(1+G0);
*KSTOCKL("2000")	= KS0;
*KSTOCKL(TP+1)	= I.L(TP)*I0 + K.L(TP)*KS0*(1-DEPRK);
KSTOCKL(TP)	= K.L(TP)*KS0;
EEQL("1999")	= 1E-6;
EEQL(TP)	= EEQ.L(TP);
EEPL("1999")	= 1E-6;
EEPL(TP)	= EEP.L(TP);
WTAX("1999")    = WSUB0/(1+G0);
WTAX(TP)        = PE.L(TP)*COAL.L(TP)*C0*WSUB0/(C0*PREF(TP));
WTAXRATE("1999")= WTAX("1999")*(1+G0)/C0;
WTAXRATE(TP)    = WTAX(TP)/(COAL.L(TP)*C0);
WSUB("1999")    = (WKS0*(R0+DEPRW)*WSUB0/(WKS0*(R0+DEPRW)*(1+G0)));
WSUB(TP)        = PE.L(TP)*EWL.L(TP)*(WSUB0*(1+WINDCOST)/(PREF(TP)*WKS0*(R0+DEPRW)));
WSUBRATE("1999")= WSUB("1999")*(1+WINDCOST)*(1+G0)/(WKS0*(R0+DEPRW));
WSUBRATE(TP)    = WSUB(TP)/EWL.L(TP);
EECHK(TP)       = PWINDOUT.L(TP)*WIND.L(TP)*(WI0+WINDX0)*EEP.L(TP) - PWINDOUT.L(TP)*EEQ.L(TP);
PWCHK(TP)      =  PWINDOUT.L(TP)*(1+EEP.L(TP)) - PWINDIN.L(TP);

DISPLAY PCO2L, PEL, PWKL;
DISPLAY QE, QCOAL, QCO2, EMIS, QCO2RED, QCO2CAP, QCO2TOT, QEW, QEWNEW, QWINDIN; 
DISPLAY ASTOCKL, QADOT, EEQL, EEPL, WSTOCKL, KSTOCKL, WELFARE;
DISPLAY WTAX, WSUB, WTAXRATE, WSUBRATE; 
DISPLAY EECHK, PWCHK;

SOL1(HORI,"PCO2")	= PCO2L(HORI);
SOL1(HORI,"PY")		= PYL(HORI);
SOL1(HORI,"PFX")	= PFXL(HORI);
SOL1(HORI,"PE")		= PEL(HORI);
SOL1(HORI,"PWK")	= PWKL(HORI);
SOL1(HORI,"EEP")	= EEPL(HORI);

SOL2(HORI,"QE")		= QE(HORI);
SOL2(HORI,"QCOAL")	= QCOAL(HORI);
SOL2(HORI,"QWIND")	= 1.01*QEW(HORI);
SOL2(HORI,"QWINDNEW")	= QEWNEW(HORI);
SOL2(HORI,"QWINDIN")	= 0.99*QWINDIN(HORI);
SOL2(HORI,"QADOT")	= QADOT(HORI);

SOL3(HORI,"KSTOCK/50")  = KSTOCKL(HORI)/50;
SOL3(HORI,"ASTOCK/50")  = ASTOCKL(HORI)/50;
SOL3(HORI,"WSTOCK/10")  = WSTOCKL(HORI)/10;
SOL3(HORI,"EEQ*10")	= EEQL(HORI)*10;
SOL3(HORI,"EEP*10")	= EEPL(HORI)*10;

$SETGLOBAL gp_xl tl
$SETGLOBAL gp_term windows
$SETGLOBAL gp_size '0.95,1'	
$SETGLOBAL gp_key 'top right'	
*$LIBINCLUDE gnuplot sol1
*$LIBINCLUDE gnuplot sol2
*$LIBINCLUDE gnuplot sol3

*$SETGLOBAL LABELS TL
*$LIBINCLUDE PLOT SOL1
*$LIBINCLUDE PLOT SOL2
*$LIBINCLUDE PLOT SOL3
