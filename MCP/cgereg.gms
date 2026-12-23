*! title: Spatial Network Cge Model
*! source: MCPLIB, cgereg
*! reference: Hans Lofgren, IFPRI, April 1998 (see the comments below); Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: multiple-solutions (run 4-21)
* Testing repository version of cgereg.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Hans Lofgren, IFPRI, April 1998 (see the comments below).
* The loop over the 20 simulations now solves the one selected by --run (run 1 is the base
* solve, which every instance runs first as its starting point). The NLP balancing the SAM
* and the MCP calibrating the Leontief coefficients are part of the model and are kept.
* Instances, selected with --run (default 1):
*   run=1  base
*   run=2  simulation SIM1: world price of HIVA-C changed by +0.05
*   run=3  simulation SIM2: world price of HIVA-C changed by +0.20
*   run=4  simulation SIM3: world price of HIVA-C changed by +0.35
*   run=5  simulation SIM4: world price of HIVA-C changed by +0.50
*   run=6  simulation SIM5: world price of HIVA-C changed by +0.65
*   run=7  simulation SIM6: world price of HIVA-C changed by +0.80
*   run=8  simulation SIM7: world price of HIVA-C changed by +0.95
*   run=9  simulation SIM8: world price of HIVA-C changed by +1.10
*   run=10  simulation SIM9: world price of HIVA-C changed by +1.25
*   run=11  simulation SIM10: world price of HIVA-C changed by +1.40
*   run=12  simulation SIM11: world price of HIVA-C changed by +1.55
*   run=13  simulation SIM12: world price of HIVA-C changed by +1.70
*   run=14  simulation SIM13: world price of HIVA-C changed by +1.85
*   run=15  simulation SIM14: world price of HIVA-C changed by +2.00
*   run=16  simulation SIM15: world price of HIVA-C changed by +2.15
*   run=17  simulation SIM16: world price of HIVA-C changed by +2.30
*   run=18  simulation SIM17: world price of HIVA-C changed by +2.45
*   run=19  simulation SIM18: world price of HIVA-C changed by +2.60
*   run=20  simulation SIM19: world price of HIVA-C changed by +2.75
*   run=21  simulation SIM20: world price of HIVA-C changed by +2.90
$if not set run $set run 1
$ifE (%run%<1)or(%run%>21) $abort --run must be between 1 and 21
$TITLE SPATIAL NETWORK CGE MODEL
*Original programming by Hans Lofgren, IFPRI, April, 1998.

$ontext
*====================================================================
*DESCRIPTION=========================================================
*====================================================================

This file includes a CGE model based on a stylized African SAM. Both
the SAM and the model are regionalized. The model is solved as a
mixed-complementarity problem. 

The model includes four regions: two rural, one urban, and a border
region. Each region except the border region house one household,
factors, and production activities.  International trade passes through
the border region. In this application, the domestic transportation
network permits tradable commodities to be shipped: (i) between the
border region and the urban region; (ii) between the urban region and
the rural regions. No trade is permitted between rural regions or
between a rural region and the border region. Trade gives rise to demand
for transactions commodities, in this application the transportation
commodity of the urban sector. It is assumed that domestic and foreign
commodities are perfect substitutes. There are price gaps between
imports and exports at the border and between commodities in different
domestic regions, the latter gaps reflecting the pattern of domestic
shipments and transportation costs. Commodity prices are determined in
perfectly competitive regionalized markets. The trade regimes (whether
a region or the nation exports, imports or is self-sufficient in a
given commodity) is determined endogenously. 

Other model features are standard: 

(i) Producers maximize profits subject to Leontief technology (with
technique choice for each activity given by a linearized CES
value-added function). 

(ii) Households maximize utility subject to a Cobb-Douglas function.

(iii) The government collects a producer tax, transfering all of the
revenue to the households. 

(iv) The rest of the world sells imports, buys exports, and transfers
money to domestic households. A flexible exchange rate assures that
the nation's transactions with the rest of the world are balanced. 

(v) Flexible prices clear perfectly competitive regional factor
markets. There is no migration of factors between regions are abroad.
Labor is mobile across all sectors. Land and agricultural capital are
mobile inside agriculture. Non-agricultural capital types are
sector-specific. Factor excess supplies are permitted: if so, the
factor price falls to a fixed lower limit. 

(vi) The model does not explicitly include savings and investments. 


The current model structure is directly relevant for CGE models focused
on agriculture in LDCs since the transactions cost incurred when
shipping commodities between different regions often are substantial.
Models with and without transaction costs may give significantly
different results for supply and marketed surplus responses to policy
changes and exogenous shocks.

For all model types with transactions costs, it may be highly relevant
to simulate the effects of reduced transactions costs, especially
if such reductions can be linked to budgetary costs, e.g. spending
on improved infrastructure.

$offtext
*====================================================================
*GLOBAL SET==========================================================
*====================================================================


SET
 AC  global accounts
 /
*Regions
 R1       rural region 1
 R2       rural region 2
 U        urban region
 NAT      nation
 BRDR     rest-of-world (border) region

*Factors
*In original SAM, only LAB, CAP, and LND appear.
 LAB      labor
 CAP      capital
 CAP-AGR  agricultural capital
 CAP-TRN  transportation capital
 CAP-ONAG other non-agricultural capital
 LND      land

*Institutions
 HHD      household
 GOV      government
 ROW      rest of world

*Activities
 SUBS-A   agricultural subsistence activity
 HIVA-A   agricultural high-value-added activity
 NFCR-A   agricultural non-food-crop activity
 TRN-A    transportation activity
 ONAG-A   other non-agricultural activity

*Commodities
 SUBS-C   agricultural subsistence commodity
 HIVA-C   agricultural high-value-added commodity
 NFCR-C   agricultural non-food-crop commodity
 TRN-C    transportation commodity
 ONAG-C   other non-agricultural commodity

 TOT      total
 /

 ACNT(AC) all accounts except TOT;

 ACNT(AC)    = YES;
 ACNT("TOT") = NO;

 ALIAS(AC,AC1,AC2,AC3);
 ALIAS(ACNT,ACNT1,ACNT2,ACNT3);


*====================================================================
*SOCIAL ACCOUNTING MATRIX============================================
*====================================================================

*The SAM may be viewed as consisting of regional submatrices and
*an economy-wide matrix including the government and the rest of 
*the world.


Table SAM(AC,AC1,AC2,AC3)

             R1.LAB    R1.CAP      R1.LND     R1.HHD  R1.SUBS-A
R1.LAB                                                    40.00
R1.CAP                                                    40.00
R1.LND                                                    40.00
R1.HHD       292.00     272.00     150.00
R1.SUBS-A
R1.HIVA-A
R1.NFCR-A
R1.TRN-A
R1.ONAG-A
R1.SUBS-C                                     215.00      10.00
R1.HIVA-C                                     215.00
R1.NFCR-C
R1.TRN-C                                      139.00
R1.ONAG-C                                     215.00      20.00
R2.SUBS-C
R2.HIVA-C
R2.NFCR-C
R2.TRN-C
R2.ONAG-C
U.SUBS-C
U.HIVA-C
U.NFCR-C
U.TRN-C
U.ONAG-C
NAT.GOV
BRDR.ROW
TOT.TOT      292.00     272.00     150.00     784.00     150.00

    +     R1.HIVA-A  R1.NFCR-A   R1.TRN-A  R1.ONAG-A  R1.SUBS-C
