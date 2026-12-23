*! title: Joint Maximization under Uncertainty
*! source: MCPLIB, jmu/jmu
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of jmu/jmu.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The MCP of a joint maximization under uncertainty model (the NLP in nlp.gms,
* whose solve is commented out in MCPLIB).
* Its include files are folded in: SETUPJMU.TAB, MACROJMU.TAB, ABATEJMU.TAB, nlp.gms.
* Solver limits, solver selections and option files are commented out.
* --- begin nlp.gms (folded in from the MCPLIB file)
$TITLE   Joint Maximization under Uncertainty

* [testing repository: commented out, a solver selection or option file]
* option nlp = CONOPT;
* --- begin SETUPJMU.TAB (folded in from the MCPLIB file)
* SETUPJMU.TAB makes the appropriate set definitions for JMU.

SETS

         RG        REGIONS       /USA, OOECD, USSR, CHINA, ROW/

         YR        YEARS         / 1990*2200 /

         TP(YR)    TIME PERIODS (STARTING YEAR)
                    /1990, 2000, 2010, 2020, 2030, 2040,
                     2050, 2060, 2070, 2080, 2090, 2100,
                     2110, 2120, 2130, 2140, 2150, 2160,
                     2170, 2180, 2190, 2200/

         TRD       TRADABLE GOODS
                   /NUM, CRT/

         SW        STATES OF THE WORLD
                   /CAT, BAU/

         ITER0     USED FOR DISPLAY PURPOSES
                   /IT0*IT5/

         ITER(ITER0)   NEGISHI ITERATIONS
                       /IT1*IT5/;


ALIAS(R,RG);


SETS     PP(TP)     PROJECTION PERIODS (ALL PERIODS BUT THE BASE PERIOD)
         TBASE(TP)  BASE TIME PERIOD
         TLAST(TP)  LAST TIME PERIOD
         TPTC(TP)   PERIODS IN WHICH TERMINAL CONDITION APPLIES
                     /2100, 2110, 2120, 2130, 2140, 2150,
                      2160, 2170, 2180, 2190, 2200/;


PP(TP)    = YES$(ORD(TP) NE 1);
TBASE(TP) = YES$(ORD(TP) EQ 1);
TLAST(TP) = YES$(ORD(TP) EQ CARD(TP));


SETS
    EPP(TP)  EARLY PROJECTION PERIODS DURING WHICH UNCERTAINTY IS UNRESOLVED
                /2000, 2010, 2020/

    LPP(TP)  LATE PROJECTION PERIODS DURING WHICH UNCERTAINTY IS RESOLVED
                /2030, 2040, 2050, 2060, 2070, 2080, 2090, 2100, 2110,
                 2120, 2130, 2140, 2150, 2160, 2170, 2180, 2190, 2200/;


TABLE ST(* ,SW)       COMBINATIONS OF SW AND TP REQUIRING CONSTRAINTS

                     CAT   BAU

           1990             1
           2000             1

           2010             1
           2020             1
           2030       1     1
           2040       1     1
           2050       1     1

           2060       1     1
           2070       1     1
           2075       1     1
           2080       1     1
           2090       1     1
           2100       1     1

           2110       1     1
           2120       1     1
           2125       1     1
           2130       1     1
           2140       1     1
           2150       1     1

           2160       1     1
           2170       1     1
           2175       1     1
           2180       1     1
           2190       1     1
           2200       1     1  ;


TABLE FYR(*,*)   FIRST YEAR OF TIME PERIOD

                    FY

           1990    1990
           2000    2000

           2010    2010
           2020    2020
           2030    2030
           2040    2040
           2050    2050

           2060    2060
           2070    2070
           2075    2075
           2080    2080
           2090    2090
           2100    2100

           2110    2110
           2120    2120
           2125    2125
           2130    2130
           2140    2140
           2150    2150

           2160    2160
           2170    2170
           2175    2175
           2180    2180
           2190    2190
           2200    2200;


