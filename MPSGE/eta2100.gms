*! title: ETA-MACRO Energy Model for the USA - MPSGE Format
*! source: MCPLIB, eta2100
*! reference: Manne, ETA-MACRO (1977), the reference in the comments below; Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of eta2100.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Manne, ETA-MACRO (1977), the reference in the comments below.
* An older version of the GAMS Model Library model etamge (SEQ=144), with 23 periods to 2100;
* its data and formulation differ from etamge's, so it is kept under its own name.
* Solver limits and option files are commented out.
$TITLE ETA-MACRO  Energy Model for the USA - MPSGE Format (ETAMGE,SEQ=144)

*  THIS IS AN ENERGY macro ECONOMIC INTERACTION MODEL FOR THE UNITED
*  STATES DEVELOPED BY PROF A MANNE, STANFORD UNIVERSIRTY.
*
*  REFERENCE: MANNE A S, ETA-MACRO: A MODEL OF ENERGY-ECONOMY
*             INTERACTIONS, IN C J HITCH (EDS), MODELING
*             ENERGY-ECONOMY INTERACTIONS, RESOURCES FOR THE FUTURE,
*             WASHINGTON DC, 1977.
*------------------------------------------------------------------------
* THESE ARE NOTES ON CHANGING THE TIME HORIZON AND NUMBER OF YEARS PER PERIOD.

* YOU MUST FIRST ENTER THE SET T WHICH IS THE TIME PERIODS THAT WILL BE
* USED.  THE NUMBER OF YEARS BETWEEN ENTRIES IN T MUST BE THE VALUE NYPER.
* YOU MUST CHOOSE THE NUMBER OF YEARS PER PERIOD, NYPER, AND THIS MUST
* CORRESPOND TO THE SET T. YOU MUST CHANGE THE NUMBER OF YEARS PER PERIOD,
* NYPER, IN TWO PLACES. NYPER MUST BE GREATER THAN OR EQUAL TO 2.
*
* YOU MUST ALSO ENTER THE SET INITYRS WHICH CONTAINS THE YEARS FROM THE BASE
* YEAR TO THE YEAR BEFORE THE FIRST YEAR.
*
*  UNITS USED:
*
*  ELECTRIC ENERGY                10**12 KWH
*  NON-ELECTRIC ENERGY            10**15 BTU
*  PRICE OF ELECTRIC ENERGY     $/(10**3 KWH)
*  PRICE OF NON-ELECTRIC ENERGY $/(10**6 BTU)
*  GNP                              10**12 $
*------------------------------------------------------------------------

 SCALARS  NYPER  NUMBER OF YEARS PER PERIOD / 5 /;

 SETS     INITYRS   YEARS BEFORE FIRST YEAR / 1985*1989 /
          BSYR      BASE YEAR
          T         ACTUAL TIME PERIODS  / 1990, 1995, 2000, 2005, 2010,
                                           2015, 2020, 2025, 2030, 2035,
					   2040, 2045, 2050, 2055, 2060,
					   2065, 2070, 2075, 2080, 2085,
					   2090, 2095, 2100 /
          TFIRST(T) FIRST PERIOD
          TSECOND(T) SECOND PERIOD
          TLAST(T)  LAST PERIOD
          NYPSET    SET FROM 1 TO NYPER / 1*5 /;

 BSYR(INITYRS) = YES$(ORD(INITYRS) EQ 1);
 TFIRST(T) = YES$(ORD(T) EQ 1);
 TSECOND(T) = YES$(ORD(T) EQ 2);
 TLAST(T) = YES$(ORD(T) EQ CARD(T));


*------------------------------------------------------------------------
 SCALARS  SPDA   SPEED OF ADJUSTMENT              /  0.96 /
          KPVS   CAPITAL SHARE PARAMETER          /  0.28 /
          ELVS   ELECTRIC SHARE PARAMETER         /  0.35 /
          ESUB   ELASTICITY BETWEEN K-L AND E-N   /  0.45 /
          K0     INITIAL CAPITAL                  / 10.90 /
          E0     INITIAL ELECTRIC ENERGY          /  2.50 /
          N0     INITIAL NON-ELECTRIC ENERGY      / 50    /
          I0     INITIAL INVESTMENT               /  0.7  /
          C0     INITIAL CONSUMPTION              /  3.2  /
          PE0    INITIAL PRICE OF ELECTRIC ENERGY       / 50   /
          PN0    INITIAL PRICE OF NON-ELECTRIC ENERGY   /  4.5 /
          PNREF  REFERENCE PRICE OF NON-ELECTRIC ENERGY /  3.0 /
          Y0     INITIAL OUTPUT
          HTRT0  INITIAL HEAT RATE
          THSND  ONE THOUSAND                         / 1000.0 /
          RHO    ESUB MINUS ONE DIVIDED BY ESUB
          ACONST CONSTANT FOR CAPITAL-LABOR INDEX
          BCONST CONSTANT FOR ELECTRIC-NON-ELECTRIC ENERGY INDEX
          NINIT  NUMBER OF YEARS BEFORE THE FIRST YEAR
          TOL    TOLERANCE FACTOR FOR LOWER BOUNDS      / 0.3 /;