R1.LAB        60.00      80.00      62.00      50.00
R1.CAP        60.00      60.00      62.00      50.00
R1.LND        60.00      50.00
R1.HHD
R1.SUBS-A                                                150.00
R1.HIVA-A
R1.NFCR-A
R1.TRN-A
R1.ONAG-A
R1.SUBS-C                                      15.00
R1.HIVA-C     15.00                            15.00
R1.NFCR-C                20.00                 15.00
R1.TRN-C                             5.00       5.00
R1.ONAG-C     25.00      10.00      10.00
R2.SUBS-C
R2.HIVA-C
R2.NFCR-C
R2.TRN-C
R2.ONAG-C
U.SUBS-C                                                  67.50
U.HIVA-C
U.NFCR-C
U.TRN-C                                                   22.50
U.ONAG-C
NAT.GOV       10.00      10.00      10.00
BRDR.ROW
TOT.TOT       230.00     230.00     149.00     150.00     240.00

    +     R1.HIVA-C  R1.NFCR-C   R1.TRN-C  R1.ONAG-C
R1.LAB
R1.CAP 
R1.LND
R1.HHD
R1.SUBS-A
R1.HIVA-A    230.00
R1.NFCR-A               230.00
R1.TRN-A                           149.00
R1.ONAG-A                                     150.00
R1.SUBS-C
R1.HIVA-C
R1.NFCR-C
R1.TRN-C
R1.ONAG-C
R2.SUBS-C
R2.HIVA-C
R2.NFCR-C
R2.TRN-C
R2.ONAG-C
U.SUBS-C
U.HIVA-C      11.25
U.NFCR-C
U.TRN-C        3.75                            32.50
U.ONAG-C                                       97.50
NAT.GOV
BRDR.ROW
TOT.TOT      245.00     230.00     149.00     280.00
*    ;

*Table SAMR2(*,*)
+            R2.LAB    R2.CAP      R2.LND     R2.HHD  R2.SUBS-A
R2.LAB                                                    50.00
R2.CAP                                                    50.00
R2.LND                                                    50.00
R2.HHD       342.00     312.00     180.00
R2.SUBS-A
R2.HIVA-A
R2.NFCR-A
R2.TRN-A
R2.ONAG-A
R1.SUBS-C
R1.HIVA-C
R1.NFCR-C
R1.TRN-C
R1.ONAG-C
R2.SUBS-C                                     248.33      10.00
R2.HIVA-C                                     248.33
R2.NFCR-C
R2.TRN-C                                      149.00
R2.ONAG-C                                     248.33      20.00
U.SUBS-C
U.HIVA-C
U.NFCR-C
U.TRN-C
U.ONAG-C
NAT.GOV
BRDR.ROW
TOT.TOT      342.00     312.00     180.00     894.00     180.00

    +     R2.HIVA-A  R2.NFCR-A   R2.TRN-A  R2.ONAG-A  R2.SUBS-C
R2.LAB        70.00      90.00      72.00      60.00
R2.CAP        70.00      70.00      72.00      50.00
R2.LND        70.00      60.00
R2.HHD
R2.SUBS-A                                                180.00
R2.HIVA-A
R2.NFCR-A
R2.TRN-A
R2.ONAG-A
R1.SUBS-C
R1.HIVA-C
R1.NFCR-C
R1.TRN-C
R1.ONAG-C
R2.SUBS-C                                      10.00
R2.HIVA-C     10.00                            15.00
R2.NFCR-C                15.00                 20.00
R2.TRN-C                             5.00      10.00
R2.ONAG-C     20.00      25.00      15.00      20.00
U.SUBS-C                                                  66.25
U.HIVA-C
U.NFCR-C
U.TRN-C                                                   22.08
U.ONAG-C
NAT.GOV       10.00      10.00                 10.00
BRDR.ROW
TOT.TOT      250.00     270.00     164.00     195.00     268.33

    +     R2.HIVA-C  R2.NFCR-C   R2.TRN-C  R2.ONAG-C
R2.LAB
R2.CAP 
R2.LND
R2.HHD
R2.SUBS-A
R2.HIVA-A    250.00
R2.NFCR-A               270.00
R2.TRN-A                           164.00
R2.ONAG-A                                     195.00
R1.SUBS-C
R1.HIVA-C
R1.NFCR-C
R1.TRN-C
R1.ONAG-C
R2.SUBS-C
R2.HIVA-C
R2.NFCR-C
R2.TRN-C
R2.ONAG-C
U.SUBS-C
U.HIVA-C      17.50
U.NFCR-C
U.TRN-C        5.83                            38.33
U.ONAG-C                                      115.00
NAT.GOV
BRDR.ROW
TOT.TOT      273.33     270.00     164.00     348.33

*Table SAMU(*,*)
+             U.LAB     U.CAP       U.LND      U.HHD   U.SUBS-A
U.LAB                                                      0.00
U.CAP                                                      0.00
U.LND                                                      0.00
U.HHD        800.00     800.00       0.00                      
U.SUBS-A
U.HIVA-A
U.NFCR-A
U.TRN-A
U.ONAG-A
R1.SUBS-C
R1.HIVA-C
R1.NFCR-C
R1.TRN-C
R1.ONAG-C
R2.SUBS-C
R2.HIVA-C
R2.NFCR-C
R2.TRN-C
R2.ONAG-C
U.SUBS-C                                      437.78
U.HIVA-C                                      437.78
U.NFCR-C
U.TRN-C                                       346.67
U.ONAG-C                                      437.78
NAT.GOV
BRDR.ROW
TOT.TOT      800.00     800.00       0.00    1660.00       0.00

    +      U.HIVA-A   U.NFCR-A    U.TRN-A   U.ONAG-A   U.SUBS-C
U.LAB          0.00       0.00     300.00     500.00
U.CAP          0.00       0.00     300.00     500.00
U.LND          0.00       0.00
U.HHD                         
U.SUBS-A                                                   0.00
U.HIVA-A
U.NFCR-A
U.TRN-A
U.ONAG-A
R1.SUBS-C                                                  0.00
R1.HIVA-C
R1.NFCR-C
R1.TRN-C
R1.ONAG-C
R2.SUBS-C                                                  0.00
R2.HIVA-C
R2.NFCR-C
R2.TRN-C
R2.ONAG-C
U.SUBS-C                             5.00      10.00
U.HIVA-C                             5.00      10.00
U.NFCR-C                             5.00      20.00
U.TRN-C                              5.00      10.00       0.00
U.ONAG-C                            10.00      20.00
NAT.GOV                                        30.00
BRDR.ROW                                                 586.53
TOT.TOT        0.00       0.00     630.00    1100.00     586.53

    +      U.HIVA-C   U.NFCR-C    U.TRN-C   U.ONAG-C