PARAMETERS
           NYPER(TP)       NUMBER OF YEARS IN A GIVEN PERIOD - FORWARD DIFF
           TE(TP)          YEARS ELAPSED SINCE BEGINNING OF FIRST PERIOD;


LOOP(TBASE,
     TE(TP) = FYR(TP,"FY") - FYR(TBASE, "FY")
    );


NYPER(TP) = TE(TP+1) - TE(TP);
NYPER(TP)$(ORD(TP) EQ CARD(TP)) = NYPER(TP-1);
* --- end SETUPJMU.TAB

PARAMETERS
     UDR(RG,TP)         UTILITY DISCOUNT RATE FOR PERIOD TP
     UDF(RG,TP)         UTILITY DISCOUNT FACTOR FOR PERIOD TP
     UDFSUM(RG)         UDF NORMALIZING CONSTANT
     L(RG,TP)           CURRENT LABOR FORCE (EFFICIENCY UNITS)
     GDP(RG)            INITIAL GDP ($ TRILLIONS)
     KGDP(RG)           INITIAL CAPITAL-GDP RATIO

     ACQ(RG,TP)         ABATEMENT COST PARAMETER - QUADRATIC
     ACB(RG,TP)         ABATEMENT COST PARAMETER - BACKSTOP

     DEPR(RG)           ANNUAL DEPRECIATION RATE OF CAPITAL
     KSUR(TP,RG)        CAPITAL SURVIVAL FACTOR

     KPVS(RG)           CAPITAL VALUE SHARE OF GDP
     LBVS(RG)           LABOR VALUE SHARE OF GDP

     NW(RG)             NEGISHI WEIGHTS
     GROW(TP,RG)        ANNUAL LABOR FORCE GROWTH RATE
     A(RG)              PRODUCTION FUNCTION SCALE FACTOR

     I0(RG)             INITIAL INVESTMENT
     C0(RG)             INITIAL CONSUMPTION
     K0(RG)             INITIAL CAPITAL
     Y0(RG)             INITIAL GDP;


* --- begin MACROJMU.TAB (folded in from the MCPLIB file)
* MACROJMU.TAB assigns values to all parameters (except for abatement costs)

TABLE P(RG,SW)  REGIONAL PROBABILITIES OF EACH STATE OF THE WORLD

         CAT    BAU

USA      0.5    0.5
OOECD    0.5    0.5
USSR     0.5    0.5
CHINA    0.5    0.5
ROW      0.5    0.5 ;

TABLE ZCAT(RG,SW)  REGIONAL CATASTROPHIC CUM. EMISSIONS LEVEL - BILLION TONS

         CAT    BAU

USA     2000    INF
OOECD   2000    INF
USSR    2000    INF
CHINA   2000    INF
ROW     2000    INF ;


TABLE MACRO(*, RG)  MACROECONOMIC AND OTHER PARAMETERS

         USA     OOECD     USSR     CHINA    ROW

GDP      5.60    10.20     2.68     1.10     3.34
KGDP     2.4      2.8      3.0      3.0      3.0
DEPR     0.05     0.05     0.05     0.05     0.05
KPVS     0.24     0.28     0.30     0.30     0.30 ;

$ONTEXT

Terminology and sources used in MACRO table:

GDP    INITIAL GDP - TRILLION $
KGDP   INITIAL CAPITAL-GDP RATIO
DEPR   ANNUAL DEPRECIATION RATE OF CAPITAL
KPVS   CAPITAL'S VALUE SHARE IN COBB-DOUGLAS PRODUCTION FUNCTION

$OFFTEXT


SCALARS
   DECR  ANNUAL DECLINE RATE ON GLOBAL EMISSIONS     / 0.02 /
   EXPR  ANNUAL EXPANSION RATE ON GLOBAL EMISSIONS   / 0.02 /;