*------------------------------------------------------------------------


 PARAMETERS      DFACTCURR(T)    CURRENT ANNUAL UTILITY DISCOUNT FACTOR
                 DFACT(T)        UTILITY DISCOUNT FACTOR
                 GROW(T)         POTENTIAL ANNUAL GNP GROWTH RATE
                 PEGROW(T)       CURRENT GROWTH OF ELECTRICTY PRICE
                 PELEC(T)        GROWTH OF ELECTRICTY PRICE
                 PNGROW(T)       CURRENT GROWTH OF NON-ELECTRICTY PRICE
                 PNELEC(T)       GROWTH OF NON-ELECTRICITY PRICE
                 L(T)            CURRENT LABOR FORCE (EFFICIENCY UNITS)
                 LN(T)           NEW LABOR FORCE
                 IPM(T)          INVESTMENT PERIOD MULTIPLIER
                 HTRT(T)         HEAT RATE
                 KNEW            NEW CAPITAL STOCK IN FIRST PERIOD;


*------------------------------------------------------------------------
* THE FOLLOWING INPUT FACTORS REFER, RESPECTIVELY, TO UTILITY DISCOUNTING
* (DFACTCURR), GROWTH OF ELECTRIC AND NONELECTRIC ENERGY COSTS (PELEC AND
* PNELEC), AND OF POTENTIAL GNP (GROW).

 DFACTCURR(T)  = 0.96;
 PEGROW(T)     = 0.01;
 PNGROW(T)     = 0.02;
 GROW(T)       = 0.03;
 HTRT0         = 10.809;
 HTRT(T)       = 10.809;
*------------------------------------------------------------------------

 NINIT = CARD(INITYRS);
 RHO   = (ESUB - 1)/ESUB;
 Y0    = I0 + C0 + (E0*PE0 + N0*PN0)/THSND;

 BCONST = (PNREF/THSND)*Y0**(RHO - 1) /
          ((1 - ELVS)*(E0**(RHO*ELVS))*(N0**(RHO*(1 - ELVS) - 1)));

 ACONST = (Y0**RHO - BCONST*(E0**(RHO*ELVS))*(N0**(RHO*(1 - ELVS)))) /
          (K0**(RHO*KPVS));

*THE FOLLOWING CALCULATIONS ALLOW FOR THE GROWTH OF INVESTMENT WITHIN EACH
*PERIOD, AND ALSO FOR ITS GEOMETRIC DECAY.

 KNEW = SUM(TFIRST, I0*(SUM(INITYRS, SPDA**(ORD(INITYRS) - 1)*
                        (1 + GROW(TFIRST))**(NINIT - ORD(INITYRS)))));

 IPM(T) = SUM(NYPSET, SPDA**(ORD(NYPSET) - 1)*
                      (1 + GROW(T))**(NYPER - ORD(NYPSET)));


 DFACT(TFIRST)  = DFACTCURR(TFIRST)**NINIT;
 L(TFIRST)      = (1 + GROW(TFIRST))**NINIT;
 LN(TFIRST)     = L(TFIRST) - (SPDA**NINIT);
 PELEC(TFIRST)  = PE0*((1 + PEGROW(TFIRST))**NINIT);
 PNELEC(TFIRST) = PN0*((1 + PNGROW(TFIRST))**NINIT);

 LOOP(T, DFACT(T+1)  = DFACT(T)*DFACTCURR(T+1)**NYPER ;
         L(T+1)      = L(T)*(1 + GROW(T+1))**NYPER ;
         LN(T+1)     = L(T+1) - L(T)*(SPDA**NYPER) ;
         PELEC(T+1)  = PELEC(T) *(1 + PEGROW(T))**NYPER ;
         PNELEC(T+1) = PNELEC(T)*(1 + PNGROW(T))**NYPER );

 DFACT(TLAST)  = DFACT(TLAST)/(1-DFACTCURR(TLAST));

 DISPLAY IPM, KPVS, ELVS, L, LN, RHO, ACONST, BCONST, PELEC, PNELEC, KNEW;