U.LAB
U.CAP 
U.LND
U.HHD
U.SUBS-A
U.HIVA-A       0.00
U.NFCR-A                  0.00
U.TRN-A                            630.00
U.ONAG-A                                     1100.00
R1.SUBS-C
R1.HIVA-C      0.00
R1.NFCR-C               195.00
R1.TRN-C                             0.00
R1.ONAG-C                                       0.00
R2.SUBS-C
R2.HIVA-C      0.00
R2.NFCR-C               235.00
R2.TRN-C                             0.00
R2.ONAG-C                                       0.00
U.SUBS-C
U.HIVA-C
U.NFCR-C
U.TRN-C        0.00     143.33
U.ONAG-C
NAT.GOV
BRDR.ROW     481.53       0.00       0.00       0.00
TOT.TOT      481.53     573.33     630.00    1100.00

*Table SAMN(*,*)
+         BRDR.ROW     NAT.GOV    TOT.TOT
R1.LAB                             292.00
R1.CAP                             272.00
R1.LND                             150.00
R1.HHD        50.00      20.00     784.00
R1.SUBS-A                          150.00
R1.HIVA-A                          230.00
R1.NFCR-A                          230.00
R1.TRN-A                           149.00
R1.ONAG-A                          150.00
R1.SUBS-C                          240.00
R1.HIVA-C                          245.00
R1.NFCR-C                          230.00
R1.TRN-C                           149.00
R1.ONAG-C                          280.00
R2.LAB                             342.00
R2.CAP                             312.00
R2.LND                             180.00
R2.HHD        40.00      20.00     894.00
R2.SUBS-A                          180.00
R2.HIVA-A                          250.00
R2.NFCR-A                          270.00
R2.TRN-A                           164.00
R2.ONAG-A                          195.00
R2.SUBS-C                          268.33
R2.HIVA-C                          273.33
R2.NFCR-C                          270.00
R2.TRN-C                           164.00
R2.ONAG-C                          348.33
U.LAB                              800.00
U.CAP                              800.00
U.LND                                0.00
U.HHD         10.00      50.00    1660.00
U.SUBS-A                             0.00
U.HIVA-A                             0.00
U.NFCR-A                             0.00
U.TRN-A                            630.00
U.ONAG-A                          1100.00
U.SUBS-C       0.00                586.53
U.HIVA-C       0.00                481.53
U.NFCR-C     548.33                573.33
U.TRN-C        0.00                630.00
U.ONAG-C     419.72               1100.00
NAT.GOV                             90.00
BRDR.ROW                          1068.06
TOT.TOT     1068.06      90.00
;


*Manual adjustment to generate balance without optimization program.
 SAM("U","TRN-C","U","HHD")   = SAM("U","TRN-C","U","HHD") + 0.01; 
 SAM("R2","HHD","BRDR","ROW") = SAM("R2","HHD","BRDR","ROW") - 0.01;
 SAM("U","HHD","BRDR","ROW")  = SAM("U","HHD","BRDR","ROW") + 0.02;

PARAMETER
 BALCHK(AC,AC1) column minus row total;


 SAM("TOT","TOT",ACNT2,ACNT3) = 0;
 SAM(ACNT,ACNT1,"TOT","TOT")  = 0;

 SAM("TOT","TOT",ACNT2,ACNT3) 
    = SUM((ACNT,ACNT1), SAM(ACNT,ACNT1,ACNT2,ACNT3));

 SAM(ACNT,ACNT1,"TOT","TOT") 
    = SUM((ACNT2,ACNT3), SAM(ACNT,ACNT1,ACNT2,ACNT3));


 BALCHK(ACNT,ACNT1) 
  =   SAM("TOT","TOT",ACNT,ACNT1)
    - SAM(ACNT,ACNT1,"TOT","TOT");

OPTION SAM:2:2:2;
DISPLAY SAM, BALCHK;

*================================================
$ONTEXT
*Simple optimization program (ontext -- not used)

VARIABLES
 SAM2(AC,AC1,AC2,AC3)
 SQRDEV;

EQUATIONS
 COLROWBAL
 OBJECTIVE
 ;

*column total = row total
 COLROWBAL(ACNT,ACNT1).. 
      SUM((ACNT2,ACNT3)$SAM(ACNT2,ACNT3,ACNT,ACNT1), 
            SAM2(ACNT2,ACNT3,ACNT,ACNT1))
  =E= SUM((ACNT2,ACNT3)$SAM(ACNT,ACNT1,ACNT2,ACNT3), 
            SAM2(ACNT,ACNT1,ACNT2,ACNT3));

 OBJECTIVE.. SQRDEV 
  =E= SUM((ACNT,ACNT1,ACNT2,ACNT3)$SAM(ACNT,ACNT1,ACNT2,ACNT3), 
      (SAM2(ACNT,ACNT1,ACNT2,ACNT3) - SAM2(ACNT,ACNT1,ACNT2,ACNT3))**2);

MODEL
 SIMPBAL 
 /
 COLROWBAL
 OBJECTIVE
 /
 ;

 SAM2.L(ACNT,ACNT1,ACNT2,ACNT3) = SAM(ACNT,ACNT1,ACNT2,ACNT3);

SOLVE SIMPBAL USING NLP MINIMIZING SQRDEV;

PARAMETER
 CELLDEV
 ABSMAXDEV

 ;
 CELLDEV(ACNT,ACNT1,ACNT2,ACNT3) 
    = SAM2.L(ACNT,ACNT1,ACNT2,ACNT3) - SAM(ACNT,ACNT1,ACNT2,ACNT3);
 ABSMAXDEV
    = SMAX((ACNT,ACNT1,ACNT2,ACNT3), 
      ABS(SAM2.L(ACNT,ACNT1,ACNT2,ACNT3) - SAM(ACNT,ACNT1,ACNT2,ACNT3)));

 SAM(AC,AC1,AC2,AC3) = 0;
 SAM(ACNT,ACNT1,ACNT2,ACNT3) = SAM2.L(ACNT,ACNT1,ACNT2,ACNT3);

 SAM("TOT","TOT",ACNT2,ACNT3) 
    = SUM((ACNT,ACNT1), SAM(ACNT,ACNT1,ACNT2,ACNT3));
 SAM(ACNT,ACNT1,"TOT","TOT") 
    = SUM((ACNT2,ACNT3), SAM(ACNT,ACNT1,ACNT2,ACNT3));

 BALCHK(ACNT,ACNT1) 
    = SAM("TOT","TOT",ACNT,ACNT1) - SAM(ACNT,ACNT1,"TOT","TOT");

DISPLAY CELLDEV, SQRDEV.L, ABSMAXDEV, SAM, BALCHK;

*End: Simple optimization program
$OFFTEXT
*================================================


*====================================================================
*SETS: DEFINITIONS AND DECLARATIONS==================================
*====================================================================

SETS

 R(AC) regions
 /
 R1
 R2
 U
 BRDR
 /

 RD(R) domestic regions
 /
 R1
 R2
 U
 /

 RBRD(R) border region
 /
 BRDR
 /


 RRUR(R) rural regions
 /
 R1
 R2
 /

 I(AC)  factors and commodities
 /
*Factors
 LAB
 CAP-AGR
 CAP-TRN
 CAP-ONAG
 LND