* After resolution of uncertainty, if in BAU, there is no longer a
* restriction on regional shares of global emissions, so the share
* values are irrelevant at this point.


*These shares are proportional to 1990 carbon emissions.

TABLE SH(*,RG)  SHARES IN GLOBAL CARBON EMISSIONS

          USA     OOECD   USSR    CHINA   ROW

2000      0.24    0.23    0.17    0.11    0.25

2010      0.24    0.23    0.17    0.11    0.25
2020      0.24    0.23    0.17    0.11    0.25
2030      0.24    0.23    0.17    0.11    0.25
2040      0.24    0.23    0.17    0.11    0.25
2050      0.24    0.23    0.17    0.11    0.25

2060      0.24    0.23    0.17    0.11    0.25
2070      0.24    0.23    0.17    0.11    0.25
2075      0.24    0.23    0.17    0.11    0.25
2080      0.24    0.23    0.17    0.11    0.25
2090      0.24    0.23    0.17    0.11    0.25
2100      0.24    0.23    0.17    0.11    0.25

2110      0.24    0.23    0.17    0.11    0.25
2120      0.24    0.23    0.17    0.11    0.25
2125      0.24    0.23    0.17    0.11    0.25
2130      0.24    0.23    0.17    0.11    0.25
2140      0.24    0.23    0.17    0.11    0.25
2150      0.24    0.23    0.17    0.11    0.25

2160      0.24    0.23    0.17    0.11    0.25
2170      0.24    0.23    0.17    0.11    0.25
2175      0.24    0.23    0.17    0.11    0.25
2180      0.24    0.23    0.17    0.11    0.25
2190      0.24    0.23    0.17    0.11    0.25
2200      0.24    0.23    0.17    0.11    0.25  ;


TABLE PGROW(*,RG)  POTENTIAL GDP GROWTH RATES - ANNUAL PERCENT

          USA     OOECD   USSR    CHINA   ROW

1990      2.50    2.70    2.50    4.50    3.75
2000      2.00    2.00    2.00    4.00    3.30

2010      2.00    2.00    2.00    4.00    3.30
2020      1.75    1.75    1.75    3.75    3.05
2030      1.50    1.50    1.50    3.50    2.80
2040      1.50    1.50    1.50    3.50    2.80
2050      1.25    1.25    1.25    3.26    2.56

2060      1.15    1.15    1.15    3.16    2.45
2070      1.05    1.05    1.05    3.05    2.34
2075      1.00    1.00    1.00    3.00    2.29
2080      0.96    1.00    1.00    2.90    2.23
2090      0.88    1.00    1.00    2.70    2.12
2100      0.80    1.00    1.00    2.50    2.00

2110      0.76    0.96    1.00    2.30    2.00
2120      0.72    0.92    1.00    2.10    2.00
2125      0.70    0.90    1.00    2.00    2.00
2130      0.68    0.88    1.00    1.90    2.00
2140      0.64    0.84    1.00    1.70    2.00
2150      0.60    0.80    1.00    1.50    2.00

2160      0.56    0.76    1.00    1.30    2.00
2170      0.52    0.72    1.00    1.10    2.00
2175      0.50    0.70    1.00    1.00    2.00
2180      0.50    0.70    1.00    1.00    2.00
2190      0.50    0.70    1.00    1.00    2.00
2200      0.50    0.70    1.00    1.00    2.00  ;


TABLE ZBASE(*,*)  BAU CARBON EMISSIONS LEVELS

             USA        OOECD      USSR       CHINA      ROW        WORLD

1990         1.430      1.375      1.055      0.641      1.502      6.003
2000         1.648      1.880      1.115      0.772      1.810      7.225

2010         1.817      2.274      1.133      0.907      2.179      8.311
2020         2.115      2.765      1.137      1.190      2.695      9.902
2030         2.418      3.055      1.029      1.446      3.349     11.298
2040         3.076      3.016      1.221      1.891      4.237     13.441
2050         3.087      3.480      1.098      2.497      4.924     15.085