SET TN(T,T);
ALIAS (T,TP);
TN(T,T+1) = YES;

SCALAR  PEREF   REFERENCE PRICE OF ELECTRICITY,
        VA0     BENCHMARK VALUE-ADDED,
        PK0     GROSS RETURN TO CAPITAL,
        L0      BENCHMARK LABOR EARNINGS;

PEREF = ELVS * PNREF * N0 / (E0 * (1-ELVS));
DISPLAY PEREF;
VA0 = Y0 - (E0*PEREF + N0*PNREF)/THSND;
PK0 = KPVS * VA0 / K0;
L0  = (1-KPVS)*VA0;

$ONTEXT

$MODEL:ETAMAC

$SECTORS:
   YN(T)        !       NEW VINTAGE PRODUCTION
   Y(T)         !       TOTAL OUTPUT
   E(T)         !       TOTAL ELECTRIC
   N(T)         !       TOTAL NONELECTRIC
   I(T)$(NOT TLAST(T))          !       INVESTMENT
   K(T)$(NOT TFIRST(T))         !       TOTAL CAPITAL

$COMMODITIES:
   PC(T)        !       PRICE OF CURRENT CONSUMPTION
   PY(T)        !       PRICE TOTAL OUTPUT
   PLN(T)       !       PRICE NEW VINTAGE LABOR
   PKN(T)       !       PRICE NEW VINTAGE CAPITAL
   PNE(T)       !       PRICE NEW VINTAGE ELECTRIC
   PNN(T)       !       PRICE NEW VINTAGE NON-ELECTRIC
   PK(T)$(NOT TFIRST(T))        !       PRICE TOTAL CAPITAL

$CONSUMERS:
   RA           !       REPRESENTATIVE AGENT

$REPORT:
 V:C(T)         D:PC(T)         DEMAND:RA
 V:EN(T)        I:PNE(T)        PROD:YN(T)
 V:NN(T)        I:PNN(T)        PROD:YN(T)

$PROD:YN(T)  s:ESUB  a:1  b:1
  O:PY(T)       Q:1
  I:PLN(T)      Q:(L0/Y0)                 a:
  I:PKN(T)      Q:(K0/Y0)  P:PK0          a:
  I:PNE(T)      Q:(E0/Y0)  P:(PEREF/THSND)  b:
  I:PNN(T)      Q:(N0/Y0)  P:(PNREF/THSND)  b:

$PROD:Y(T)
  O:PC(T)              Q:1
  O:PY(TP)$TN(T,TP)    Q:(SPDA**NYPER)
  I:PY(T)              Q:1

$PROD:K(T)$(NOT TFIRST(T))
  O:PK(T)               Q: 1
  I:PK(TP)$TN(T,TP)     Q:(SPDA**NYPER)
  I:PC(T)$TLAST(T)      Q:(GROW(T)+ 1-SPDA)

$PROD:E(T)
  O:PNE(T)              Q:1
  I:PC(T)               Q:(PELEC(T)/THSND)
  I:PNE(TP)$TN(T,TP)    Q:(SPDA**NYPER)

$PROD:N(T)
  O:PNN(T)              Q:1
  I:PC(T)               Q:(PNELEC(T)/THSND)
  I:PNN(TP)$TN(T,TP)    Q:(SPDA**NYPER)

$PROD:I(T)$(NOT TLAST(T))
 O:PKN(TP)$TN(T,TP)     Q:IPM(T)
 I:PK(TP)$TN(T,TP)      Q:IPM(T)
 I:PC(T)

$DEMAND:RA  s:1
 E:PK(TSECOND)  Q:((SPDA**NYPER)*(K0*(SPDA**NINIT)+KNEW))
 E:PKN(TFIRST)  Q:KNEW
 E:PNE(TFIRST)  Q:(-E0*(SPDA**NINIT)) ! ERROR - SHOULD BE NINIT.
 E:PNN(TFIRST)  Q:(-N0*(SPDA**NINIT)) ! ERROR - SHOULD BE NINIT.
 E:PY(TFIRST)   Q:( Y0*SPDA**NINIT)
 E:PLN(T)       Q:(L0*LN(T))
 D:PC(T)        Q:C0    P:DFACT(T)
$OFFTEXT

$SYSINCLUDE mpsgeset ETAMAC

PNN.L(T) = PN0/THSND;
PNE.L(T) = PE0/THSND;
PKN.L(T) = PK0;

* [testing repository: commented out, a solver limit]
* OPTION ITERLIM = 5000;
$INCLUDE ETAMAC.GEN
SOLVE ETAMAC USING MCP;