*Commodities
 SUBS-C
 HIVA-C
 NFCR-C
 TRN-C 
 ONAG-C
 /

 F(I) factors
 /
 LAB
 CAP-AGR
 CAP-TRN
 CAP-ONAG
 LND
 /

 A(AC)  activities
 /
 SUBS-A
 HIVA-A
 NFCR-A
 TRN-A 
 ONAG-A
 /

 T   techniques (for Leontief)
*Change in labor coefficient is accompanied by change in
*capital coefficient in opposite direction. Coefficients
*of other factors (land for agricultural activities) are
*kept fixed.
 /
  L---- huge labor cut
  L---  large labor cut
  L--   moderate labor cut
  L-    small labor cut
  BASE  observed (from SAM)
  L+    small labor increase
  L++   moderate labor increase
  L+++  large labor increase
  L++++ huge labor increase
 /   

 C(I) commodities
 /
 SUBS-C
 HIVA-C
 NFCR-C
 TRN-C 
 ONAG-C
 /

 CEXP(C)  exportable commodities
 CIMP(C)  importable commodities
 ;

 ALIAS(R,RP,RPP);
 ALIAS(C,CP,CPP);
 ALIAS(F,FP);
 ALIAS(RRUR,RRURP);


*All commodities except TRN-C are exportable and importable
 CEXP(C)       = YES;
 CIMP(C)       = YES;
 CEXP("TRN-C") = NO;
 CIMP("TRN-C") = NO;


SETS

 MATR(A,T,R)   mapping bt actitivies & techniques & regions
 MCHR(C,R)     mapping bt commodities for hhd demand & regions
 MIR(I,R)      mapping bt inputs & regions
 MCMR(C,R)     mapping bt commodity pricing and regions

 MSCRR(C,R,RP) mapping showing that C may be shipped from R to RP
 MTCR(C,R)     mapping showing that C from R may be used for transport
 MXCR(C,R)     mapping showing that C may be produced in R
 ;



*REARRANGING FACTOR TREATMENT IN SAM=============

*Splitting capital payments between disaggregated capital factors

SETS
 AAGR(AC) agricultural activities
  /SUBS-A, HIVA-A, NFCR-A/

 FCAP(F) capital factors
  /CAP-AGR, CAP-TRN, CAP-ONAG/
 ;

SAM(R,"CAP-AGR",R,AAGR)      = SAM(R,"CAP",R,AAGR);
SAM(R,"CAP-TRN",R,"TRN-A")   = SAM(R,"CAP",R,"TRN-A");
SAM(R,"CAP-ONAG",R,"ONAG-A") = SAM(R,"CAP",R,"ONAG-A");

SAM(R,"CAP",R,A)        = 0;
SAM(R,"HHD",R,"CAP")    = 0;

SAM(R,"HHD",R,FCAP)     = SUM(A, SAM(R,FCAP,R,A));

SAM("TOT","TOT",ACNT2,ACNT3) = 0;
SAM(ACNT,ACNT1,"TOT","TOT")  = 0;
BALCHK(ACNT,ACNT1)           = 0;

SAM("TOT","TOT",ACNT2,ACNT3) 
    = SUM((ACNT,ACNT1), SAM(ACNT,ACNT1,ACNT2,ACNT3));

 SAM(ACNT,ACNT1,"TOT","TOT") 
    = SUM((ACNT2,ACNT3), SAM(ACNT,ACNT1,ACNT2,ACNT3));

 BALCHK(ACNT,ACNT1) 
  =   SAM("TOT","TOT",ACNT,ACNT1)
    - SAM(ACNT,ACNT1,"TOT","TOT");


DISPLAY SAM, BALCHK;


*====================================================================
*PARAMETERS: DECLARATIONS============================================
*====================================================================

PARAMETERS
 ALPHAI(A,I,T,R)        q of input I per unit of A with technique T in R
 ALPHAS(C,R,CP,RP,RPP)  q of C fr R per unit of CP shipped fr RP to RPP
 ALPHAX(A,C,T,R)        yield for A of C with technique T in R
 OMEGA(C,R)             CPI weight for price of R in C 
 PBARCPI                CPI
 PBAREXP(C)             export price of C (in foreign currency)
 PBARIMP(C)             import price of C (in foreign currency)
 PSICH(C,R)             share of hhd demand to C in R
 PSIHG(R)               share of gov transfers to household in R
 QBARSUP(F,R)           quantity supplied of F in R
 TAUA(A,R)              rate of revenue tax on A in R
 TBARHROW(R)            remittance from RoW to household in R


*====================================================================
*VARIABLES: DECLARATIONS=============================================
*====================================================================

VARIABLES
 PF(F,R)    price of factor F in region R
 PM(C,R)    market price of commodity C in region R
 QA(A,T,R)  quantity of A using technique T in region R
 QEXP(C)    quantity exported of C
 QH(C,R)    quantity of household demand for C in R
 QI(I,R)    quantity of commodity or factor I as input in R
 QIMP(C)    quantity imported of C
 QS(C,R,RP) quantity of C shipped from R to RP
 QT(C,R)    quantity of transactions demand for C produced in R
 QX(C,R)    quantity produced of C in R
 RE         exchange rate (dom curr per unit of for curr)
 THG        transfers from government to households
 WALRAS    
 Y(R)       household income in region R


*====================================================================
*EQUATIONS: DECLARATIONS=============================================
*====================================================================

EQUATIONS

*PRICE BLOCK=====================================
 PMLINK(C,R,RP)  link between commodity price by region
 PMBRDUPLIM(C)   upper limit on border price (imp price)
 PMBRDLOLIM(C)   lower limit on border price (exp price)

*PRODUCTION BLOCK================================
 LEOOUTPUT(C,R)  Leontief output function
 LEOINPUT(I,R)   Leontief input function
 LEOFOC(A,T,R)   Leontief first-order condition for profit max
 TRNDEM(C,R)     transactions demand

*INSTITUTION BLOCK===============================
 HHDINC(R)       defn. of household income
 HHDDEM(C,R)     household demand function

*SYSTEM-CONSTRAINT BLOCK=========================
 GOVBAL          government balance (spending equals revenue)
 ROWBAL          RoW current account balance (spending equals revenue)
 CMRKEQ(C,R)     commodity market equilibrium condition
 FMRKEQ(F,R)     factor market equilibrium condition
 PNORM           price normalization equation
 ;

*====================================================================
*EQUATIONS: DEFINITIONS==============================================
*====================================================================

*PRICE BLOCK=====================================

*Each equation is paired with one variable. For inequalities,
*this is the complementary-slackness variable.


*CS variable: QS.LO(C,R,RP)$MSCRR(C,R,RP) = 0;
*(market price of C in region R)
*>= (market price of C in RP) - (unit cost of shipping from R to RP)
 PMLINK(C,R,RP)$MSCRR(C,R,RP).. 
  PM(C,R) 
  =G= PM(C,RP) - SUM((CPP,RPP), PM(CPP,RPP)*ALPHAS(CPP,RPP,C,R,RP));