2060         3.015      3.460      0.928      3.389      6.399     17.191
2070         2.943      3.441      0.757      4.282      7.874     19.296
2075         2.907      3.431      0.672      4.728      8.611     20.349
2080         2.850      3.382      0.633      5.451      9.522     21.838
2090         2.735      3.285      0.556      6.898     11.343     24.817
2100         2.620      3.187      0.479      8.345     13.165     27.796

2110         2.054      2.816      0.398      9.808     14.613     29.689
2120         1.487      2.445      0.317     11.271     16.061     31.582
2125         1.204      2.260      0.277     12.003     16.785     32.529
2130         1.040      2.163      0.277     12.543     15.786     31.808
2140         0.711      1.970      0.276     13.623     13.787     30.367
2150         0.382      1.776      0.276     14.703     11.788     28.925

2160         0.290      1.307      0.276     14.313     11.245     27.432
2170         0.199      0.838      0.276     13.924     10.702     25.939
2175         0.153      0.604      0.276     13.729     10.431     25.193
2180         0.140      0.547      0.276     13.541      9.773     24.277
2190         0.115      0.432      0.276     13.164      8.458     22.445
2200         0.090      0.318      0.276     12.787      7.142     20.613 ;
* --- end MACROJMU.TAB
* --- begin ABATEJMU.TAB (folded in from the MCPLIB file)
* ABATEJMU.TAB computes the abatement cost parameters

TABLE AQPER(*,*)  MAXIMUM LEVEL OF QUADRATIC ABATEMENT - PERCENTAGE OF BAU

          USA       OOECD     USSR      CHINA     ROW

2000     16.312    22.412    19.045    22.725    15.569
2010     29.837    33.134    27.452    33.781    28.295
2020     41.252    41.934    34.014    42.520    38.444
2030     50.557    48.810    38.731    48.941    46.018
2040     57.753    53.763    41.604    53.045    51.016
2050     62.839    56.793    42.631    54.831    53.437
2060     65.815    57.900    41.814    54.300    53.282
2070     66.682    57.084    39.151    51.451    50.551
2075     67.115    56.676    37.820    50.026    49.185
2080     65.439    54.345    34.644    46.284    45.244
2090     62.087    49.684    28.292    38.800    37.361
2100     56.625    43.099    20.094    28.999    26.901
2110     56.625    43.099    20.094    28.999    26.901
2120     56.625    43.099    20.094    28.999    26.901
2125     56.625    43.099    20.094    28.999    26.901
2130     56.625    43.099    20.094    28.999    26.901
2140     56.625    43.099    20.094    28.999    26.901
2150     56.625    43.099    20.094    28.999    26.901
2160     56.625    43.099    20.094    28.999    26.901
2170     56.625    43.099    20.094    28.999    26.901
2175     56.625    43.099    20.094    28.999    26.901
2180     56.625    43.099    20.094    28.999    26.901
2190     56.625    43.099    20.094    28.999    26.901
2200     56.625    43.099    20.094    28.999    26.901  ;


ACB(RG,PP) = 0.2;

ACQ(RG,PP) = (0.5*ACB(RG,PP)) / (0.01*AQPER(PP,RG)*ZBASE(PP,RG));

DISPLAY ACQ;
* --- end ABATEJMU.TAB

GDP(RG)       = MACRO("GDP",RG);
KGDP(RG)      = MACRO("KGDP",RG);
DEPR(RG)      = MACRO("DEPR",RG);
KPVS(RG)      = MACRO("KPVS",RG);
GROW(TP,RG)   = PGROW(TP,RG)/100;

KSUR(TP,RG)   = (1-DEPR(RG))**NYPER(TP);
LBVS(RG)      = 1 - KPVS(RG);

NW(RG)        = GDP(RG) / SUM(R, GDP(R));


UDF(RG,TBASE)  = 1;
L(RG,TBASE)    = 1;

UDR(RG,TP) =  KPVS(RG)/KGDP(RG) - DEPR(RG) - GROW(TP,RG);

LOOP(TP,
     L(RG,TP+1)      = L(RG,TP)*(1 + GROW(TP,RG))**NYPER(TP) ;
     UDF(RG,TP+1)    = UDF(RG,TP)*(1 - UDR(RG,TP))**NYPER(TP) ;
    );

UDF(RG,TLAST) = UDF(RG,TLAST) /
                          ( 1 - (1 - UDR(RG,TLAST))**NYPER(TLAST) );

UDFSUM(RG)     =  SUM(PP, UDF(RG,PP));
UDF(RG,TBASE)  =  0.0;
UDF(RG,PP)     =  UDF(RG,PP)/UDFSUM(RG);

DISPLAY UDF;


K0(RG) = KGDP(RG)*GDP(RG);

LOOP(TBASE,
     I0(RG) =   K0(RG) * (GROW(TBASE,RG) + DEPR(RG));
    );

C0(RG)  =  GDP(RG) - I0(RG);
Y0(RG)  =  GDP(RG);

A(RG)= Y0(RG)/(K0(RG)**KPVS(RG));

PARAMETER PROB(RG,TP,SW);  

PROB(RG,PP,SW) = P(RG,SW);
PROB(RG,PP,"BAU")$(NOT ST(PP,"CAT")) = 1;
PROB(RG,PP,SW)$(NOT ST(PP,SW)) = 0;

POSITIVE VARIABLES
    K(RG,TP,SW)         CAPITAL STOCK - TRILLION $
    C(RG,TP,SW)         CONSUMPTION - TRILLION $
    I(RG,TP,SW)         INVESTMENT - TRILLION $
    Y(RG,TP,SW)         CONVENTIONAL GDP - TRILLION $

    AQ(RG,TP,SW)        QUADRATIC ABATEMENT LEVEL - BILLION TONS
    AB(RG,TP,SW)        BACKSTOP ABATEMENT LEVEL - BILLION TONS

    Z(RG,TP,SW)         REGIONAL CARBON EMISSIONS - BILLION TONS
    ZG(TP,SW)           GLOBAL CARBON EMISSIONS - BILLION TONS
    ZC(TP,SW)           GLOBAL CUMULATIVE CARBON EMISSIONS - BILLION TONS;

VARIABLE
    NWEL                NEGISHI WELFARE;

EQUATIONS
    CAPACCUM(RG,TP,SW)  CAPITAL ACCUMULATION
    TC(RG,TP,SW)        TERMINAL CONDITION ON INVESTMENT
    PRODT(RG,TP,SW)     COBB-DOUGLAS PRODUCTION FUNCTION
    GG(TP,SW)           GREEN GDP ALLOCATION
    EMIS(RG,TP,SW)         REGIONAL EMISSIONS DEFINITION
    DECE(TP,SW)         DECLINE CONSTRAINT ON GLOBAL EMISSIONS
    EXPE(TP,SW)         EXPANSION CONSTRAINT ON GLOBAL EMISSIONS
    CUME(TP,SW)         CUMULATIVE GLOBAL CARBON EMISSIONS
    RGEM(TP,SW)         GLOBAL EMISSIONS ACCOUNTING

    NWELDF              NEGISHI WELFARE OBJECTIVE FUNCTION;


* BRANCH(TP,SSW,SW) = YES IF STATE SSW PRECEDES STATE SW IN PERIOD TP

ALIAS (SW,SSW)
SET BRANCH(TP,SSW,SW);	

BRANCH(TP,SW,SW) = YES$ST(TP,SW);
BRANCH("2020","BAU","CAT") = YES;