*QIMP.LO(C)$CIMP(C) = 0
*(domestic-currency price of imports) >= (domestic border price)
 PMBRDUPLIM(C)$CIMP(C).. 
  RE*PBARIMP(C) =G= PM(C,"BRDR");

*QEXP.LO(C)$CEXP(C) = 0
*(domestic border price) >= (domestic-currency price of exports)
 PMBRDLOLIM(C)$CEXP(C).. 
  PM(C,"BRDR") =G= RE*PBAREXP(C);



*PRODUCTION BLOCK================================

*QX.LO(C,R)$MXCR(C,R) = 0;
*(production) = (yield coefficient times activity level)
 LEOOUTPUT(C,R)$(MXCR(C,R)$RD(R)).. 
  QX(C,R) 
  =E= SUM((A,T)$MATR(A,T,R), ALPHAX(A,C,T,R)*QA(A,T,R));

*QI.LO(I,R)$MIR(I,R) = 0;
*(input use) = (input coefficient times activity level)
 LEOINPUT(I,R)$(MIR(I,R)$RD(R))..  
  QI(I,R) =E= SUM((A,T)$MATR(A,T,R), ALPHAI(A,I,T,R)*QA(A,T,R));

*QA.LO(A,T,R)$MATR(A,T,R) = 0;
*(marginal cost)
*>= (marginal revenue)
 LEOFOC(A,T,R)$MATR(A,T,R).. 
  SUM(C$MIR(C,R), PM(C,R)*ALPHAI(A,C,T,R))
  + SUM(F$MIR(F,R), PF(F,R)*ALPHAI(A,F,T,R))
  =G= SUM(C, PM(C,R)*ALPHAX(A,C,T,R))*(1 - TAUA(A,R));

*QT(C,R)$MTCR(C,R) = 0;
*(transactions demand for C) 
*= (shipping demand coeff times shipped quantities)
 TRNDEM(C,R)$MTCR(C,R).. 
  QT(C,R) =E= 
  SUM((CP,RP,RPP)$MSCRR(CP,RP,RPP), ALPHAS(C,R,CP,RP,RPP)*QS(CP,RP,RPP));


*INSTITUTION BLOCK===============================

*Y(R)
*(household income) = (factor income) 
*+ (remittance from RoW) + (transfer from government)
 HHDINC(R)$RD(R).. 
  Y(R) 
  =E= SUM(F$MIR(F,R), PF(F,R)*QI(F,R)) + RE*TBARHROW(R) + PSIHG(R)*THG;

*QH(C,R)
*Cobb-Douglas household demand function
 HHDDEM(C,R)$MCHR(C,R).. 
  QH(C,R) =E= PSICH(C,R)*Y(R)/PM(C,R);


*SYSTEM-CONSTRAINT BLOCK=========================

*THG
*gov spending (=transfers to household) = gov revenue (=activity taxes)
 GOVBAL.. 
  THG =E= 
  SUM((A,C,T,R)$MATR(A,T,R), TAUA(A,R)*PM(C,R)*ALPHAX(A,C,T,R)*QA(A,T,R));

*RE
*(export revenue) + (remittance revenue)
*= (import spending)
 ROWBAL.. 
  SUM(C$CEXP(C), PBAREXP(C)*QEXP(C)) + SUM(R, TBARHROW(R))
  =E= SUM(C$CIMP(C), PBARIMP(C)*QIMP(C)) + WALRAS;