*.PK(RG,TP+1,SW)
CAPACCUM(RG,TP+1,SW)$ST(TP+1,SW)..

   KSUR(TP,RG) * SUM(SSW$BRANCH(TP,SSW,SW),K(RG,TP,SSW))

   + .5 * (NYPER(TP) * KSUR(TP,RG) * SUM(SSW$BRANCH(TP,SSW,SW),I(RG,TP,SSW)) + 

	   NYPER(TP+1) * I(RG,TP+1,SW))   =E=  K(RG,TP+1,SW);

*.PTC(RG,TPTC,SW)
TC(RG,TPTC,SW)$ST(TPTC,SW)..
     I(RG,TPTC,SW)  =G=  (GROW(TPTC,RG) + DEPR(RG)) * K(RG,TPTC,SW);

*.PY(RG,PP,SW)
PRODT(RG,PP,SW)$ST(PP,SW)..
     A(RG) * (K(RG,PP,SW)**KPVS(RG)) * (L(RG,PP)**LBVS(RG)) =E= Y(RG,PP,SW);

*.PG(PP,SW)
GG(PP,SW)$ST(PP,SW)..
   SUM(RG, (1 - POWER((ZC(PP,SW)/ZCAT(RG,SW)),2)) * Y(RG,PP,SW))  =E=
   SUM(RG, C(RG,PP,SW) + I(RG,PP,SW) 
    + ACQ(RG,PP)*(AQ(RG,PP,SW)**2) + ACB(RG,PP)*AB(RG,PP,SW));

*	We need to account for regional emissions in order to
*	impose a lower bound of zero:

*.PEMIS(RG,PP,SW)
EMIS(RG,PP,SW)$ST(PP,SW)..
     Z(RG,PP,SW)  =E=  ZBASE(PP,RG) - AQ(RG,PP,SW) - AB(RG,PP,SW);

*.PDEC(TP,SW)
DECE(TP+1,SW)$ST(TP+1,SW)..
     ZG(TP+1,SW) =G= ((1 - DECR)**NYPER(TP)) 
			* SUM(SSW$BRANCH(TP,SSW,SW), ZG(TP,SSW));

*.PEXP(TP,SW)
EXPE(TP+1,SW)$ST(TP+1,SW)..
   ((1 + EXPR)**NYPER(TP)) * SUM(SSW$BRANCH(TP,SSW,SW), ZG(TP,SSW))
    =G= ZG(TP+1,SW);

*.PZG(PP,SW)
RGEM(PP,SW)$ST(PP,SW)..
     ZG(PP,SW) =E= SUM(RG, Z(RG,PP,SW));

*.PZC(PP,SW)
CUME(TP+1,SW)$ST(TP+1,SW)..
     ZC(TP+1,SW)  =E=  SUM(SSW$BRANCH(TP,SSW,SW),ZC(TP,SSW)) + 
	(0.5*NYPER(TP)  *SUM(SSW$BRANCH(TP,SSW,SW),ZG(TP,SSW)) +
	 0.5*NYPER(TP+1)*ZG(TP+1,SW));

NWELDF..
     NWEL  =E=  -1000*1000*SUM(RG, NW(RG) *
		SUM((SW,PP)$ST(PP,SW), PROB(RG,PP,SW) * UDF(RG,PP) * 
			LOG(C(RG,PP,SW)/(L(RG,PP)*C0(RG)))));

MODEL  JMU  /ALL/;

* [testing repository: commented out, a solver selection or option file]
* JMU.OPTFILE = 1;

* The following fixes the variables in the base year

K.FX(RG,TBASE,SW)   =  K0(RG);
Y.FX(RG,TBASE,SW)   =  Y0(RG);
C.FX(RG,TBASE,SW)   =  C0(RG);
I.FX(RG,TBASE,SW)   =  I0(RG);
ZG.FX(TBASE,SW)     =  SUM(RG, ZBASE(TBASE,RG));
ZC.FX(TBASE,SW)     =  0;

* The following bounds help to avoid nasty program calls.

K.LO(RG,PP,SW)  =  K0(RG);
Y.LO(RG,PP,SW)  =  Y0(RG);
C.LO(RG,PP,SW)  =  C0(RG);
I.LO(RG,PP,SW)  =  I0(RG);
ZC.LO(PP,SW)    =  1.0;
ZC.UP(PP,SW)    =  0.95*SMIN(RG, ZCAT(RG,SW));

*	Omit variables for periods in which a given state of 
*	the world is inactive:

K.FX(RG,TP,SW)$(NOT ST(TP,SW))   =  0;
Y.FX(RG,TP,SW)$(NOT ST(TP,SW))   =  0;
C.FX(RG,TP,SW)$(NOT ST(TP,SW))   =  0;
I.FX(RG,TP,SW)$(NOT ST(TP,SW))   =  0;
AQ.FX(RG,TP,SW)$(NOT ST(TP,SW))  =  0;
AB.FX(RG,TP,SW)$(NOT ST(TP,SW))  =  0;
ZG.FX(TP,SW)$(NOT ST(TP,SW))     =  0;
ZC.FX(TP,SW)$(NOT ST(TP,SW))     =  0;

AQ.FX(RG,TBASE,SW)  =  0;
AB.FX(RG,TBASE,SW)  =  0;

* The following bounds avoid irregularities in emissions trajectories
* due to scaling late in the horizon.

AQ.FX(RG,TP,"BAU")$(ORD(TP) GE 15)  =  0;
AB.FX(RG,TP,"BAU")$(ORD(TP) GE 15)  =  0;

* [testing repository: commented out, a solver limit]
* JMU.ITERLIM = 10000;
* JMU.WORKSPACE = 5;
* OPTION NLP=CONOPT;
* SOLVE JMU MINIMIZING NWEL USING NLP;
* --- end nlp.gms

EQUATION
    OPT_K(RG,TP,SW)         CAPITAL STOCK - TRILLION $
    OPT_Y(RG,TP,SW)         CONVENTIONAL GDP - TRILLION $
    OPT_C(RG,TP,SW)         CONSUMPTION - TRILLION $
    OPT_I(RG,TP,SW)         INVESTMENT - TRILLION $
    OPT_AQ(RG,TP,SW)        QUADRATIC ABATEMENT LEVEL - BILLION TONS
    OPT_AB(RG,TP,SW)        BACKSTOP ABATEMENT LEVEL - BILLION TONS
    OPT_Z(RG,TP,SW)         REGIONAL CARBON EMISSIONS - BILLION TONS
    OPT_ZG(TP,SW)           GLOBAL CARBON EMISSIONS - BILLION TONS
    OPT_ZC(TP,SW)           GLOBAL CUMULATIVE CARBON EMISSIONS - BILLION TONS

POSITIVE
VARIABLE
    PK(RG,TP,SW)
    PTC(RG,TP,SW)
    PY(RG,TP,SW)
    PG(TP,SW)
    PEMIS(RG,TP,SW)
    PDEC(TP,SW)
    PEXP(TP,SW)
    PZG(TP,SW)
    PZC(TP,SW);


OPT_K(RG,TP,SW)$ST(TP,SW)..
	PK(RG,TP,SW) + ((GROW(TP,RG)+DEPR(RG))*PTC(RG,TP,SW))$TPTC(TP)
	=G= PY(RG,TP,SW) * 
	A(RG) * KPVS(RG) * K(RG,TP,SW)**(KPVS(RG)-1) * L(RG,TP)**LBVS(RG)
	+ KSUR(TP,RG)* SUM(SSW$BRANCH(TP,SW,SSW),PK(RG,TP+1,SSW));

OPT_Y(RG,PP,SW)$ST(PP,SW)..
	PY(RG,PP,SW) =G= PG(PP,SW) * (1 - POWER((ZC(PP,SW)/ZCAT(RG,SW)),2));