*PM(C,R)
*supply: (production) + (in-shipment) + (imports)
*= demand: (input use) + (hhd cons) + (trans'ons dem) + (out-shipment)
 CMRKEQ(C,R)$MCMR(C,R).. 
   QX(C,R)$MXCR(C,R) + SUM(RP$MSCRR(C,RP,R), QS(C,RP,R)) + QIMP(C)$RBRD(R)
  =E= QI(C,R)$MIR(C,R) + QH(C,R)$MCHR(C,R) + QT(C,R)$MTCR(C,R) 
  + SUM(RP$MSCRR(C,R,RP), QS(C,R,RP)) + QEXP(C)$RBRD(R);

*PF.LO(F,R)$MIR(F,R) = 0;
*(fixed factor supply) >= (factor demand)
 FMRKEQ(F,R)$MIR(F,R).. 
  QBARSUP(F,R) =G= QI(F,R);

*(aggregate CPI) = (exogenous value)
 PNORM.. 
  SUM((C,R)$MCHR(C,R), OMEGA(C,R)*PM(C,R)) =E= PBARCPI;


*====================================================================
*MODEL: DECLARATION AND DEFINITION===================================
*====================================================================

 MODEL
  CGEREG  spatial network regional CGE model
  /
*PRICE BLOCK=====================================
 PMLINK.QS
 PMBRDUPLIM.QIMP
 PMBRDLOLIM.QEXP
*PRODUCTION BLOCK================================
 LEOOUTPUT.QX
 LEOINPUT.QI
 LEOFOC.QA
 TRNDEM.QT
*INSTITUTION BLOCK===============================
 HHDINC.Y
 HHDDEM.QH
*SYSTEM-CONSTRAINT BLOCK=========================
 GOVBAL.THG
 ROWBAL.RE
 CMRKEQ.PM
 FMRKEQ.PF
 PNORM.WALRAS
  /
  ;

*====================================================================
*PARAMETERS AND VARIABLES: DEFINITIONS===============================
*====================================================================

PARAMETERS
*All of the following parameters are used to facilitate model
*calibration. 

*MODEL VARIABLES
 PF0(F,R)   price of factor F in region R
 PM0(C,R)   market price of commodity C in region R
 QA0(A,T,R) quantity of A using technique T in region R
 QEXP0(C)   quantity exported of C
 QH0(C,R)   quantity of household demand for C in R
 QI0(I,R)   quantity of commodity or factor I as input in R
 QIMP0(C)   quantity imported of C
 QS0(C,R,RP) quantity of C shipped from R to RP
 QT0(C,R)   quantity of transactions demand for C produced in R
 QX0(C,R)    quantity produced of C in R
 RE0        exchange rate (dom curr per unit of for curr)
 THG0       transfers from government to households
 WALRAS0    
 Y0(R)      household income in region R

*NEW PARAMETERS
 PA0(A,R)  base price for activity A in region R
 OMEGACHK  total of CPI weights (should equal unity)
 ;


*PRICE BLOCK=========================================================

 PBAREXP(C)$SUM(R, SAM(R,C,"BRDR","ROW")) = 1;
 PBARIMP(C)$SUM(R, SAM("BRDR","ROW",R,C)) = 1;
 
 PBAREXP(C)$(SUM(R, SAM(R,C,"BRDR","ROW")) EQ 0) = 0.75;
 PBARIMP(C)$(SUM(R, SAM("BRDR","ROW",R,C)) EQ 0) = 1.25;
   
 QEXP0(C)   = SUM(R, SAM(R,C,"BRDR","ROW"))/PBAREXP(C);
 QIMP0(C)   = SUM(R, SAM("BRDR","ROW",R,C))/PBARIMP(C);

 RE0        = 1;


*==========================================================
*Defining 
*(i)  border prices for tradables; and 
*(ii) regional prices for the non-tradable (transportation commodity)
*==========================================================

*For exported (= exportable) and imported (= importable) 
*commodities, the domestic currency border price is normalized
*to unity.
 PM0(C,"BRDR")$(QEXP0(C) + QIMP0(C)) = 1;

*For non-tradable transportation commodity, price is unity in
*all regions.
 PM0("TRN-C",R) = 1;
 

*==========================================================
*Defining 
*(i)  transportation coefficients for moving commodities
*     bt the urban region and the RoW border; and 
*(ii) urban prices of tradables
*==========================================================

*Transportation coefficient is zero for moving commodities
*bt border and urban region (NO!!!)
 ALPHAS("TRN-C","U",C,"U","BRDR") = 0;
 ALPHAS("TRN-C","U",C,"BRDR","U") = 0;

*For exported goods, urban price equals border price less
*urban-border transportation cost (which is zero). (NO!!)
 PM0(C,"U")$QEXP0(C)
  = PM0(C,"BRDR") - PM0("TRN-C","U")*ALPHAS("TRN-C","U",C,"U","BRDR");

*For imported goods, urban price equals border price plus
*urban-border transportation cost (which is zero).
 PM0(C,"U")$QIMP0(C)
  = PM0(C,"BRDR") + PM0("TRN-C","U")*ALPHAS("TRN-C","U",C,"BRDR","U");

*Quantities shipped bt border and urban region are equal to 
*import and export quantities.
 QS0(C,"BRDR","U")$QIMP0(C) = QIMP0(C);
 QS0(C,"U","BRDR")$QEXP0(C) = QEXP0(C);


*==========================================================
*Defining 
*(i)  transportation coefficients for moving commodities
*     from urban region to rural regions; and 
*(ii) rural region prices of their "imports"
*==========================================================

*Using info on pay for shipped commodity to exporting region
 QS0(C,"U",RRUR)$SAM("U",C,RRUR,C)
  = SAM("U",C,RRUR,C)/PM0(C,"U");

*Using info on pay for transport commodity
 ALPHAS("TRN-C","U",C,"U",RRUR)$SAM("U","TRN-C",RRUR,C)
 = SAM("U","TRN-C",RRUR,C)
   /(PM0("TRN-C","U")*QS0(C,"U",RRUR));

*Using info on total pay (for shipped com & transportation com)
 PM0(C,RRUR)$SAM("U","TRN-C",RRUR,C)
 = (SAM("U","TRN-C",RRUR,C) + SAM("U",C,RRUR,C))
   /QS0(C,"U",RRUR);


*==========================================================
*Defining 
*(i)  transportation coefficients for moving commodities
*     from rural regions to urban regions; and 
*(ii) rural region prices of their "exports"
*==========================================================

*Using info on total pay (for shipped com & transportation com)
 QS0("NFCR-C",RRUR,"U")
  = (SAM(RRUR,"NFCR-C","U","NFCR-C") 
   + SAM("U","TRN-C","U","NFCR-C")*SAM(RRUR,"NFCR-C","U","NFCR-C")
    /SUM(RRURP, SAM(RRURP,"NFCR-C","U","NFCR-C")) )
    / PM0("NFCR-C","U");

*Using info on pay for shipped commodity to exporting region
 PM0("NFCR-C",RRUR)
  = SAM(RRUR,"NFCR-C","U","NFCR-C")/QS0("NFCR-C",RRUR,"U");

*Using info on pay for transport commodity
 ALPHAS("TRN-C","U","NFCR-C",RRUR,"U")
  = (SAM("U","TRN-C","U","NFCR-C")*SAM(RRUR,"NFCR-C","U","NFCR-C")
    /SUM(RRURP, SAM(RRURP,"NFCR-C","U","NFCR-C")) )
    /(PM0("TRN-C","U")*QS0("NFCR-C",RRUR,"U"));


*TRANSPORTATION COEFFICIENT IS THE SAME IN BOTH DIRECTIONS===========

 ALPHAS(C,R,CP,RPP,RP)$ALPHAS(C,R,CP,RP,RPP) = ALPHAS(C,R,CP,RP,RPP);


*====================================================================
*PRODUCTION BLOCK====================================================
*====================================================================

 PA0(A,R)$SAM("TOT","TOT",R,A) = 1;
 PF0(F,R)$SAM("TOT","TOT",R,F) = 1;

 QA0(A,"BASE",R)$PA0(A,R) = SAM("TOT","TOT",R,A)/PA0(A,R);
 QX0(C,R)        = SUM(A, SAM(R,A,R,C))/PM0(C,R);
 ALPHAX(A,C,"BASE",R)$(PM0(C,R)*QA0(A,"BASE",R)) 
                 = SAM(R,A,R,C)/(PM0(C,R)*QA0(A,"BASE",R));

 QI0(F,R)$PF0(F,R) = SUM(A, SAM(R,F,R,A))/PF0(F,R);
 QI0(C,R)          = SUM(A, SAM(R,C,R,A))/PM0(C,R);

 ALPHAI(A,F,"BASE",R)$(QA0(A,"BASE",R)$PF0(F,R)) 
          = (SAM(R,F,R,A)/PF0(F,R)) / QA0(A,"BASE",R);

 ALPHAI(A,C,"BASE",R)$(QA0(A,"BASE",R)$PM0(C,R))
          = (SAM(R,C,R,A)/PM0(C,R)) / QA0(A,"BASE",R);

 TAUA(A,R)$SAM("TOT","TOT",R,A) 
          = SAM("NAT","GOV",R,A)/SAM("TOT","TOT",R,A);

 QT0("TRN-C","U") = SUM((R,C), SAM("U","TRN-C",R,C))/PM0("TRN-C","U");


*====================================================================
*INSTITUTION BLOCK===================================================
*====================================================================

 Y0(R)       = SAM("TOT","TOT",R,"HHD");
 TBARHROW(R) = SAM(R,"HHD","BRDR","ROW");
 THG0        = SUM(R, SAM(R,"HHD","NAT","GOV"));
 PSIHG(R)    = SAM(R,"HHD","NAT","GOV")
               /SUM(RP, SAM(RP,"HHD","NAT","GOV"));

 QH0(C,R)    = SAM(R,C,R,"HHD")/PM0(C,R);
 PSICH(C,R)$SUM(CP, SAM(R,CP,R,"HHD"))  
             = SAM(R,C,R,"HHD")/SUM(CP, SAM(R,CP,R,"HHD"));


*====================================================================
*SYSTEM-CONSTRAINT BLOCK=============================================
*====================================================================

 OMEGA(C,R)$SUM((RP,CP), SAM(RP,CP,RP,"HHD"))
          = SAM(R,C,R,"HHD")/SUM((RP,CP), SAM(RP,CP,RP,"HHD"));
 OMEGACHK     = SUM((C,R), OMEGA(C,R));

 PBARCPI = SUM((C,R), OMEGA(C,R)*PM0(C,R));

 WALRAS0               = 0;
 QBARSUP(F,R)$PF0(F,R) = SUM(A, SAM(R,F,R,A))/PF0(F,R);


*====================================================================
*MAPPINGS============================================================
*====================================================================

 MATR(A,T,R) = YES$SUM(C, ALPHAX(A,C,T,R));
 MCHR(C,R)   = YES$PSICH(C,R);
 MIR(I,R)    = YES$SUM((A,T), ALPHAI(A,I,T,R));
 MTCR(C,R)   = YES$SUM((CP,RP,RPP), ALPHAS(C,R,CP,RP,RPP));
 MXCR(C,R)   = YES$SUM((A,T), ALPHAX(A,C,T,R));

*All commodities except TRN-C can be shipped bt urban region and RoW
*region 
 MSCRR(C,"BRDR","U")       = YES;
 MSCRR(C,"U","BRDR")       = YES;
 MSCRR("TRN-C","BRDR","U") = NO;
 MSCRR("TRN-C","U","BRDR") = NO;
*All commodities except TRN-C can be shipped bt urban region and rural
*regions.
 MSCRR(C,RRUR,"U")       = YES;
 MSCRR(C,"U",RRUR)       = YES;
 MSCRR("TRN-C",RRUR,"U") = NO;
 MSCRR("TRN-C","U",RRUR) = NO;

*Mapping showing that C has a market price in region R
 MCMR(C,R) 
  = YES$(MXCR(C,R) + MIR(C,R) + MCHR(C,R) + MTCR(C,R) 
    + SUM(RP, MSCRR(C,R,RP)));


*====================================================================
*DEFINING LEONTIEF TECHNIQUES AS LINEARIZED CES======================
*====================================================================

*A simple model is used to solve equations defining Leontief
*labor and capital coefficients for non-base techniques.

SETS
 TNB(T)  techniques other than base

 FLND(F)  land factors 
    /LND/

 MFAR(F,A,R) mapping: factors - activities - regions;

 TNB(T)        = YES;
 TNB("BASE")   = NO;
 MFAR(F,A,R)   = YES$SAM(R,F,R,A);
 MATR(A,TNB,R) = YES$MATR(A,"BASE",R);

DISPLAY TNB, MFAR, MATR;


PARAMETERS
 CESELAST(A,R)   CES substitution elasticity for A in region R
 RHOA(A,R)       CES production function exponent for A in region R
 QF00(F,A,R)     base factor use by activity and region
 DRQF(F,A,T,R)   rel chng in factor F by A - T - R
 ALPHACES(A,R)   CES prod fn shift parameter for A in region R
 DELTAA(F,A,R)   share param for F in CES prod fn for A in region R

 RELCHG(*)       relative cut for selected factor
   /HUG-  -0.20, LRG-  -0.15, MOD-  -0.10, SML- -0.05, 
    HUG+  +0.20, LRG+  +0.15, MOD+  +0.10, SML+ +0.05/
 ;

 CESELAST(A,R)            = 0.5;
 RHOA(A,R)                = 1/CESELAST(A,R) - 1;
 QF00(F,A,R)$PF0(F,R)     = SAM(R,F,R,A)/PF0(F,R);

 DRQF("LAB",A,"L----",RD) = RELCHG("HUG-");
 DRQF("LAB",A,"L---",RD)  = RELCHG("LRG-");
 DRQF("LAB",A,"L--",RD)   = RELCHG("MOD-");
 DRQF("LAB",A,"L-",RD)    = RELCHG("SML-");
 DRQF("LAB",A,"L+",RD)    = RELCHG("SML+");
 DRQF("LAB",A,"L++",RD)   = RELCHG("MOD+");
 DRQF("LAB",A,"L+++",RD)  = RELCHG("LRG+"); 
 DRQF("LAB",A,"L++++",RD) = RELCHG("HUG+"); 

 DELTAA(F,A,R)$(MFAR(F,A,R)$CESELAST(A,R))
    = ( PF0(F,R)*QF00(F,A,R)**(1/CESELAST(A,R)) )
        / SUM(FP, PF0(FP,R)*QF00(FP,A,R)**(1/CESELAST(A,R)) );

 ALPHACES(A,R)$SUM(F, DELTAA(F,A,R))
    = QA0(A,"BASE",R)/ 
      ( SUM(F$MFAR(F,A,R), DELTAA(F,A,R)*QF00(F,A,R)
                                     **(-RHOA(A,R)))  )**(-1/RHOA(A,R));

OPTION DRQF:2:1:1;

DISPLAY
 CESELAST
 RHOA
 QF00
 DRQF
 ALPHACES
 DELTAA
 ;


VARIABLE
 QFT00(F,A,T,R)  calibr'on qnty of factor f by activity a and technique t
 ;

*Initial values for non-base factor use are set at base levels.
 QFT00.L(F,A,TNB,R) = QF00(F,A,R);

*Labor use is fixed for the non-base techniques.
 QFT00.FX(F,A,TNB,R)$DRQF(F,A,TNB,R) 
                    = QF00(F,A,R)*(1 + DRQF(F,A,TNB,R));

*Land use is fixed for the non-base techniques.
 QFT00.FX(FLND,A,TNB,R) = QF00(FLND,A,R);


DISPLAY QFT00.L;



EQUATIONS
 CESFN(A,T,R) CES fn used to define variable quantity by technique
*CDFN(A,T,R)  CD fn used to define variable quantity by technique
 ;

CESFN(A,TNB,R)$MATR(A,TNB,R)..  QA0(A,"BASE",R) =E=  ALPHACES(A,R)
               *( SUM(F$MFAR(F,A,R), 
                   DELTAA(F,A,R)*QFT00(F,A,TNB,R)
                            **(-RHOA(A,R)))  )**(-1/RHOA(A,R));

*CDFN(A,TNB)..  QA0(A) =E= ALPHAA(A)
*            *PROD(F$PSIF(F,A), QFT00(F,A,TNB)**PSIF(F,A));



MODEL
 LEOCALIB  Leontief calibration /CESFN/
*LEOCALIB  Leontief calibration /CDFN/
 ;

 LEOCALIB.HOLDFIXED = 1;
*OPTION LIMROW = 1000, LIMCOL = 1000;
 SOLVE LEOCALIB USING MCP;


*Leontief factor coefficients for non-base techniques are defined
*as factor use divided by activity level.
 ALPHAI(A,F,TNB,R)$QA0(A,"BASE",R) 
                      = QFT00.L(F,A,TNB,R)/QA0(A,"BASE",R);

*Leontief intermediate input coefficients for non-base techniques are
*set at base level.
 ALPHAI(A,C,TNB,R)    = ALPHAI(A,C,"BASE",R);

*Leontief yield coefficients for non-base techniques are set at base
*level. 
 ALPHAX(A,C,TNB,R)$SUM(I, ALPHAI(A,I,TNB,R)) = ALPHAX(A,C,"BASE",R);


 DISPLAY QFT00.L, ALPHAI, ALPHAX;

*====================================================================
*VARIABLES: INITIAL VALUES AND LOWER LIMITS==========================
*====================================================================

*INITIAL VALUES==================================

 PF.L(F,R)    = PF0(F,R);   
 PM.L(C,R)    = PM0(C,R);  
 QA.L(A,T,R)  = QA0(A,T,R);
 QEXP.L(C)    = QEXP0(C);  
 QH.L(C,R)    = QH0(C,R);  
 QI.L(I,R)    = QI0(I,R);  
 QIMP.L(C)    = QIMP0(C);  
 QS.L(C,R,RP) = QS0(C,R,RP); 
 QT.L(C,R)    = QT0(C,R);  
 QX.L(C,R)    = QX0(C,R);  
 RE.L         = RE0;
 THG.L        = THG0;
 WALRAS.L     = WALRAS0;
 Y.L(R)       = Y0(R);


*LOWER LIMITS====================================

 PF.LO(F,R)$MIR(F,R)         = 0;
*PM.LO(C,R)$MCMR(C,R)        = 0;
 QA.LO(A,T,R)$MATR(A,T,R)    = 0;
 QEXP.LO(C)$CEXP(C)          = 0;
 QI.LO(I,R)$MIR(I,R)         = 0;
 QIMP.LO(C)$CIMP(C)          = 0;
 QS.LO(C,R,RP)$MSCRR(C,R,RP) = 0;
*QT.LO(C,R)$MTCR(C,R)        = 0;
 QX.LO(C,R)$MXCR(C,R)        = 0;


*====================================================================
*DISPLAY OF SETS, PARAMETERS AND VARIABLES===========================
*====================================================================

OPTION ALPHAS:3:1:2, ALPHAX:3:3:1, QS0:3:1:2, MSCRR:3:1:2; ;


DISPLAY

*SETS
 C           
 CEXP        
 CIMP        
 F           
 FCAP        
 I           
 MATR        
 MCHR
 MCMR         
 MIR         
 MSCRR       
 MTCR        
 MXCR        
 R           
 RD          
 RRUR        
 T           

*PARAMETERS
 ALPHAI
 ALPHAS
 ALPHAX
 OMEGA   
 OMEGACHK
 PA0
 PBARCPI 
 PBAREXP 
 PBARIMP 
 PSICH   
 PSIHG   
 QBARSUP 
 TAUA    
 TBARHROW

*VARIABLES
 PF.L     
 PM.L     
 QA.L     
 QEXP.L   
 QH.L     
 QI.L     
 QIMP.L   
 QS.L     
 QT.L     
 QX.L     
 RE.L          
 THG.L    
 WALRAS.L 
 Y.L      
 ;


*====================================================================
*SIMULATIONS=========================================================
*====================================================================

 OPTION LIMROW = 1, LIMCOL = 1;
 OPTION LIMROW = 100, LIMCOL = 100;
 OPTION LIMROW = 0, LIMCOL = 0;

 ALPHAS("TRN-C","U",C,"U","BRDR") = 0.2;
 ALPHAS("TRN-C","U",C,"BRDR","U") = 0.2;


SOLVE CGEREG USING MCP;




*SETS AND PARAMETERS FOR EXPERIMENTS=======================

SETS

 SIMALL        all simulations
               /SIM1*SIM20/

 SIM(SIMALL)   current simulations
               /SIM1*SIM20/


PARAMETERS

 QBARSUP0(F,R)        base quantity supplied of F in R
 PBAREXP0(C)          base export price of C (in foreign currency)
 PBARIMP0(C)          base import price of C (in foreign currency)

 RDFACSUP(F,R,SIMALL) rel chng in supply of factor F in region R
 RDWPRI(C,SIMALL)     rel chng in world price of C
 QBARSREP(F,R,SIM)    quantity supplied of F in R
 PBAREXPREP(C,SIMALL) export price of C (in foreign currency)
 PBARIMPREP(C,SIMALL) import price of C (in foreign currency)

 PFREP(F,R,SIMALL)    price of factor F in region R
 PMREP(C,R,SIMALL)    market price of commodity C in region R
 QAREP(R,A,T,SIMALL)  quantity of A using technique T in region R
 QEXPREP(C,SIMALL)    quantity exported of C
 QHREP(C,R,SIMALL)    quantity of household demand for C in R
 QIREP(I,R,SIMALL)    quantity of commodity or factor I as input in R
 QIMPREP(C,SIMALL)    quantity imported of C
 QSREP(C,R,RP,SIMALL) quantity of C shipped from R to RP
 QTREP(C,R,SIMALL)    quantity of transactions demand for C produced in R
 QXREP(C,R,SIMALL)    quantity produced of C in R
 REREP(SIMALL)        exchange rate (dom curr per unit of for curr)
 THGREP(SIMALL)       transfers from government to households
 WALRASREP(SIMALL)    WALRAS value (should be zero)
 YREP(R,SIMALL)       household income in region R
 ;

*Defining base values for parameters that are changed in experiments.

 QBARSUP0(F,R) = QBARSUP(F,R);
 PBAREXP0(C)   = PBAREXP(C);
 PBARIMP0(C)   = PBARIMP(C); 


*Defining values for experiment (relative) change parameters.

 RDFACSUP(F,R,SIMALL)    = 0;
*RDFACSUP(FCAP,R,SIMALL) = -0.5*ORD(SIMALL)/10 + 0.1;

 RDWPRI(C,SIMALL)        = 0;
 RDWPRI("HIVA-C",SIMALL) = 1.5*ORD(SIMALL)/10 - 0.1;




*L O O P FOR SOLVING MODEL=================================

LOOP(SIM$(ORD(SIM) = %run% - 1),

QBARSUP(F,R) = QBARSUP0(F,R)*(1 + RDFACSUP(F,R,SIM));
PBAREXP(C)   = PBAREXP0(C)*(1 + RDWPRI(C,SIM));
PBARIMP(C)   = PBARIMP0(C)*(1 + RDWPRI(C,SIM));

SOLVE CGEREG USING MCP;

 PFREP(F,R,SIM)    = PF.L(F,R);   
 PMREP(C,R,SIM)    = PM.L(C,R);  
 QAREP(R,A,T,SIM) = QA.L(A,T,R);
 QEXPREP(C,SIM)    = QEXP.L(C);  
 QHREP(C,R,SIM)    = QH.L(C,R);  
 QIREP(I,R,SIM)    = QI.L(I,R);  
 QIMPREP(C,SIM)    = QIMP.L(C);  
 QSREP(C,R,RP,SIM) = QS.L(C,R,RP); 
 QTREP(C,R,SIM)    = QT.L(C,R);  
 QXREP(C,R,SIM)    = QX.L(C,R);  
 REREP(SIM)        = RE.L;
 THGREP(SIM)       = THG.L;
 WALRASREP(SIM)    = WALRAS.L;
 YREP(R,SIM)       = Y.L(R);

 QBARSREP(F,R,SIM) = QBARSUP(F,R);
 PBAREXPREP(C,SIM) = PBAREXP(C);
 PBARIMPREP(C,SIM) = PBARIMP(C);


*End loop
 );


OPTION QAREP:3:1:1;


DISPLAY
 RDWPRI
 RDFACSUP
 ;



DISPLAY

 PBAREXPREP
 PBARIMPREP
 QBARSREP

 PFREP
 PMREP
 QAREP
 QEXPREP
 QHREP
 QIREP
 QIMPREP
 QSREP
 QTREP
 QXREP
 REREP
 THGREP
 WALRASREP
 YREP
 ;