OPT_C(RG,PP,SW)$ST(PP,SW)..
	C(RG,PP,SW)*PG(PP,SW) =G= 1000*1000*NW(RG)*PROB(RG,PP,SW)*UDF(RG,PP);

OPT_I(RG,TP,SW)$(ST(TP,SW)$PP(TP))..
	PG(TP,SW) =G= PTC(RG,TP,SW)$TPTC(TP) + 0.5*NYPER(TP)*PK(RG,TP,SW)
	+ SUM(SSW$BRANCH(TP,SW,SSW),0.5*NYPER(TP)*KSUR(TP,RG)*PK(RG,TP+1,SSW));

OPT_AQ(RG,PP,SW)$ST(PP,SW)..
	PG(PP,SW) * ACQ(RG,PP) * 2 * AQ(RG,PP,SW) =G= PEMIS(RG,PP,SW);

OPT_AB(RG,PP,SW)$ST(PP,SW)..
	PG(PP,SW) * ACB(RG,PP) =G= PEMIS(RG,PP,SW);


OPT_Z(RG,PP,SW)$ST(PP,SW)..
	PZG(PP,SW) =G= PEMIS(RG,PP,SW);

OPT_ZG(TP,SW)$(ST(TP,SW)$PP(TP))..
	SUM(SSW$BRANCH(TP,SW,SSW), ((1-DECR)**NYPER(TP))*PDEC(TP+1,SSW))
	+ PEXP(TP,SW)
	+ 0.5*NYPER(TP)*SUM(SSW$BRANCH(TP,SW,SSW),PZC(TP+1,SSW)) 
	+ 0.5*NYPER(TP)*PZC(TP,SW)
	=G= PDEC(TP,SW) + PZG(TP,SW) + 
	SUM(SSW$BRANCH(TP,SW,SSW),((1+EXPR)**NYPER(TP))*PEXP(TP+1,SSW));

OPT_ZC(TP,SW)$(ST(TP,SW)$PP(TP))..
	PG(TP,SW) * 2 * ZC(TP,SW) *
	SUM(RG,Y(RG,TP,SW) / (ZCAT(RG,SW)*ZCAT(RG,SW))) +
	SUM(SSW$BRANCH(TP,SW,SSW), PZC(TP+1,SSW)) =G= PZC(TP,SW);

PK.FX(RG,TBASE,SW) = 0;

MODEL JMU_MCP /	CAPACCUM.PK,
		TC.PTC,
		PRODT.PY,
		GG.PG,
		EMIS.PEMIS,
		DECE.PDEC,
		EXPE.PEXP,
		RGEM.PZG,
		CUME.PZC,
		OPT_K.K,
		OPT_Y.Y,
		OPT_C.C,
		OPT_I.I,
		OPT_AQ.AQ,
		OPT_AB.AB,
		OPT_Z.Z,
		OPT_ZG.ZG,
		OPT_ZC.ZC /;

$ONTEXT
    PK.L(RG,TP,SW) = CAPACCUM.M(RG,TP,SW);
    PTC.L(RG,TPTC,SW) = TC.M(RG,TPTC,SW);
    PY.L(RG,TP,SW) = PRODT.M(RG,TP,SW);
    PG.L(TP,SW) = GG.M(TP,SW);
    PEMIS.L(RG,TP,SW) = EMIS.M(RG,TP,SW);
    PDEC.L(TP,SW) = DECE.M(TP,SW);
    PEXP.L(TP,SW) = EXPE.M(TP,SW);
    PZG.L(TP,SW) = RGEM.M(TP,SW);
    PZC.L(TP,SW) = CUME.M(TP,SW);
$OFFTEXT
    PY.FX(RG,TBASE,SW) = 0;

* [testing repository: commented out, a solver limit]
* JMU_MCP.ITERLIM = 15000;
OPTION SEED=1001;
*.PG.L(TP,SW) = UNIFORM(0.9,1.1)*GG.M(TP,SW);
SOLVE JMU_MCP USING MCP;
