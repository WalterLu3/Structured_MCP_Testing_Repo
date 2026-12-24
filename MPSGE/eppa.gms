*! title: The MIT Emission Projection and Policy Analysis (EPPA) Model -- Ver 1.0
*! source: MCPLIB, eppa/eppa
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of eppa/eppa.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the MIT EPPA model (Emissions Prediction and Policy Analysis), as in MCPLIB (comments below).
* The solves are instances: the file runs as in MCPLIB up to the selected solve, earlier
* solves included (they give it its starting point), and stops after it.
* MCPLIB runs eppa.gms and then solve.gms, restarting from it, with the case file eppa.cas
* ($include bau.cas, the business-as-usual case) written by its run script; here they are one
* file.
* Its include files are folded in (bmkdata.gms, backstop.gms, growth.gms).
* The benchmark check (a solve with iterlim = 0) is commented out.
* The calibration MCP (CALIB, in bmkdata.gms) computes data and is kept; it is not an
* instance. The periods solved in sequence are the instances, each starting from the one
* before.
* Solver limits and option files are commented out.
* Instances, selected with --run (default 1):
*   run=1  period 1985
*   run=2  period 1990
*   run=3  period 1995
*   run=4  period 2000
*   run=5  period 2005
*   run=6  period 2010
*   run=7  period 2015
*   run=8  period 2020
$if not set run $set run 1
$ifE (%run%<1)or(%run%>8) $abort --run must be between 1 and 8
scalar instance_ 'solves done (testing repository: --run selects the instance)' /0/;
*==file eppa.gms  --- GAMS source code

$TITLE The MIT Emission Projection and Policy Analysis (EPPA) Model -- Ver 1.0

$STITLE   Units: Economic data is B. 1985 US$, Energy is TJ, and CO2 is M.Tons

$ontext
===============================================================================

       The EPPA (Emission Projection and Policy Analysis) Model

     MIT Joint Program on the Science and Policy of Global Change

Zili Yang, Richard Eckaus, A. Denny Ellerman, Henry Jacoby, Thomas Rutherford

               Originally based on the OECD Green Model

                    Current Version: August, 1995


 This file (EPPA.GMS) contains GAMS source code which: 

        (i)   Checks benchmark consistency
        (ii)  Produces parameters used in model specification.
        (iii) Defines the core model structure using MPS/GE functions.
        (iv)  Generates the benchmark to verify consistency.

===============================================================================
$offtext

*=====================================================================
*       Read the benchmark dataset:

* --- begin bmkdata.gms (folded in from the MCPLIB file)
*==file bmkdata.gms  --- GAMS source code

$ontext

===============================================================================
       The EPPA (Emission Projection and Policy Analysis) Model

     MIT Joint Program on the Science and Policy of Global Change

Zili Yang, Richard Eckaus, A. Denny Ellerman, Henry Jacoby, Thomas Rutherford

               Originally based on the OECD Green Model

                    Current Version: August, 1995

                 All data is in billions of 1985 US$.


This file (BMKDATA.GMS) contains benchmark data parameters and tables.  

===============================================================================

$offtext

* ============================================================================
*       Define the principal sets which underly this dataset and model:

SETS

     R   Regions /
                USA     United States, 
                JPN     Japan, 
                EEC     European Union, 
                OOE     Other OECD countries, 
                EEX     Energy-exporting countries,   
                CHN     China (PRC), 
                FSU     Former Soviet Union, 
                IND     India, 
                EET     Eastern European Transition Economies, 
                DAE     Dynamic Asian economies,
                BRA     Brazil, 
                ROW     Rest of world/,

        I       Commodities in the model /

                AGRIC    Agricultural goods, 
                COAL     Hard and soft coal, 
                OIL      Crude oil, 
                GAS      Natural gas, 
                REFOIL   Refined oil, 
                ELEC     Electricity, 
                ENERINT  Energy intensive manufactures, 
                OTHERIND Other industries and services/

        E(I)    Energy commodities      /COAL, OIL, GAS, REFOIL, ELEC/,

        NE(I)   Non-energy commodities

        OIL(I)  Identifies crude oil    /OIL/,

        GAS(I)  Identifies natural gas  /GAS/,

        X(I)    Exhaustible resources   /OIL, GAS/,

        C       Goods entering final demand /

                FOODBEV         Food and beverages, 
                ENERGY          Energy (oil - gas - coal - electric, 
                TRNSPCOMM       Transportation and communication, 
                OTHER           Other consumer goods and services /

        T       Time periods covered by the model
                /1985, 1990, 1995, 2000, 2005, 2010, 2015, 2020, 
                 2025, 2030, 2035, 2040, 2045, 2050, 2055, 2060, 
                 2065, 2070, 2075, 2080, 2085, 2090, 2095, 2100/;

*       Define the set of non-energy goods --- this set is dynamic
*       so it may not be used for declarations:

NE(I) = YES$(NOT E(I));

* ============================================================================
*       Install some numeric parameters which will be helpful for 
*       calculations involving years:

SCALAR          BYEAR   Numerical date of the base year;
PARAMETER       YEAR(T) Numerical date of a given period
                YRS(T)  Number of years which have elapsed to given period;

        BYEAR   = 1985;
        YEAR(T) = BYEAR + 5 * (ORD(T) - 1);
        YRS(T)  = YEAR(T) - BYEAR;

*=====================================================================
*       Set up some additional names which can be used to reference
*       these sets:

ALIAS (I,J,G), (C,CC), (R,RR);

*=====================================================================
*       Here are all the parameters declared in this file, sorted
*       into alphabetical order.  All data is in billions of 1985 US$.

PARAMETER
        CONS0(R,C)      Benchmark consumer demand 
        CONVRATE(R,G,*) Reserves conversion rates for oil and gas 
        DEPREC0(R)      Benchmark regional depreciation 
        ES0(R,I)        Benchmark exports 
        ETA(R,*)        Income elasticities of demand 
        ETAF(R,G)       Supply elasticities for fixed factors 
        EXTRATE(R,X)    Reserve extraction rates for oil and gas 
        FFACTD0(R,I)    Benchmark sectoral returns to fixed factor 
        KAPD0(R,I)      Benchmark sectoral returns to capital 
        KAPDG0(R)       Benchmark government capital demand 
        KSTOCK0(R)      Benchmark capital stock (determines ROR) 
        LABD0(R,I)      Benchmark sectoral wage payments 
        LABDG0(R)       Benchmark government labor demand 
        PTXY0(R,I)      Benchmark indirect tax revenue 
        RES0ADJ(R,X)    Adjustment for base year oil and gas reserves 
        RES0YTF(R,X)    Base year reserves to yet-to-find ratio 
        SAVF0(R)        Benchmark net foreign savings 
        SAVG0(R)        Benchmark government saving 
        SAVH0(R)        Benchmark household savings 
        STXY0(R,I)      Benchmark sales tax revenue 
        TARY0(R,I)      Benchmark tariff revenue 
        TAXH0(R)        Benchmark household (income) tax payments 
        TRG0(R)         Benchmark government transfer to household 
        WTFLOW0(R,R,I)  Benchmark bilateral trade 
        XDC0(R,I,C)     Benchmark consumer demand matrix (domestic) 
        XDG0(R,I)       Benchmark government demand for domestic goods 
        XDI0(R,I)       Benchmark investment demand for domestic goods 
        XDP0(R,I,J)     Benchmark intermediate demand for domestic goods
        XDST0(R,I)      Benchmark stock demand for domestic goods
        XM0(R,I)        Benchmark imports
        XMC0(R,I,C)     Benchmark consumer demand matrix (imported)
        XMG0(R,I)       Benchmark government demand for imported goods
        XMI0(R,I)       Benchmark investment demand for imported goods
        XMP0(R,I,J)     Benchmark intermediate demand for imported goods
        XMST0(R,I)      Benchmark stock demand for imported goods
        XP0(R,I)        Benchmark production;

*=====================================================================
*       The data starts here:

PARAMETER  TAXH0(R)     Benchmark household (income) tax payments /
USA                                          8.10410827E+02
JPN                                          2.71791212E+02
EEC                                          5.52942618E+02
OOE                                          2.15674252E+02
EEX                                          1.15561401E+02
CHN                                          7.98931300E+01
FSU                                          3.38481512E+02
IND                                          5.45756800E+00
EET                                          1.15774642E+02
DAE                                          1.89385680E+01
BRA                                          2.67372210E+01
ROW                                          3.45346020E+01
/
PARAMETER  SAVH0(R)     Benchmark household savings /
USA                                          2.37461370E+02
JPN                                          2.39572198E+02
EEC                                          3.22630327E+02
OOE                                          1.29225373E+02
EEX                                          2.17304104E+02
CHN                                          9.22947120E+01
FSU                                          2.20313323E+02
IND                                          2.34078120E+01
EET                                          5.45272110E+01
DAE                                          5.64427620E+01
BRA                                          2.63195330E+01
ROW                                          1.00484642E+02
/
PARAMETER  DEPREC0(R)   Benchmark regional depreciation /
USA                                          5.03300000E+02
JPN                                          1.82267125E+02
EEC                                          2.97101299E+02
OOE                                          1.08071774E+02
EEX                                          1.12414508E+02
CHN                                          4.31561900E+01
FSU                                          9.41556120E+01
IND                                          1.81346290E+01
EET                                          2.61659100E+01
DAE                                          2.74760990E+01
BRA                                          1.87390960E+01
ROW                                          6.00717540E+01
/
PARAMETER  TRG0(R) Benchmark government transfers to household /
USA                                          4.65626987E+02
JPN                                          2.30024679E+02
EEC                                          4.21231952E+02
OOE                                          1.67684114E+02
CHN                                          2.45849900E+00
FSU                                          2.40263777E+02
IND                                          5.69922000E-01
EET                                          7.69088130E+01
DAE                                          1.32099390E+01
ROW                                          1.43457820E+01
/
PARAMETER  LABDG0(R)    Benchmark government labor demand /
EEC                                          4.89668820E+01
OOE                                          7.24049020E+01
EEX                                          7.38365500E+00
FSU                                          4.72125400E+01
/
PARAMETER  KAPDG0(R)    Benchmark government capital demand /
EEC                                          4.66951000E-01
OOE                                          6.88067900E+00
EEX                                          4.03860000E-02
FSU                                          2.37025500E+01
/
PARAMETER  SAVG0(R)     Benchmark government saving /
USA                                          1.70027460E+02
JPN                                          4.94313800E+00
EEC                                          1.16185686E+02
OOE                                          3.89122520E+01
EEX                                          3.34068940E+01
CHN                                          1.34439040E+01
FSU                                          1.59606788E+02
IND                                          8.45118500E+00
EET                                          2.08097320E+01
DAE                                          5.06432800E+00
BRA                                          2.10610400E+00
ROW                                          2.46512450E+01
/
PARAMETER  SAVF0(R)     Benchmark net foreign savings /
USA                                          7.28350900E+01
JPN                                         -4.77759440E+01
EEC                                         -1.36423190E+01
OOE                                         -1.31042260E+01
EEX                                         -2.90954320E+01
CHN                                          3.10173340E+01
FSU                                          3.04371780E+01
IND                                          6.31777900E+00
EET                                          5.79726800E+00
DAE                                         -8.56025200E+00
BRA                                         -1.04161430E+01
ROW                                         -2.38103320E+01
/
PARAMETER  KSTOCK0(R)   Benchmark capital stock (determines ROR) /
USA                                          1.03987728E+04
JPN                                          3.09684025E+03
EEC                                          7.98583783E+03
OOE                                          2.26351051E+03
EEX                                          3.21543061E+03
CHN                                          1.49521345E+03
FSU                                          1.35794010E+03
IND                                          5.71543916E+02
EET                                          6.54504544E+02
DAE                                          8.54223838E+02
BRA                                          5.51391411E+02
ROW                                          1.88480671E+03
/
PARAMETER LABD0(R,I)    Benchmark sectoral wage payments /
USA.AGRIC                                    3.60955840E+01
USA.COAL                                     9.94328700E+00
USA.OIL                                      1.71766230E+01
USA.GAS                                      8.98619500E+00
USA.REFOIL                                   6.71983500E+00
USA.ELEC                                     3.37520940E+01
USA.ENERINT                                  8.43494810E+01
USA.OTHERIND                                 2.18389892E+03
JPN.AGRIC                                    2.29646200E+01
JPN.COAL                                     2.15130100E+00
JPN.OIL                                      5.13060000E-02
JPN.GAS                                      1.50637000E-01
JPN.REFOIL                                   1.54842400E+00
JPN.ELEC                                     1.61535670E+01
JPN.ENERINT                                  3.40659530E+01
JPN.OTHERIND                                 6.81823976E+02
EEC.AGRIC                                    3.69632590E+01
EEC.COAL                                     6.82681500E+00
EEC.OIL                                      7.58404000E-01
EEC.GAS                                      2.93497400E+00
EEC.REFOIL                                   2.79602600E+00
EEC.ELEC                                     2.10058430E+01
EEC.ENERINT                                  6.70139000E+01
EEC.OTHERIND                                 1.11821030E+03
OOE.AGRIC                                    1.46519770E+01
OOE.COAL                                     1.52904000E+00
OOE.OIL                                      1.61146300E+00
OOE.GAS                                      1.08501900E+00
OOE.REFOIL                                   5.89660000E-01
OOE.ELEC                                     7.16091200E+00
OOE.ENERINT                                  1.73110830E+01
OOE.OTHERIND                                 3.32620241E+02
EEX.AGRIC                                    4.12545140E+01
EEX.COAL                                     1.94302500E+00
EEX.OIL                                      7.08763800E+00
EEX.GAS                                      1.21613000E+00
EEX.REFOIL                                   2.91404700E+00
EEX.ELEC                                     3.85789500E+00
EEX.ENERINT                                  1.20309620E+01
EEX.OTHERIND                                 2.60072463E+02
CHN.AGRIC                                    8.78249790E+01
CHN.COAL                                     1.12902080E+01
CHN.OIL                                      6.83009000E-01
CHN.GAS                                      5.00260000E-02
CHN.REFOIL                                   4.59803000E-01
CHN.ELEC                                     6.35188000E-01
CHN.ENERINT                                  3.43773290E+01
CHN.OTHERIND                                 1.62015641E+02
FSU.AGRIC                                    5.49719220E+01
FSU.COAL                                     1.59827450E+01
FSU.OIL                                      5.82383700E+00
FSU.GAS                                      4.11615300E+00
FSU.REFOIL                                   4.17280000E-02
FSU.ELEC                                     7.95165000E-01
FSU.ENERINT                                  1.10862810E+01
FSU.OTHERIND                                 9.82222270E+01
IND.AGRIC                                    3.80306220E+01
IND.COAL                                     1.73047400E+00
IND.OIL                                      5.44610000E-02
IND.GAS                                      8.15200000E-03
IND.REFOIL                                   3.94000000E-03
IND.ELEC                                     6.07366000E-01
IND.ENERINT                                  7.13438000E-01
IND.OTHERIND                                 9.81920980E+01
EET.AGRIC                                    1.64759360E+01
EET.COAL                                     1.30271730E+01
EET.OIL                                      2.91564000E-01
EET.GAS                                      1.39538800E+00
EET.REFOIL                                   7.29328000E-01
EET.ELEC                                     1.30124500E+00
EET.ENERINT                                  7.11742900E+00
EET.OTHERIND                                 7.59776720E+01
DAE.AGRIC                                    1.30331210E+01
DAE.COAL                                     4.79776000E-01
DAE.OIL                                      6.52230000E-02
DAE.GAS                                      7.88550000E-02
DAE.REFOIL                                   8.73256000E-01
DAE.ELEC                                     1.55948900E+00
DAE.ENERINT                                  6.08945900E+00
DAE.OTHERIND                                 1.24693224E+02
BRA.AGRIC                                    4.17093600E+00
BRA.COAL                                     6.21110000E-02
BRA.OIL                                      1.18945100E+00
BRA.GAS                                      8.03830000E-02
BRA.REFOIL                                   8.16649000E-01
BRA.ELEC                                     2.31413600E+00
BRA.ENERINT                                  3.73315700E+00
BRA.OTHERIND                                 7.70457100E+01
ROW.AGRIC                                    3.14900230E+01
ROW.COAL                                     2.06706000E-01
ROW.OIL                                      1.50980820E+01
ROW.GAS                                      2.37062500E+00
ROW.REFOIL                                   4.34956200E+00
ROW.ELEC                                     2.94647300E+00
ROW.ENERINT                                  2.51961160E+01
ROW.OTHERIND                                 2.66520799E+02
/
PARAMETER KAPD0(R,I)    Benchmark sectoral returns to capital /
USA.AGRIC                                    1.58576330E+01
USA.COAL                                     3.04919100E+00
USA.OIL                                      3.04015660E+01
USA.GAS                                      1.59050130E+01
USA.REFOIL                                   8.45681600E+00
USA.ELEC                                     2.84368040E+01
USA.ENERINT                                  4.81430080E+01
USA.OTHERIND                                 1.06618669E+03
JPN.AGRIC                                    1.34406250E+01
JPN.COAL                                     1.10718700E+00
JPN.OIL                                      9.73100000E-03
JPN.GAS                                      8.90900000E-02
JPN.REFOIL                                   1.78025300E+00
JPN.ELEC                                     1.54546830E+01
JPN.ENERINT                                  2.89338440E+01
JPN.OTHERIND                                 4.29208980E+02
EEC.AGRIC                                    4.75060510E+01
EEC.COAL                                     1.38504800E+00
EEC.OIL                                      1.51289150E+01
EEC.GAS                                      5.14502100E+00
EEC.REFOIL                                   3.70574400E+00
EEC.ELEC                                     1.97844970E+01
EEC.ENERINT                                  3.82885370E+01
EEC.OTHERIND                                 7.31858167E+02
OOE.AGRIC                                    1.62021010E+01
OOE.COAL                                     2.63291700E+00
OOE.OIL                                      6.91519900E+00
OOE.GAS                                      5.11639300E+00
OOE.REFOIL                                   1.47665700E+00
OOE.ELEC                                     8.32970800E+00
OOE.ENERINT                                  1.34670640E+01
OOE.OTHERIND                                 2.43869062E+02
EEX.AGRIC                                    3.70997280E+01
EEX.COAL                                     8.99775000E-01
EEX.OIL                                      2.20636010E+01
EEX.GAS                                      4.48250500E+00
EEX.REFOIL                                   1.10579620E+01
EEX.ELEC                                     3.46063400E+00
EEX.ENERINT                                  1.60131990E+01
EEX.OTHERIND                                 3.69052004E+02
CHN.AGRIC                                    1.48621500E+00
CHN.COAL                                     8.12664000E-01
CHN.OIL                                      2.26624600E+00
CHN.GAS                                      1.65987000E-01
CHN.REFOIL                                   3.93718000E+00
CHN.ELEC                                     8.76490000E-02
CHN.ENERINT                                  2.02640700E+01
CHN.OTHERIND                                 2.30358940E+01
FSU.AGRIC                                    1.13780060E+01
FSU.COAL                                     8.07307700E+00
FSU.OIL                                      3.27558670E+01
FSU.GAS                                      2.31510840E+01
FSU.REFOIL                                   4.79750000E-02
FSU.ELEC                                     2.21266200E+00
FSU.ENERINT                                  2.82351060E+01
FSU.OTHERIND                                 1.29006450E+02
IND.AGRIC                                    7.73389800E+00
IND.COAL                                     1.49684100E+00
IND.OIL                                      2.17155400E+00
IND.GAS                                      3.25051000E-01
IND.REFOIL                                   4.05452000E-01
IND.ELEC                                     1.00715300E+00
IND.ENERINT                                  5.05373200E+00
IND.OTHERIND                                 1.99435000E+00
EET.AGRIC                                    3.71764100E+00
EET.COAL                                     5.38032900E+00
EET.OIL                                      8.69026000E-01
EET.GAS                                      1.08667200E+00
EET.REFOIL                                   2.70479900E+00
EET.ELEC                                     2.08604500E+00
EET.ENERINT                                  9.33177400E+00
EET.OTHERIND                                 7.59054940E+01
DAE.AGRIC                                    2.24393200E+00
DAE.COAL                                     1.32475000E-01
DAE.OIL                                      7.72820000E-02
DAE.GAS                                      1.21026000E-01
DAE.REFOIL                                   3.09033000E+00
DAE.ELEC                                     2.17292400E+00
DAE.ENERINT                                  6.05648900E+00
DAE.OTHERIND                                 8.08548190E+01
BRA.AGRIC                                    6.16352100E+00
BRA.COAL                                     8.04760000E-02
BRA.OIL                                      6.26126000E-01
BRA.GAS                                      4.23130000E-02
BRA.REFOIL                                   1.61063300E+00
BRA.ELEC                                     7.53875000E-01
BRA.ENERINT                                  5.12396700E+00
BRA.OTHERIND                                 6.99649750E+01
ROW.AGRIC                                    1.52458680E+01
ROW.COAL                                     6.78320000E-02
ROW.OIL                                      2.57710690E+01
ROW.GAS                                      4.26217200E+00
ROW.REFOIL                                   7.47449900E+00
ROW.ELEC                                     2.78382400E+00
ROW.ENERINT                                  1.84500060E+01
ROW.OTHERIND                                 1.40303565E+02
/
PARAMETER FFACTD0(R,I)  Benchmark sectoral returns to fixed factor /
USA.AGRIC                                    2.84025950E+01
USA.COAL                                     1.72008900E+00
USA.OIL                                      1.51054850E+01
USA.GAS                                      7.90265000E+00
USA.ELEC                                     4.20466430E+01
JPN.AGRIC                                    4.01789500E+00
JPN.COAL                                     1.95752800E+00
JPN.OIL                                      1.36610000E-02
JPN.GAS                                      1.13395000E-01
JPN.ELEC                                     1.09426420E+01
EEC.AGRIC                                    1.52360110E+01
EEC.COAL                                     1.67049200E+00
EEC.OIL                                      9.23066900E+00
EEC.GAS                                      1.62867570E+01
EEC.ELEC                                     1.63962880E+01
OOE.AGRIC                                    1.15687160E+01
OOE.COAL                                     2.16334000E-01
OOE.OIL                                      7.64332900E+00
OOE.GAS                                      4.43435400E+00
OOE.ELEC                                     9.68971800E+00
EEX.AGRIC                                    5.72448230E+01
EEX.COAL                                     4.09091000E-01
EEX.OIL                                      1.60895518E+02
EEX.GAS                                      2.28298800E+01
EEX.ELEC                                     4.30285000E+00
CHN.AGRIC                                    6.10013400E+01
CHN.COAL                                     7.78582000E+00
CHN.OIL                                      1.91237370E+01
CHN.GAS                                      1.40068300E+00
CHN.ELEC                                     2.20101800E+00
FSU.AGRIC                                    2.57556830E+01
FSU.COAL                                     9.06300500E+00
FSU.OIL                                      6.09357390E+01
FSU.GAS                                      4.30679620E+01
FSU.ELEC                                     2.11146900E+00
IND.AGRIC                                    1.86910560E+01
IND.COAL                                     8.44388000E-01
IND.OIL                                      1.07897000E+00
IND.GAS                                      1.61507000E-01
IND.ELEC                                     1.48917600E+00
EET.AGRIC                                    1.09462830E+01
EET.COAL                                     1.18173000E+00
EET.OIL                                      9.63023000E-01
EET.GAS                                      5.51182900E+00
EET.ELEC                                     1.16132200E+00
DAE.AGRIC                                    1.60181280E+01
DAE.COAL                                     3.83670000E-02
DAE.OIL                                      6.77620000E-02
DAE.GAS                                      1.29039000E-01
DAE.ELEC                                     3.90097400E+00
BRA.AGRIC                                    1.10394780E+01
BRA.COAL                                     4.53980000E-02
BRA.OIL                                      3.11100000E-01
BRA.GAS                                      2.10240000E-02
BRA.ELEC                                     1.11467900E+00
ROW.AGRIC                                    3.11331360E+01
ROW.COAL                                     3.67520000E-02
ROW.OIL                                      1.45026900E+01
ROW.GAS                                      2.17095500E+00
ROW.ELEC                                     3.86459100E+00
/
PARAMETER XDG0(R,I)     Benchmark government demand for domestic goods /
USA.AGRIC                                    1.15962130E+01
USA.COAL                                     3.17926000E-01
USA.OIL                                      6.19058000E-01
USA.GAS                                      3.39034000E-01
USA.REFOIL                                   1.30358590E+01
USA.ELEC                                     1.63195640E+01
USA.ENERINT                                  1.15473680E+01
USA.OTHERIND                                 7.19636536E+02
JPN.ELEC                                     4.38621600E+00
JPN.OTHERIND                                 1.23506271E+02
EEC.AGRIC                                    1.75587000E-01
EEC.COAL                                     1.40117000E-01
EEC.REFOIL                                   1.46955900E+00
EEC.ELEC                                     1.98611400E+00
EEC.ENERINT                                  3.07742900E+00
EEC.OTHERIND                                 4.02304848E+02
OOE.AGRIC                                    5.69965000E-01
OOE.COAL                                     6.29300000E-03
OOE.REFOIL                                   3.74479000E-01
OOE.ELEC                                     5.91592000E-01
OOE.ENERINT                                  3.92351000E-01
OOE.OTHERIND                                 8.13118160E+01
EEX.AGRIC                                    6.04751800E+00
EEX.COAL                                     7.69600000E-02
EEX.REFOIL                                   8.03896900E+00
EEX.ELEC                                     5.21574700E+00
EEX.ENERINT                                  2.53099100E+00
EEX.OTHERIND                                 1.23698825E+02
CHN.AGRIC                                    1.31783100E+00
CHN.COAL                                     2.06671000E-01
CHN.REFOIL                                   3.20835000E-01
CHN.ELEC                                     1.79965000E-01
CHN.ENERINT                                  1.71629900E+00
CHN.OTHERIND                                 6.52581720E+01
FSU.AGRIC                                    6.00360000E-01
FSU.COAL                                     8.39208000E-01
FSU.OIL                                      4.38020000E-01
FSU.GAS                                      2.87359000E-01
FSU.REFOIL                                   7.65560000E-02
FSU.ELEC                                     2.02099200E+00
FSU.ENERINT                                  3.77099700E+00
FSU.OTHERIND                                 8.54516000E+00
IND.AGRIC                                    5.19600000E-02
IND.COAL                                     2.68300000E-03
IND.REFOIL                                   3.37233000E-01
IND.ELEC                                     5.00874000E-01
IND.ENERINT                                  1.29358000E-01
IND.OTHERIND                                 1.77988920E+01
EET.AGRIC                                    6.37845000E-01
EET.COAL                                     2.03201000E-01
EET.GAS                                      5.82730000E-02
EET.REFOIL                                   1.72153700E+00
EET.ELEC                                     3.50205000E-01
EET.ENERINT                                  1.22187600E+00
EET.OTHERIND                                 2.50970640E+01
DAE.AGRIC                                    1.45254000E-01
DAE.COAL                                     1.46600000E-03
DAE.GAS                                      1.71600000E-03
DAE.REFOIL                                   3.51232000E-01
DAE.ELEC                                     3.73655000E-01
DAE.ENERINT                                  4.36545000E-01
DAE.OTHERIND                                 2.41899750E+01
BRA.ELEC                                     1.00000000E-03
BRA.OTHERIND                                 2.41515760E+01
ROW.AGRIC                                    1.72009000E+00
ROW.COAL                                     9.37100000E-03
ROW.OIL                                      1.88350000E-02
ROW.GAS                                      1.26620000E-02
ROW.REFOIL                                   2.13423100E+00
ROW.ELEC                                     1.60403800E+00
ROW.ENERINT                                  5.07905000E-01
ROW.OTHERIND                                 8.80402420E+01
/
PARAMETER XDI0(R,I)     Benchmark investment demand for domestic goods /
USA.OIL                                      2.02821000E-01
USA.GAS                                      1.11144000E-01
USA.ENERINT                                  7.88483000E-01
USA.OTHERIND                                 5.93897655E+02
JPN.AGRIC                                    5.50187000E-01
JPN.ENERINT                                  1.64358000E-01
JPN.OTHERIND                                 3.51194376E+02
EEC.AGRIC                                    4.95163000E-01
EEC.COAL                                     2.89830000E-02
EEC.OIL                                      3.78720000E-02
EEC.REFOIL                                   7.71300000E-03
EEC.ELEC                                     4.33559000E-01
EEC.ENERINT                                  4.05516000E-01
EEC.OTHERIND                                 4.53587265E+02
OOE.AGRIC                                    1.80810000E-01
OOE.COAL                                     1.68500000E-03
OOE.OIL                                      6.52320000E-02
OOE.REFOIL                                   7.30100000E-03
OOE.ELEC                                     1.04428000E-01
OOE.ENERINT                                  1.23162000E-01
OOE.OTHERIND                                 1.60401048E+02
EEX.AGRIC                                    5.16325000E-01
EEX.ENERINT                                  3.75098000E-01
EEX.OTHERIND                                 1.95596832E+02
CHN.AGRIC                                    6.87576900E+00
CHN.OTHERIND                                 9.62856020E+01
FSU.AGRIC                                    2.05397600E+00
FSU.ENERINT                                  8.52541000E-01
FSU.OTHERIND                                 1.31878812E+02
IND.AGRIC                                    1.94994000E-01
IND.ENERINT                                  3.53003000E-01
IND.OTHERIND                                 3.19191880E+01
EET.AGRIC                                    2.61019000E-01
EET.COAL                                     6.53840000E-02
EET.OIL                                      3.58000000E-04
EET.GAS                                      1.74000000E-03
EET.ELEC                                     1.28506000E-01
EET.ENERINT                                  4.92198000E-01
EET.OTHERIND                                 5.05951830E+01
DAE.AGRIC                                    2.03241000E-01
DAE.GAS                                      1.18900000E-03
DAE.ENERINT                                  1.01494000E-01
DAE.OTHERIND                                 5.65812240E+01
BRA.AGRIC                                    1.53703800E+00
BRA.OTHERIND                                 3.99280280E+01
ROW.AGRIC                                    5.19211800E+00
ROW.OIL                                      5.63120000E-02
ROW.GAS                                      1.03859000E-01
ROW.REFOIL                                   4.74201000E-01
ROW.ELEC                                     3.94602000E-01
ROW.ENERINT                                  4.82680000E-02
ROW.OTHERIND                                 8.87921220E+01
/
PARAMETER XDST0(R,I)    Benchmark stock demand for domestic goods /
USA.AGRIC                                    2.95711200E+00
USA.COAL                                     4.68420000E-02
USA.REFOIL                                   5.68471700E+00
USA.ENERINT                                 -1.22533240E+01
USA.OTHERIND                                 1.55135080E+01
JPN.AGRIC                                    1.60754700E+00
JPN.COAL                                     5.07060000E-02
JPN.OIL                                     -2.05600000E-03
JPN.GAS                                      2.52000000E-04
JPN.REFOIL                                  -1.39826800E+00
JPN.ENERINT                                 -2.21237000E+00
JPN.OTHERIND                                 8.65326600E+00
EEC.AGRIC                                    2.06278600E+00
EEC.COAL                                    -8.94197000E-01
EEC.OIL                                      2.45960000E-02
EEC.GAS                                      1.58732000E-01
EEC.REFOIL                                  -2.25073300E+00
EEC.ELEC                                     4.30656800E+00
EEC.ENERINT                                  1.18506950E+01
EEC.OTHERIND                                -7.85993000E-01
OOE.AGRIC                                    1.89499900E+00
OOE.COAL                                    -9.41420000E-02
OOE.GAS                                      1.60178000E-01
OOE.REFOIL                                  -9.79036000E-01
OOE.ELEC                                     1.53043800E+00
OOE.ENERINT                                  2.40404000E-01
OOE.OTHERIND                                 1.09861000E+00
EEX.AGRIC                                    1.44368900E+00
EEX.COAL                                     1.40291000E-01
EEX.GAS                                      2.04727000E-01
EEX.REFOIL                                  -2.41040200E+00
EEX.ELEC                                     2.84749700E+00
EEX.ENERINT                                 -1.77000000E-04
EEX.OTHERIND                                 2.77169020E+01
CHN.AGRIC                                    2.85747200E+01
CHN.COAL                                    -4.23700000E-03
CHN.ELEC                                    -1.90621000E-01
CHN.ENERINT                                  2.96123900E+00
CHN.OTHERIND                                 6.02981800E+00
FSU.AGRIC                                    3.13677400E+00
FSU.COAL                                    -1.22222000E-01
FSU.OIL                                      6.52994000E-01
FSU.GAS                                     -2.47075000E-01
FSU.ENERINT                                  2.42013700E+00
FSU.OTHERIND                                 3.19151730E+01
IND.AGRIC                                    1.84799700E+00
IND.COAL                                     1.78410000E-02
IND.OIL                                      9.76600000E-03
IND.REFOIL                                   7.39580000E-02
IND.ELEC                                     3.80000000E-05
IND.ENERINT                                  7.02222000E-01
IND.OTHERIND                                 2.70544900E+00
EET.AGRIC                                    5.50611500E+00
EET.COAL                                    -8.27048000E-01
EET.OIL                                      2.27500000E-02
EET.GAS                                      5.50381000E-01
EET.REFOIL                                   1.62214100E+00
EET.ELEC                                    -1.11130000E-01
EET.ENERINT                                  5.75843000E-01
EET.OTHERIND                                 1.90314800E+00
DAE.AGRIC                                    7.65161600E+00
DAE.COAL                                     5.80080000E-02
DAE.OIL                                      3.72900000E-02
DAE.GAS                                      5.07200000E-03
DAE.REFOIL                                   3.79703000E-01
DAE.ELEC                                     7.74944000E-01
DAE.ENERINT                                  9.88746000E-01
DAE.OTHERIND                                -1.09702470E+01
BRA.AGRIC                                    1.59757000E+00
BRA.COAL                                     4.78948000E-01
BRA.OIL                                     -2.70001000E-01
BRA.GAS                                     -1.33280000E-01
BRA.REFOIL                                  -9.95935900E+00
BRA.ELEC                                     1.61576400E+00
BRA.ENERINT                                 -6.57560600E+00
BRA.OTHERIND                                 4.42780000E+00
ROW.AGRIC                                    4.67821000E-01
ROW.COAL                                    -7.34740000E-02
ROW.OIL                                      2.23372000E-01
ROW.REFOIL                                  -1.44618000E+00
ROW.ELEC                                     8.46395000E-01
ROW.ENERINT                                  4.03950000E-02
ROW.OTHERIND                                 1.97425300E+00
/
PARAMETER XMG0(R,I)     Benchmark government demand for imported goods /
USA.AGRIC                                    3.87787000E-01
USA.COAL                                     1.07400000E-03
USA.OIL                                      1.98942000E-01
USA.GAS                                      2.39660000E-02
USA.REFOIL                                   1.60814100E+00
USA.ELEC                                     2.74360000E-02
USA.ENERINT                                  1.32563200E+00
USA.OTHERIND                                 4.37664640E+01
JPN.OTHERIND                                 3.80945000E+00
EEC.AGRIC                                    3.30530000E-02
EEC.COAL                                     3.19960000E-02
EEC.REFOIL                                   2.32279000E-01
EEC.ELEC                                     8.23100000E-03
EEC.ENERINT                                  5.08665000E-01
EEC.OTHERIND                                 1.62043290E+01
OOE.AGRIC                                    9.29150000E-02
OOE.COAL                                     3.77100000E-03
OOE.REFOIL                                   6.69610000E-02
OOE.ELEC                                     2.79700000E-03
OOE.ENERINT                                  1.87277000E-01
OOE.OTHERIND                                 1.01543970E+01
EEX.AGRIC                                    4.61500000E-01
EEX.COAL                                     7.64900000E-03
EEX.REFOIL                                   4.05829000E-01
EEX.ELEC                                     2.30000000E-05
EEX.ENERINT                                  1.01390500E+00
EEX.OTHERIND                                 2.24816330E+01
CHN.AGRIC                                    1.76390000E-02
CHN.COAL                                     7.79900000E-03
CHN.REFOIL                                   1.91400000E-03
CHN.ENERINT                                  1.65832000E-01
CHN.OTHERIND                                 7.48256500E+00
FSU.AGRIC                                    1.98480000E-02
FSU.COAL                                     1.85840000E-02
FSU.GAS                                      3.11600000E-03
FSU.REFOIL                                   1.26550000E-02
FSU.ELEC                                     6.47000000E-04
FSU.ENERINT                                  3.17578000E-01
FSU.OTHERIND                                 6.42547000E-01
IND.AGRIC                                    6.56000000E-04
IND.COAL                                     2.40000000E-05
IND.REFOIL                                   5.85040000E-02
IND.ENERINT                                  1.83520000E-02
IND.OTHERIND                                 7.05928000E-01
EET.AGRIC                                    1.54470000E-02
EET.COAL                                     1.97050000E-02
EET.GAS                                      2.00670000E-02
EET.REFOIL                                   1.35436000E-01
EET.ELEC                                     2.17350000E-02
EET.ENERINT                                  1.70684000E-01
EET.OTHERIND                                 2.00657800E+00
DAE.AGRIC                                    3.19960000E-02
DAE.COAL                                     1.80100000E-03
DAE.OIL                                      2.40000000E-05
DAE.GAS                                      6.09000000E-04
DAE.REFOIL                                   9.71670000E-02
DAE.ELEC                                     2.09000000E-04
DAE.ENERINT                                  1.84350000E-01
DAE.OTHERIND                                 5.04538100E+00
BRA.OTHERIND                                 4.52047000E-01
ROW.AGRIC                                    1.54240000E-01
ROW.COAL                                     9.00000000E-04
ROW.OIL                                      6.38200000E-03
ROW.GAS                                      6.78000000E-04
ROW.REFOIL                                   1.26340000E-01
ROW.ELEC                                     2.31660000E-02
ROW.ENERINT                                  4.87303000E-01
ROW.OTHERIND                                 1.39233830E+01
/
PARAMETER XMI0(R,I)     Benchmark investment demand for imported goods /
USA.OIL                                      6.51790000E-02
USA.GAS                                      7.85600000E-03
USA.ENERINT                                  9.05170000E-02
USA.OTHERIND                                 3.61193450E+01
JPN.AGRIC                                    1.12696000E-01
JPN.ENERINT                                  1.28120000E-02
JPN.OTHERIND                                 1.08323030E+01
EEC.AGRIC                                    9.32110000E-02
EEC.COAL                                     6.61800000E-03
EEC.OIL                                      9.33970000E-02
EEC.REFOIL                                   1.21900000E-03
EEC.ELEC                                     1.79700000E-03
EEC.ENERINT                                  6.70270000E-02
EEC.OTHERIND                                 1.82699200E+01
OOE.AGRIC                                    2.94760000E-02
OOE.COAL                                     1.01000000E-03
OOE.OIL                                      6.16230000E-02
OOE.REFOIL                                   1.30500000E-03
OOE.ELEC                                     4.94000000E-04
OOE.ENERINT                                  5.87880000E-02
OOE.OTHERIND                                 2.00312330E+01
EEX.AGRIC                                    3.94020000E-02
EEX.ENERINT                                  1.50263000E-01
EEX.OTHERIND                                 3.55487300E+01
CHN.AGRIC                                    9.20310000E-02
CHN.OTHERIND                                 1.10402000E+01
FSU.AGRIC                                    6.79060000E-02
FSU.ENERINT                                  7.17980000E-02
FSU.OTHERIND                                 9.91653700E+00
IND.AGRIC                                    2.46200000E-03
IND.ENERINT                                  5.00790000E-02
IND.OTHERIND                                 1.26595800E+00
EET.AGRIC                                    6.32100000E-03
EET.COAL                                     6.34000000E-03
EET.OIL                                      2.52200000E-03
EET.GAS                                      5.99000000E-04
EET.ELEC                                     7.97600000E-03
EET.ENERINT                                  6.87550000E-02
EET.OTHERIND                                 4.04522100E+00
DAE.AGRIC                                    4.47690000E-02
DAE.GAS                                      4.22000000E-04
DAE.ENERINT                                  4.28600000E-02
DAE.OTHERIND                                 1.18013280E+01
BRA.AGRIC                                    6.47940000E-02
BRA.OTHERIND                                 7.47306000E-01
ROW.AGRIC                                    4.65576000E-01
ROW.OIL                                      1.90790000E-02
ROW.GAS                                      5.56100000E-03
ROW.REFOIL                                   2.80710000E-02
ROW.ELEC                                     5.69900000E-03
ROW.ENERINT                                  4.63100000E-02
ROW.OTHERIND                                 1.40422910E+01
/
PARAMETER XMST0(R,I)    Benchmark stock demand for imported goods /
USA.AGRIC                                    9.88880000E-02
USA.COAL                                     1.58000000E-04
USA.REFOIL                                   7.01283000E-01
USA.ENERINT                                 -1.40667600E+00
USA.OTHERIND                                 9.43492000E-01
JPN.AGRIC                                    3.29277000E-01
JPN.COAL                                     2.17560000E-02
JPN.OIL                                     -6.31422000E-01
JPN.GAS                                      3.89400000E-03
JPN.REFOIL                                  -2.63520000E-01
JPN.ENERINT                                 -1.72454000E-01
JPN.OTHERIND                                 2.66903000E-01
EEC.AGRIC                                    3.88303000E-01
EEC.COAL                                    -2.04190000E-01
EEC.OIL                                      6.06570000E-02
EEC.GAS                                      6.79110000E-02
EEC.REFOIL                                  -3.55752000E-01
EEC.ELEC                                     1.78480000E-02
EEC.ENERINT                                  1.95878900E+00
EEC.OTHERIND                                -3.16590000E-02
OOE.AGRIC                                    3.08922000E-01
OOE.COAL                                    -5.64210000E-02
OOE.GAS                                      2.50030000E-02
OOE.REFOIL                                  -1.75063000E-01
OOE.ELEC                                     7.23600000E-03
OOE.ENERINT                                  1.14750000E-01
OOE.OTHERIND                                 1.37197000E-01
EEX.AGRIC                                    1.10171000E-01
EEX.COAL                                     1.39440000E-02
EEX.GAS                                      7.33200000E-03
EEX.REFOIL                                  -1.21684000E-01
EEX.ELEC                                     1.30000000E-05
EEX.ENERINT                                 -7.10000000E-05
EEX.OTHERIND                                 5.03740600E+00
CHN.AGRIC                                    3.82467000E-01
CHN.COAL                                    -1.60000000E-04
CHN.ENERINT                                  2.86120000E-01
CHN.OTHERIND                                 6.91385000E-01
FSU.AGRIC                                    1.03705000E-01
FSU.COAL                                    -2.70700000E-03
FSU.GAS                                     -2.67900000E-03
FSU.ENERINT                                  2.03814000E-01
FSU.OTHERIND                                 2.39984000E+00
IND.AGRIC                                    2.33330000E-02
IND.COAL                                     1.62000000E-04
IND.OIL                                      2.28310000E-02
IND.REFOIL                                   1.28300000E-02
IND.ENERINT                                  9.96220000E-02
IND.OTHERIND                                 1.07302000E-01
EET.AGRIC                                    1.33341000E-01
EET.COAL                                    -8.01990000E-02
EET.OIL                                      1.60349000E-01
EET.GAS                                      1.89526000E-01
EET.REFOIL                                   1.27617000E-01
EET.ELEC                                    -6.89700000E-03
EET.ENERINT                                  8.04390000E-02
EET.OTHERIND                                 1.52162000E-01
DAE.AGRIC                                    1.68547300E+00
DAE.COAL                                     7.12410000E-02
DAE.OIL                                      2.59919200E+00
DAE.GAS                                      1.79900000E-03
DAE.REFOIL                                   1.05044000E-01
DAE.ELEC                                     4.33000000E-04
DAE.ENERINT                                  4.17540000E-01
DAE.OTHERIND                                -2.28810000E+00
BRA.AGRIC                                    6.73450000E-02
BRA.COAL                                     3.47393000E-01
BRA.OIL                                     -6.58821000E-01
BRA.GAS                                     -1.18882000E-01
BRA.REFOIL                                  -1.73785000E-01
BRA.ENERINT                                 -4.68741000E-01
BRA.OTHERIND                                 8.28720000E-02
ROW.AGRIC                                    4.19490000E-02
ROW.COAL                                    -7.05600000E-03
ROW.OIL                                      7.56800000E-02
ROW.REFOIL                                  -8.56090000E-02
ROW.ELEC                                     1.22240000E-02
ROW.ENERINT                                  3.87560000E-02
ROW.OTHERIND                                 3.12224000E-01
/
PARAMETER ES0(R,I)      Benchmark exports /
USA.AGRIC                                    1.62770000E+01
USA.COAL                                     3.66400000E+00
USA.OIL                                      2.26000000E-01
USA.GAS                                      7.11000000E-01
USA.REFOIL                                   9.81500000E+00
USA.ELEC                                     2.50000000E-01
USA.ENERINT                                  3.00240000E+01
USA.OTHERIND                                 3.14379000E+02
JPN.AGRIC                                    2.70487000E-01
JPN.COAL                                     1.70542000E-01
JPN.OIL                                      8.00000000E-06
JPN.REFOIL                                   1.26868000E+00
JPN.ENERINT                                  2.49727890E+01
JPN.OTHERIND                                 1.75236304E+02
EEC.AGRIC                                    6.71977400E+00
EEC.COAL                                     8.25382000E-01
EEC.OIL                                      5.63418600E+00
EEC.GAS                                      1.30269600E+00
EEC.REFOIL                                   8.18239700E+00
EEC.ELEC                                     7.88762000E-01
EEC.ENERINT                                  5.92431190E+01
EEC.OTHERIND                                 2.75630265E+02
OOE.AGRIC                                    2.44854500E+01
OOE.COAL                                     4.53148200E+00
OOE.OIL                                      1.01630810E+01
OOE.GAS                                      7.50036300E+00
OOE.REFOIL                                   4.89236300E+00
OOE.ELEC                                     1.30975700E+00
OOE.ENERINT                                  4.16546720E+01
OOE.OTHERIND                                 1.36448070E+02
EEX.AGRIC                                    1.37966100E+01
EEX.COAL                                     1.44939200E+00
EEX.OIL                                      1.28709423E+02
EEX.GAS                                      1.28322510E+01
EEX.REFOIL                                   2.16567630E+01
EEX.ENERINT                                  9.95725900E+00
EEX.OTHERIND                                 6.51672570E+01
CHN.AGRIC                                    4.52216900E+00
CHN.COAL                                     3.71526000E-01
CHN.OIL                                      5.55407800E+00
CHN.GAS                                      1.89880000E-02
CHN.REFOIL                                   1.63490900E+00
CHN.ENERINT                                  2.12876800E+00
CHN.OTHERIND                                 2.85212510E+01
FSU.AGRIC                                    1.40398000E-01
FSU.COAL                                     6.28194000E-01
FSU.OIL                                      1.66816200E+00
FSU.GAS                                      1.82577000E+00
FSU.REFOIL                                   6.32630000E-02
FSU.ELEC                                     4.26234000E-01
FSU.ENERINT                                  6.85950200E+00
FSU.OTHERIND                                 1.34693620E+01
IND.AGRIC                                    1.23350000E+00
IND.COAL                                     1.11400000E-03
IND.OIL                                      1.12526200E+00
IND.REFOIL                                   3.26750000E-01
IND.ENERINT                                  5.97696000E-01
IND.OTHERIND                                 9.82245800E+00
EET.AGRIC                                    2.50151100E+00
EET.COAL                                     1.52296700E+00
EET.OIL                                      2.00880000E-02
EET.GAS                                      2.33580000E-02
EET.REFOIL                                   3.06017600E+00
EET.ELEC                                     3.04400000E-03
EET.ENERINT                                  1.04750710E+01
EET.OTHERIND                                 3.78413590E+01
DAE.AGRIC                                    6.03743500E+00
DAE.COAL                                     9.55100000E-03
DAE.OIL                                      1.73000000E-02
DAE.GAS                                      1.26510000E-02
DAE.REFOIL                                   5.88289100E+00
DAE.ELEC                                     8.43300000E-02
DAE.ENERINT                                  8.92894300E+00
DAE.OTHERIND                                 1.15026523E+02
BRA.AGRIC                                    5.06470000E+00
BRA.COAL                                     7.00000000E-04
BRA.GAS                                      1.10000000E-02
BRA.REFOIL                                   1.61280000E+00
BRA.ENERINT                                  4.90780000E+00
BRA.OTHERIND                                 1.69345250E+01
ROW.AGRIC                                    2.81231210E+01
ROW.COAL                                     2.38829000E-01
ROW.OIL                                      4.01215410E+01
ROW.GAS                                      4.55060200E+00
ROW.REFOIL                                   1.78959170E+01
ROW.ELEC                                     1.26081000E-01
ROW.ENERINT                                  4.49116810E+01
ROW.OTHERIND                                 7.09331940E+01
/
PARAMETER XM0(R,I)      Benchmark imports /
USA.AGRIC                                    6.03000000E+00
USA.COAL                                     7.80000000E-02
USA.OIL                                      2.89800020E+01
USA.GAS                                      3.32108800E+00
USA.REFOIL                                   2.11920000E+01
USA.ELEC                                     4.30000000E-01
USA.ENERINT                                  4.18470000E+01
USA.OTHERIND                                 3.46303000E+02
JPN.AGRIC                                    1.48626180E+01
JPN.COAL                                     3.71238400E+00
JPN.OIL                                      3.33498540E+01
JPN.GAS                                      7.25423800E+00
JPN.REFOIL                                   9.97589100E+00
JPN.ENERINT                                  1.92701730E+01
JPN.OTHERIND                                 6.57177080E+01
EEC.AGRIC                                    3.65453930E+01
EEC.COAL                                     3.02288500E+00
EEC.OIL                                      5.77509870E+01
EEC.GAS                                      1.19050800E+01
EEC.REFOIL                                   2.13588520E+01
EEC.ELEC                                     6.32877000E-01
EEC.ENERINT                                  4.86677460E+01
EEC.OTHERIND                                 1.64800441E+02
OOE.AGRIC                                    9.68835500E+00
OOE.COAL                                     1.47897800E+00
OOE.OIL                                      1.21828810E+01
OOE.GAS                                      1.18516300E+00
OOE.REFOIL                                   7.08816600E+00
OOE.ELEC                                     2.53180000E-01
OOE.ENERINT                                  2.61717940E+01
OOE.OTHERIND                                 1.59832496E+02
EEX.AGRIC                                    1.32553360E+01
EEX.COAL                                     4.43762000E-01
EEX.OIL                                      1.78180500E+00
EEX.GAS                                      6.54471000E-01
EEX.REFOIL                                   3.91621100E+00
EEX.ELEC                                     2.00000000E-04
EEX.ENERINT                                  2.97695280E+01
EEX.OTHERIND                                 1.74652210E+02
CHN.AGRIC                                    2.75858600E+00
CHN.COAL                                     9.04255000E-01
CHN.GAS                                      4.45590000E-02
CHN.REFOIL                                   1.18999000E-01
CHN.ENERINT                                  1.29049460E+01
CHN.OTHERIND                                 5.70376790E+01
FSU.AGRIC                                    4.89240500E+00
FSU.COAL                                     4.42634000E-01
FSU.GAS                                      7.68124000E-01
FSU.REFOIL                                   2.31000000E-01
FSU.ELEC                                     5.89000000E-03
FSU.ENERINT                                  8.25115000E+00
FSU.OTHERIND                                 4.09268610E+01
IND.AGRIC                                    1.12559800E+00
IND.COAL                                     4.86230000E-02
IND.OIL                                      5.83349600E+00
IND.REFOIL                                   1.26778700E+00
IND.ENERINT                                  3.51278900E+00
IND.OTHERIND                                 7.63626500E+00
EET.AGRIC                                    1.54078000E+00
EET.COAL                                     1.36122900E+00
EET.OIL                                      1.65675450E+01
EET.GAS                                      2.86659400E+00
EET.REFOIL                                   1.59130200E+00
EET.ELEC                                     1.06210000E+00
EET.ENERINT                                  9.17034700E+00
EET.OTHERIND                                 2.70849450E+01
DAE.AGRIC                                    8.69086800E+00
DAE.COAL                                     1.45333000E+00
DAE.OIL                                      1.87640110E+01
DAE.GAS                                      1.59536000E-01
DAE.REFOIL                                   5.95803900E+00
DAE.ELEC                                     9.44800000E-03
DAE.ENERINT                                  1.91115770E+01
DAE.OTHERIND                                 7.32925640E+01
BRA.AGRIC                                    1.26440000E+00
BRA.COAL                                     2.90733000E-01
BRA.OIL                                      7.80554100E+00
BRA.GAS                                      1.65866000E-01
BRA.REFOIL                                   2.29150000E-01
BRA.ENERINT                                  2.21570000E+00
BRA.OTHERIND                                 6.14399300E+00
ROW.AGRIC                                    8.51781600E+00
ROW.COAL                                     1.76865000E-01
ROW.OIL                                      1.02230070E+01
ROW.GAS                                      4.63960000E-01
ROW.REFOIL                                   3.36451300E+00
ROW.ELEC                                     5.94513000E-01
ROW.ENERINT                                  2.37685490E+01
ROW.OTHERIND                                 1.35981409E+02
/
PARAMETER XP0(R,I)      Benchmark production /
USA.AGRIC                                    1.96595646E+02
USA.COAL                                     2.67444660E+01
USA.OIL                                      9.04045920E+01
USA.GAS                                      4.76935680E+01
USA.REFOIL                                   1.81600936E+02
USA.ELEC                                     2.56020223E+02
USA.ENERINT                                  3.94546420E+02
USA.OTHERIND                                 6.00851707E+03
JPN.AGRIC                                    7.28305780E+01
JPN.COAL                                     8.82282300E+00
JPN.OIL                                      1.08615000E-01
JPN.GAS                                      4.68734000E-01
JPN.REFOIL                                   5.42018710E+01
JPN.ELEC                                     8.40256730E+01
JPN.ENERINT                                  2.72184947E+02
JPN.OTHERIND                                 2.30587184E+03
EEC.AGRIC                                    2.00860065E+02
EEC.COAL                                     1.40633220E+01
EEC.OIL                                      2.90515650E+01
EEC.GAS                                      2.91289030E+01
EEC.REFOIL                                   1.43313240E+02
EEC.ELEC                                     1.53496607E+02
EEC.ENERINT                                  3.53683474E+02
EEC.OTHERIND                                 4.36713048E+03
OOE.AGRIC                                    8.39160830E+01
OOE.COAL                                     6.99923000E+00
OOE.OIL                                      2.30594150E+01
OOE.GAS                                      1.50929860E+01
OOE.REFOIL                                   4.45328080E+01
OOE.ELEC                                     5.48600640E+01
OOE.ENERINT                                  9.64852990E+01
OOE.OTHERIND                                 1.41631434E+03
EEX.AGRIC                                    1.87495116E+02
EEX.COAL                                     5.91424500E+00
EEX.OIL                                      2.07951102E+02
EEX.GAS                                      3.11064210E+01
EEX.REFOIL                                   9.92320590E+01
EEX.ELEC                                     4.48640810E+01
EEX.ENERINT                                  8.42703250E+01
EEX.OTHERIND                                 1.02614164E+03
CHN.AGRIC                                    2.10620591E+02
CHN.COAL                                     2.43327200E+01
CHN.OIL                                      2.48365260E+01
CHN.GAS                                      1.80611700E+00
CHN.REFOIL                                   2.15857300E+01
CHN.ELEC                                     1.07479760E+01
CHN.ENERINT                                  1.35690389E+02
CHN.OTHERIND                                 5.25967623E+02
FSU.AGRIC                                    1.48121880E+02
FSU.COAL                                     2.06168620E+01
FSU.OIL                                      1.02813870E+02
FSU.GAS                                      7.26677910E+01
FSU.REFOIL                                   1.46066300E+00
FSU.ELEC                                     1.88206140E+01
FSU.ENERINT                                  1.04835597E+02
FSU.OTHERIND                                 5.57750662E+02
IND.AGRIC                                    9.03810040E+01
IND.COAL                                     5.34712300E+00
IND.OIL                                      3.62055500E+00
IND.GAS                                      5.29572000E-01
IND.REFOIL                                   7.63466600E+00
IND.ELEC                                     8.47519400E+00
IND.ENERINT                                  2.53588840E+01
IND.OTHERIND                                 2.02359118E+02
EET.AGRIC                                    6.61257700E+01
EET.COAL                                     1.55605360E+01
EET.OIL                                      2.37068100E+00
EET.GAS                                      8.34790900E+00
EET.REFOIL                                   2.32872810E+01
EET.ELEC                                     1.71158030E+01
EET.ENERINT                                  7.61229780E+01
EET.OTHERIND                                 3.76603518E+02
DAE.AGRIC                                    4.54917460E+01
DAE.COAL                                     1.19292600E+00
DAE.OIL                                      2.86500000E-01
DAE.GAS                                      4.62509000E-01
DAE.REFOIL                                   2.74194380E+01
DAE.ELEC                                     1.70029670E+01
DAE.ENERINT                                  5.41857060E+01
DAE.OTHERIND                                 4.66426224E+02
BRA.AGRIC                                    3.50588880E+01
BRA.COAL                                     4.01531000E-01
BRA.OIL                                      3.19889500E+00
BRA.GAS                                      1.96953000E-01
BRA.REFOIL                                   1.47450480E+01
BRA.ELEC                                     8.17917800E+00
BRA.ENERINT                                  3.59901800E+01
BRA.OTHERIND                                 3.45203861E+02
ROW.AGRIC                                    1.23114059E+02
ROW.COAL                                     2.08050500E+00
ROW.OIL                                      7.02950010E+01
ROW.GAS                                      1.32160680E+01
ROW.REFOIL                                   7.47318670E+01
ROW.ELEC                                     4.12909950E+01
ROW.ENERINT                                  6.96851260E+01
ROW.OTHERIND                                 9.30769927E+02
/
PARAMETER PTXY0(R,I)    Benchmark indirect tax revenue /
USA.AGRIC                                   -2.81578300E+00
USA.COAL                                     2.75439000E+00
USA.OIL                                      1.13213710E+01
USA.GAS                                      5.92293700E+00
USA.REFOIL                                   1.31484190E+01
USA.ELEC                                     1.88249870E+01
USA.ENERINT                                  4.12276400E+00
USA.OTHERIND                                 2.56986550E+02
JPN.AGRIC                                    2.52508000E-01
JPN.COAL                                    -5.35126000E-01
JPN.OIL                                     -1.57500000E-02
JPN.GAS                                      6.70200000E-03
JPN.REFOIL                                   9.65563100E+00
JPN.ELEC                                     3.92435200E+00
JPN.ENERINT                                  2.93656100E+00
JPN.OTHERIND                                 6.05869180E+01
EEC.AGRIC                                   -9.77715000E-01
EEC.COAL                                    -3.40163300E+00
EEC.OIL                                      2.19313000E-01
EEC.GAS                                      1.82953100E+00
EEC.REFOIL                                   3.22479690E+01
EEC.ELEC                                     1.40465330E+01
EEC.ENERINT                                  4.48023200E+00
EEC.OTHERIND                                 1.70033369E+02
OOE.AGRIC                                   -1.27683900E+00
OOE.COAL                                     1.61266000E-01
OOE.OIL                                      1.00819300E+00
OOE.GAS                                      3.82001000E-01
OOE.REFOIL                                   5.29793000E+00
OOE.ELEC                                     1.92371400E+00
OOE.ENERINT                                  1.87719400E+00
OOE.OTHERIND                                 7.66459470E+01
EEX.AGRIC                                    1.45435100E+00
EEX.COAL                                     6.62079000E-01
EEX.OIL                                      3.83317100E+00
EEX.GAS                                      6.29818000E-01
EEX.REFOIL                                   1.27538940E+01
EEX.ELEC                                    -1.90600300E+00
EEX.ENERINT                                  1.02732400E+00
EEX.OTHERIND                                 4.55043610E+01
FSU.AGRIC                                    6.50340000E-01
FSU.COAL                                    -1.46665580E+01
FSU.OIL                                      1.04230000E+00
FSU.GAS                                      7.36674000E-01
FSU.REFOIL                                  -4.02142000E-01
FSU.ELEC                                     1.64296000E-01
FSU.ENERINT                                  9.01790000E-02
FSU.OTHERIND                                 6.30051000E+00
IND.AGRIC                                   -8.93487000E-01
IND.COAL                                     2.78257000E-01
IND.OIL                                      5.42140000E-02
IND.GAS                                      8.11500000E-03
IND.REFOIL                                   8.83567000E-01
IND.ELEC                                     2.82484000E-01
IND.ENERINT                                  2.35232400E+00
IND.OTHERIND                                 9.28061100E+00
EET.AGRIC                                   -3.59248500E+00
EET.COAL                                    -8.79905500E+00
EET.OIL                                      7.28500000E-03
EET.GAS                                      3.35750000E-02
EET.REFOIL                                   1.08344200E+00
EET.ELEC                                    -9.06450000E-01
EET.ENERINT                                  6.60792000E-01
EET.OTHERIND                                 5.21866400E+00
DAE.AGRIC                                   -5.99279000E-01
DAE.COAL                                     1.35200000E-03
DAE.OIL                                      4.12380000E-02
DAE.GAS                                      4.64510000E-02
DAE.REFOIL                                   2.11116400E+00
DAE.ELEC                                     5.88479000E-01
DAE.ENERINT                                  1.08995000E+00
DAE.OTHERIND                                 1.93394060E+01
BRA.AGRIC                                   -1.86423000E-01
BRA.COAL                                     2.04900000E-03
BRA.OIL                                      9.21700000E-03
BRA.GAS                                      6.23000000E-04
BRA.REFOIL                                   1.28240000E-02
BRA.ELEC                                     6.70990000E-02
BRA.ENERINT                                  3.45679000E-01
BRA.OTHERIND                                -2.24504100E+00
ROW.AGRIC                                   -1.47925900E+00
ROW.COAL                                     5.05770000E-02
ROW.OIL                                      9.24900600E+00
ROW.GAS                                      1.60655000E+00
ROW.REFOIL                                   1.07990610E+01
ROW.ELEC                                     1.69862200E+00
ROW.ENERINT                                  2.33771900E+00
ROW.OTHERIND                                 4.26972800E+01
/
PARAMETER STXY0(R,I)    Benchmark sales tax revenue /
USA.OIL                                      3.27384400E+00
JPN.COAL                                    -3.63395800E+00
JPN.OIL                                     -9.69700000E-03
EEC.COAL                                    -5.42755500E+00
EEC.OIL                                     -7.40055000E-01
OOE.COAL                                    -7.40320000E-02
EEX.COAL                                     1.90135600E+00
EEX.OIL                                      2.88509300E+01
EEX.GAS                                      3.79769400E+00
CHN.COAL                                     1.31738270E+01
CHN.OIL                                      3.26041000E-01
CHN.GAS                                      2.00975000E-01
FSU.COAL                                     1.11676950E+01
FSU.OIL                                      8.85557980E+01
FSU.GAS                                      6.25820480E+01
IND.COAL                                     2.22015600E+00
IND.OIL                                      1.04096300E+00
IND.GAS                                      2.65577000E-01
EET.COAL                                     7.28166200E+00
EET.OIL                                      9.12757000E-01
EET.GAS                                      4.73671700E+00
DAE.COAL                                    -2.37881000E-01
DAE.OIL                                      4.65860000E-02
DAE.GAS                                     -1.57517000E-01
BRA.COAL                                    -3.37597000E-01
BRA.OIL                                      7.79379000E-01
BRA.GAS                                      7.72060000E-02
ROW.COAL                                    -1.94687400E+00
ROW.OIL                                      5.51965000E+00
ROW.GAS                                     -2.11292500E+00
/
PARAMETER TARY0(R,I)    Benchmark tariff revenue /
USA.OIL                                      1.05209000E+00
JPN.COAL                                    -1.55920100E+00
JPN.OIL                                     -2.97761300E+00
EEC.COAL                                    -1.23938300E+00
EEC.OIL                                     -1.82509400E+00
OOE.COAL                                    -4.43690000E-02
EEX.COAL                                     1.88976000E-01
EEX.OIL                                      6.48733000E-01
EEX.GAS                                      1.36011000E-01
CHN.COAL                                     4.97158000E-01
CHN.GAS                                      5.01100000E-03
FSU.COAL                                     2.47300000E-01
FSU.GAS                                      6.78563000E-01
IND.COAL                                     2.01930000E-02
IND.OIL                                      2.43356300E+00
EET.COAL                                     7.06106000E-01
EET.OIL                                      6.43332800E+00
EET.GAS                                      1.63110900E+00
DAE.COAL                                    -2.92147000E-01
DAE.OIL                                      3.24715800E+00
DAE.GAS                                     -5.58610000E-02
BRA.COAL                                    -2.44867000E-01
BRA.OIL                                      1.90174100E+00
BRA.GAS                                      6.88660000E-02
ROW.COAL                                    -1.86968000E-01
ROW.OIL                                      1.87010100E+00
ROW.GAS                                     -1.13129000E-01
/
PARAMETER CONS0(R,C)    Benchmark consumer demand /
USA.FOODBEV                                  3.63872000E+02
USA.ENERGY                                   1.03801000E+02
USA.TRNSPCOMM                                4.16301000E+02
USA.OTHER                                    1.72301700E+03
JPN.FOODBEV                                  1.70839272E+02
JPN.ENERGY                                   4.13509590E+01
JPN.TRNSPCOMM                                7.19501970E+01
JPN.OTHER                                    5.18233015E+02
EEC.FOODBEV                                  3.35832889E+02
EEC.ENERGY                                   8.29041110E+01
EEC.TRNSPCOMM                                2.12898262E+02
EEC.OTHER                                    8.44487999E+02
OOE.FOODBEV                                  1.02730446E+02
OOE.ENERGY                                   2.66096370E+01
OOE.TRNSPCOMM                                7.94361100E+01
OOE.OTHER                                    2.93343049E+02
EEX.FOODBEV                                  2.59137046E+02
EEX.ENERGY                                   2.29822670E+01
EEX.TRNSPCOMM                                5.88798050E+01
EEX.OTHER                                    2.61333156E+02
CHN.FOODBEV                                  1.34956260E+02
CHN.ENERGY                                   7.87175400E+00
CHN.TRNSPCOMM                                1.82190950E+01
CHN.OTHER                                    6.69720440E+01
FSU.FOODBEV                                  9.41410570E+01
FSU.ENERGY                                   2.81316800E+00
FSU.TRNSPCOMM                                4.16736500E+00
FSU.OTHER                                    1.23940975E+02
IND.FOODBEV                                  8.11011700E+01
IND.ENERGY                                   4.92178700E+00
IND.TRNSPCOMM                                9.11409000E+00
IND.OTHER                                    4.02265430E+01
EET.FOODBEV                                  3.89094670E+01
EET.ENERGY                                   4.57876800E+00
EET.TRNSPCOMM                                1.13341140E+01
EET.OTHER                                    6.27804020E+01
DAE.FOODBEV                                  6.73677240E+01
DAE.ENERGY                                   6.60142500E+00
DAE.TRNSPCOMM                                1.44411910E+01
DAE.OTHER                                    8.37181220E+01
BRA.FOODBEV                                  1.87983700E+01
BRA.ENERGY                                   8.37289500E+00
BRA.TRNSPCOMM                                6.66664700E+00
BRA.OTHER                                    8.06763360E+01
ROW.FOODBEV                                  8.89171760E+01
ROW.ENERGY                                   2.57571220E+01
ROW.TRNSPCOMM                                2.27860250E+01
ROW.OTHER                                    2.96039806E+02
/

PARAMETER XDC0(R,I,C)   Benchmark consumer demand matrix (domestic) /
USA.AGRIC.FOODBEV                            1.54261470E+01
USA.AGRIC.ENERGY                             8.72380000E-02
USA.AGRIC.OTHER                              5.05058900E+00
USA.COAL.ENERGY                              2.75157000E-01
USA.GAS.ENERGY                               1.19325330E+01
USA.REFOIL.ENERGY                            1.55886140E+01
USA.REFOIL.TRNSPCOMM                         4.44831230E+01
USA.ELEC.ENERGY                              7.29541680E+01
USA.ELEC.OTHER                               2.28853520E+01
USA.ENERINT.ENERGY                           1.64090000E-02
USA.ENERINT.TRNSPCOMM                        8.49050000E-02
USA.ENERINT.OTHER                            4.56004310E+01
USA.OTHERIND.FOODBEV                         3.27982904E+02
USA.OTHERIND.ENERGY                          4.89820000E-02
USA.OTHERIND.TRNSPCOMM                       3.45239096E+02
USA.OTHERIND.OTHER                           1.54978440E+03
JPN.AGRIC.FOODBEV                            1.09935400E+01
JPN.AGRIC.ENERGY                             3.08886900E+00
JPN.AGRIC.OTHER                              2.44145000E+00
JPN.COAL.ENERGY                              3.25430000E-02
JPN.GAS.ENERGY                               3.25200000E-03
JPN.REFOIL.ENERGY                            1.14201580E+01
JPN.REFOIL.TRNSPCOMM                         2.83113000E-01
JPN.ELEC.ENERGY                              2.25217020E+01
JPN.ELEC.OTHER                               9.64540000E-02
JPN.ENERINT.ENERGY                           2.46619000E-01
JPN.ENERINT.TRNSPCOMM                        1.10860000E-02
JPN.ENERINT.OTHER                            9.35654100E+00
JPN.OTHERIND.FOODBEV                         1.52878493E+02
JPN.OTHERIND.ENERGY                          1.13435200E+00
JPN.OTHERIND.TRNSPCOMM                       6.94593610E+01
JPN.OTHERIND.OTHER                           4.89995628E+02
EEC.AGRIC.FOODBEV                            4.42131550E+01
EEC.AGRIC.ENERGY                             4.05160000E-01
EEC.AGRIC.OTHER                              8.16780700E+00
EEC.COAL.ENERGY                              1.76608400E+00
EEC.GAS.ENERGY                               3.57136900E+00
EEC.REFOIL.ENERGY                            2.32778220E+01
EEC.REFOIL.TRNSPCOMM                         3.12651900E+01
EEC.ELEC.ENERGY                              4.78629140E+01
EEC.ELEC.OTHER                               7.40531700E+00
EEC.ENERINT.ENERGY                           3.62780000E-02
EEC.ENERINT.TRNSPCOMM                        6.79840000E-02
EEC.ENERINT.OTHER                            3.59343300E+01
EEC.OTHERIND.FOODBEV                         2.72327929E+02
EEC.OTHERIND.ENERGY                          8.96910000E-02
EEC.OTHERIND.TRNSPCOMM                       1.69773785E+02
EEC.OTHERIND.OTHER                           7.55059924E+02
OOE.AGRIC.FOODBEV                            1.12269260E+01
OOE.AGRIC.ENERGY                             2.74626000E-01
OOE.AGRIC.OTHER                              1.99156800E+00
OOE.COAL.ENERGY                              1.47076000E-01
OOE.GAS.ENERGY                               1.64620000E-02
OOE.REFOIL.ENERGY                            6.14865800E+00
OOE.REFOIL.TRNSPCOMM                         9.67692100E+00
OOE.ELEC.ENERGY                              1.85518040E+01
OOE.ELEC.OTHER                               1.78815000E+00
OOE.ENERINT.ENERGY                           7.55300000E-03
OOE.ENERINT.TRNSPCOMM                        1.35290000E-02
OOE.ENERINT.OTHER                            6.42199700E+00
OOE.OTHERIND.FOODBEV                         7.97179590E+01
OOE.OTHERIND.ENERGY                          1.21973000E-01
OOE.OTHERIND.TRNSPCOMM                       6.04586490E+01
OOE.OTHERIND.OTHER                           2.48686366E+02
EEX.AGRIC.FOODBEV                            9.34990650E+01
EEX.AGRIC.ENERGY                             8.51655000E-01
EEX.AGRIC.OTHER                              9.47854100E+00
EEX.COAL.ENERGY                              3.85083000E-01
EEX.REFOIL.ENERGY                            1.22585720E+01
EEX.REFOIL.TRNSPCOMM                         2.32668460E+01
EEX.ELEC.ENERGY                              8.67773100E+00
EEX.ELEC.OTHER                               5.57536700E+00
EEX.ENERINT.ENERGY                           3.27560000E-02
EEX.ENERINT.TRNSPCOMM                        2.26000000E-02
EEX.ENERINT.OTHER                            1.77074640E+01
EEX.OTHERIND.FOODBEV                         1.34126111E+02
EEX.OTHERIND.ENERGY                          3.48620000E-02
EEX.OTHERIND.TRNSPCOMM                       2.91151940E+01
EEX.OTHERIND.OTHER                           1.86804177E+02
CHN.AGRIC.FOODBEV                            2.94292480E+01
CHN.AGRIC.ENERGY                             5.93160000E-02
CHN.AGRIC.OTHER                              1.18227600E+00
CHN.COAL.ENERGY                              3.41784000E-01
CHN.GAS.ENERGY                               6.56701000E-01
CHN.REFOIL.ENERGY                            2.98607700E+00
CHN.REFOIL.TRNSPCOMM                         3.23173000E+00
CHN.ELEC.ENERGY                              3.76979300E+00
CHN.ELEC.OTHER                               4.07128000E-01
CHN.ENERINT.ENERGY                           4.20400000E-03
CHN.ENERINT.TRNSPCOMM                        8.25100000E-03
CHN.ENERINT.OTHER                            4.02239900E+00
CHN.OTHERIND.FOODBEV                         9.43184620E+01
CHN.OTHERIND.ENERGY                          5.02000000E-03
CHN.OTHERIND.TRNSPCOMM                       1.34202610E+01
CHN.OTHERIND.OTHER                           5.46854760E+01
FSU.AGRIC.FOODBEV                            2.82541090E+01
FSU.AGRIC.ENERGY                             1.09192000E-01
FSU.AGRIC.OTHER                              3.35910100E+00
FSU.COAL.ENERGY                              1.69280000E-01
FSU.GAS.ENERGY                               6.75724000E-01
FSU.REFOIL.ENERGY                            1.31709000E-01
FSU.REFOIL.TRNSPCOMM                         3.31900000E-02
FSU.ELEC.ENERGY                              1.67772000E+00
FSU.ELEC.OTHER                               2.79655000E-01
FSU.ENERINT.ENERGY                           5.46100000E-03
FSU.ENERINT.TRNSPCOMM                        2.49500000E-03
FSU.ENERINT.OTHER                            8.06329100E+00
FSU.OTHERIND.FOODBEV                         6.04103280E+01
FSU.OTHERIND.ENERGY                          6.16500000E-03
FSU.OTHERIND.TRNSPCOMM                       3.83743100E+00
FSU.OTHERIND.OTHER                           1.03654497E+02
IND.AGRIC.FOODBEV                            4.91989520E+01
IND.AGRIC.ENERGY                             1.98071400E+00
IND.AGRIC.OTHER                              3.76385600E+00
IND.COAL.ENERGY                              4.69090000E-02
IND.REFOIL.ENERGY                            1.64704500E+00
IND.REFOIL.TRNSPCOMM                         1.78462000E-01
IND.ELEC.ENERGY                              8.82211000E-01
IND.ELEC.OTHER                               9.08300000E-03
IND.ENERINT.ENERGY                           1.79390000E-02
IND.ENERINT.TRNSPCOMM                        3.52400000E-03
IND.ENERINT.OTHER                            1.63624200E+00
IND.OTHERIND.FOODBEV                         3.00877020E+01
IND.OTHERIND.ENERGY                          3.19890000E-02
IND.OTHERIND.TRNSPCOMM                       8.56110000E+00
IND.OTHERIND.OTHER                           3.32201540E+01
EET.AGRIC.FOODBEV                            6.01490400E+00
EET.AGRIC.ENERGY                             1.62460000E-02
EET.AGRIC.OTHER                              1.22795100E+00
EET.COAL.ENERGY                              2.88219000E-01
EET.GAS.ENERGY                               3.07972000E-01
EET.REFOIL.ENERGY                            1.69618200E+00
EET.REFOIL.TRNSPCOMM                         3.23798300E+00
EET.ELEC.ENERGY                              1.88223900E+00
EET.ELEC.OTHER                               4.48596000E-01
EET.ENERINT.ENERGY                           1.25100000E-03
EET.ENERINT.TRNSPCOMM                        4.22700000E-03
EET.ENERINT.OTHER                            3.83091800E+00
EET.OTHERIND.FOODBEV                         3.03243850E+01
EET.OTHERIND.ENERGY                          1.69300000E-03
EET.OTHERIND.TRNSPCOMM                       7.25640700E+00
EET.OTHERIND.OTHER                           5.24839820E+01
DAE.AGRIC.FOODBEV                            9.91413100E+00
DAE.AGRIC.ENERGY                             8.46870000E-02
DAE.AGRIC.OTHER                              9.22848000E-01
DAE.COAL.ENERGY                              1.25460000E-02
DAE.REFOIL.ENERGY                            1.59204700E+00
DAE.REFOIL.TRNSPCOMM                         1.89734100E+00
DAE.ELEC.ENERGY                              4.41377600E+00
DAE.ELEC.OTHER                               5.23237000E-01
DAE.ENERINT.ENERGY                           6.78000000E-03
DAE.ENERINT.TRNSPCOMM                        4.75700000E-03
DAE.ENERINT.OTHER                            3.57016700E+00
DAE.OTHERIND.FOODBEV                         4.57313960E+01
DAE.OTHERIND.ENERGY                          9.73100000E-03
DAE.OTHERIND.TRNSPCOMM                       9.93914900E+00
DAE.OTHERIND.OTHER                           6.37037460E+01
BRA.AGRIC.FOODBEV                            1.29922200E+00
BRA.AGRIC.ENERGY                             1.67379000E-01
BRA.AGRIC.OTHER                              3.59297100E+00
BRA.REFOIL.ENERGY                            6.37920500E+00
BRA.ELEC.ENERGY                              1.70794200E+00
BRA.ENERINT.OTHER                            3.03366200E+00
BRA.OTHERIND.FOODBEV                         1.71238830E+01
BRA.OTHERIND.TRNSPCOMM                       6.54416400E+00
BRA.OTHERIND.OTHER                           7.23282690E+01
ROW.AGRIC.FOODBEV                            2.49876940E+01
ROW.AGRIC.ENERGY                             1.54640000E-01
ROW.AGRIC.OTHER                              5.04945800E+00
ROW.COAL.ENERGY                              2.69647000E-01
ROW.GAS.ENERGY                               2.64571400E+00
ROW.REFOIL.ENERGY                            6.67696700E+00
ROW.REFOIL.TRNSPCOMM                         7.00871300E+00
ROW.ELEC.ENERGY                              1.51886470E+01
ROW.ELEC.OTHER                               2.39839800E+00
ROW.ENERINT.ENERGY                           4.51600000E-03
ROW.ENERINT.TRNSPCOMM                        2.75500000E-03
ROW.ENERINT.OTHER                            5.91763400E+00
ROW.OTHERIND.FOODBEV                         5.32650790E+01
ROW.OTHERIND.ENERGY                          1.43560000E-02
ROW.OTHERIND.TRNSPCOMM                       1.32599810E+01
ROW.OTHERIND.OTHER                           2.38751276E+02
/
PARAMETER XMC0(R,I,C)   Benchmark consumer demand matrix (imported) /
USA.AGRIC.FOODBEV                            5.15863000E-01
USA.AGRIC.ENERGY                             2.91700000E-03
USA.AGRIC.OTHER                              1.68896000E-01
USA.COAL.ENERGY                              9.30000000E-04
USA.GAS.ENERGY                               8.43483000E-01
USA.REFOIL.ENERGY                            1.92305600E+00
USA.REFOIL.TRNSPCOMM                         5.48756400E+00
USA.ELEC.ENERGY                              1.22650000E-01
USA.ELEC.OTHER                               3.84750000E-02
USA.ENERINT.ENERGY                           1.88400000E-03
USA.ENERINT.TRNSPCOMM                        9.74700000E-03
USA.ENERINT.OTHER                            5.23490800E+00
USA.OTHERIND.FOODBEV                         1.99470860E+01
USA.OTHERIND.ENERGY                          2.97900000E-03
USA.OTHERIND.TRNSPCOMM                       2.09965640E+01
USA.OTHERIND.OTHER                           9.42539470E+01
JPN.AGRIC.FOODBEV                            2.25182700E+00
JPN.AGRIC.ENERGY                             6.32699000E-01
JPN.AGRIC.OTHER                              5.00087000E-01
JPN.COAL.ENERGY                              1.39630000E-02
JPN.GAS.ENERGY                               5.03250000E-02
JPN.REFOIL.ENERGY                            2.15226500E+00
JPN.REFOIL.TRNSPCOMM                         5.33560000E-02
JPN.ENERINT.ENERGY                           1.92240000E-02
JPN.ENERINT.TRNSPCOMM                        8.64000000E-04
JPN.ENERINT.OTHER                            7.29342000E-01
JPN.OTHERIND.FOODBEV                         4.71541200E+00
JPN.OTHERIND.ENERGY                          3.49880000E-02
JPN.OTHERIND.TRNSPCOMM                       2.14241700E+00
JPN.OTHERIND.OTHER                           1.51135140E+01
EEC.AGRIC.FOODBEV                            8.32278100E+00
EEC.AGRIC.ENERGY                             7.62680000E-02
EEC.AGRIC.OTHER                              1.53752600E+00
EEC.COAL.ENERGY                              4.03285000E-01
EEC.GAS.ENERGY                               1.52796400E+00
EEC.REFOIL.ENERGY                            3.67930500E+00
EEC.REFOIL.TRNSPCOMM                         4.94179200E+00
EEC.ELEC.ENERGY                              1.98361000E-01
EEC.ELEC.OTHER                               3.06900000E-02
EEC.ENERINT.ENERGY                           5.99600000E-03
EEC.ENERINT.TRNSPCOMM                        1.12370000E-02
EEC.ENERINT.OTHER                            5.93954900E+00
EEC.OTHERIND.FOODBEV                         1.09690240E+01
EEC.OTHERIND.ENERGY                          3.61300000E-03
EEC.OTHERIND.TRNSPCOMM                       6.83827300E+00
EEC.OTHERIND.OTHER                           3.04128560E+01
OOE.AGRIC.FOODBEV                            1.83020800E+00
OOE.AGRIC.ENERGY                             4.47690000E-02
OOE.AGRIC.OTHER                              3.24665000E-01
OOE.COAL.ENERGY                              8.81460000E-02
OOE.GAS.ENERGY                               2.57000000E-03
OOE.REFOIL.ENERGY                            1.09945100E+00
OOE.REFOIL.TRNSPCOMM                         1.73034400E+00
OOE.ELEC.ENERGY                              8.77110000E-02
OOE.ELEC.OTHER                               8.45400000E-03
OOE.ENERINT.ENERGY                           3.60500000E-03
OOE.ENERINT.TRNSPCOMM                        6.45800000E-03
OOE.ENERINT.OTHER                            3.06535200E+00
OOE.OTHERIND.FOODBEV                         9.95535300E+00
OOE.OTHERIND.ENERGY                          1.52320000E-02
OOE.OTHERIND.TRNSPCOMM                       7.55020800E+00
OOE.OTHERIND.OTHER                           3.10564970E+01
EEX.AGRIC.FOODBEV                            7.13513100E+00
EEX.AGRIC.ENERGY                             6.49920000E-02
EEX.AGRIC.OTHER                              7.23329000E-01
EEX.COAL.ENERGY                              3.82730000E-02
EEX.REFOIL.ENERGY                            6.18846000E-01
EEX.REFOIL.TRNSPCOMM                         1.17457400E+00
EEX.ELEC.ENERGY                              3.90000000E-05
EEX.ELEC.OTHER                               2.50000000E-05
EEX.ENERINT.ENERGY                           1.31220000E-02
EEX.ENERINT.TRNSPCOMM                        9.05300000E-03
EEX.ENERINT.OTHER                            7.09354200E+00
EEX.OTHERIND.FOODBEV                         2.43767390E+01
EEX.OTHERIND.ENERGY                          6.33600000E-03
EEX.OTHERIND.TRNSPCOMM                       5.29153900E+00
EEX.OTHERIND.OTHER                           3.39507100E+01
CHN.AGRIC.FOODBEV                            3.93905000E-01
CHN.AGRIC.ENERGY                             7.94000000E-04
CHN.AGRIC.OTHER                              1.58250000E-02
CHN.COAL.ENERGY                              1.28980000E-02
CHN.GAS.ENERGY                               1.63740000E-02
CHN.REFOIL.ENERGY                            1.78110000E-02
CHN.REFOIL.TRNSPCOMM                         1.92760000E-02
CHN.ENERINT.ENERGY                           4.06000000E-04
CHN.ENERINT.TRNSPCOMM                        7.97000000E-04
CHN.ENERINT.OTHER                            3.88651000E-01
CHN.OTHERIND.FOODBEV                         1.08146450E+01
CHN.OTHERIND.ENERGY                          5.76000000E-04
CHN.OTHERIND.TRNSPCOMM                       1.53878000E+00
CHN.OTHERIND.OTHER                           6.27028900E+00
FSU.AGRIC.FOODBEV                            9.34107000E-01
FSU.AGRIC.ENERGY                             3.61000000E-03
FSU.AGRIC.OTHER                              1.11055000E-01
FSU.COAL.ENERGY                              3.74900000E-03
FSU.GAS.ENERGY                               7.32700000E-03
FSU.REFOIL.ENERGY                            2.17720000E-02
FSU.REFOIL.TRNSPCOMM                         5.48600000E-03
FSU.ELEC.ENERGY                              5.37000000E-04
FSU.ELEC.OTHER                               9.00000000E-05
FSU.ENERINT.ENERGY                           4.60000000E-04
FSU.ENERINT.TRNSPCOMM                        2.10000000E-04
FSU.ENERINT.OTHER                            6.79058000E-01
FSU.OTHERIND.FOODBEV                         4.54251300E+00
FSU.OTHERIND.ENERGY                          4.64000000E-04
FSU.OTHERIND.TRNSPCOMM                       2.88553000E-01
FSU.OTHERIND.OTHER                           7.79422900E+00
IND.AGRIC.FOODBEV                            6.21198000E-01
IND.AGRIC.ENERGY                             2.50090000E-02
IND.AGRIC.OTHER                              4.75230000E-02
IND.COAL.ENERGY                              4.27000000E-04
IND.REFOIL.ENERGY                            2.85732000E-01
IND.REFOIL.TRNSPCOMM                         3.09600000E-02
IND.ENERINT.ENERGY                           2.54500000E-03
IND.ENERINT.TRNSPCOMM                        5.00000000E-04
IND.ENERINT.OTHER                            2.32128000E-01
IND.OTHERIND.FOODBEV                         1.19331900E+00
IND.OTHERIND.ENERGY                          1.26900000E-03
IND.OTHERIND.TRNSPCOMM                       3.39545000E-01
IND.OTHERIND.OTHER                           1.31755600E+00
EET.AGRIC.FOODBEV                            1.45662000E-01
EET.AGRIC.ENERGY                             3.93000000E-04
EET.AGRIC.OTHER                              2.97370000E-02
EET.COAL.ENERGY                              2.79490000E-02
EET.GAS.ENERGY                               1.06051000E-01
EET.REFOIL.ENERGY                            1.33442000E-01
EET.REFOIL.TRNSPCOMM                         2.54738000E-01
EET.ELEC.ENERGY                              1.16821000E-01
EET.ELEC.OTHER                               2.78420000E-02
EET.ENERINT.ENERGY                           1.75000000E-04
EET.ENERINT.TRNSPCOMM                        5.90000000E-04
EET.ENERINT.OTHER                            5.35140000E-01
EET.OTHERIND.FOODBEV                         2.42451600E+00
EET.OTHERIND.ENERGY                          1.35000000E-04
EET.OTHERIND.TRNSPCOMM                       5.80169000E-01
EET.OTHERIND.OTHER                           4.19623500E+00
DAE.AGRIC.FOODBEV                            2.18385300E+00
DAE.AGRIC.ENERGY                             1.86550000E-02
DAE.AGRIC.OTHER                              2.03282000E-01
DAE.COAL.ENERGY                              1.54080000E-02
DAE.REFOIL.ENERGY                            4.40436000E-01
DAE.REFOIL.TRNSPCOMM                         5.24895000E-01
DAE.ELEC.ENERGY                              2.46500000E-03
DAE.ELEC.OTHER                               2.92000000E-04
DAE.ENERINT.ENERGY                           2.86300000E-03
DAE.ENERINT.TRNSPCOMM                        2.00900000E-03
DAE.ENERINT.OTHER                            1.50765400E+00
DAE.OTHERIND.FOODBEV                         9.53834400E+00
DAE.OTHERIND.ENERGY                          2.03000000E-03
DAE.OTHERIND.TRNSPCOMM                       2.07304000E+00
DAE.OTHERIND.OTHER                           1.32868950E+01
BRA.AGRIC.FOODBEV                            5.47680000E-02
BRA.AGRIC.ENERGY                             7.05600000E-03
BRA.AGRIC.OTHER                              1.51461000E-01
BRA.REFOIL.ENERGY                            1.11313000E-01
BRA.ENERINT.OTHER                            2.16254000E-01
BRA.OTHERIND.FOODBEV                         3.20496000E-01
BRA.OTHERIND.TRNSPCOMM                       1.22483000E-01
BRA.OTHERIND.OTHER                           1.35371900E+00
ROW.AGRIC.FOODBEV                            2.24064100E+00
ROW.AGRIC.ENERGY                             1.38670000E-02
ROW.AGRIC.OTHER                              4.52784000E-01
ROW.COAL.ENERGY                              2.58960000E-02
ROW.GAS.ENERGY                               1.41655000E-01
ROW.REFOIL.ENERGY                            3.95256000E-01
ROW.REFOIL.TRNSPCOMM                         4.14894000E-01
ROW.ELEC.ENERGY                              2.19358000E-01
ROW.ELEC.OTHER                               3.46380000E-02
ROW.ENERINT.ENERGY                           4.33300000E-03
ROW.ENERINT.TRNSPCOMM                        2.64300000E-03
ROW.ENERINT.OTHER                            5.67759500E+00
ROW.OTHERIND.FOODBEV                         8.42376300E+00
ROW.OTHERIND.ENERGY                          2.27000000E-03
ROW.OTHERIND.TRNSPCOMM                       2.09703900E+00
ROW.OTHERIND.OTHER                           3.77580230E+01
/
PARAMETER XDP0(R,I,J)   Benchmark intermediate demand for domestic goods /
USA.AGRIC.AGRIC                              4.09057870E+01
USA.AGRIC.COAL                               1.06450000E-02
USA.AGRIC.OIL                                2.50200000E-03
USA.AGRIC.GAS                                1.36900000E-03
USA.AGRIC.REFOIL                             9.68000000E-04
USA.AGRIC.ELEC                               1.93550000E-02
USA.AGRIC.ENERINT                            6.26060000E-01
USA.AGRIC.OTHERIND                           1.03634662E+02
USA.COAL.AGRIC                               2.73450000E-02
USA.COAL.REFOIL                              2.23740000E-02
USA.COAL.ELEC                                1.34763690E+01
USA.COAL.ENERINT                             4.32796000E+00
USA.COAL.OTHERIND                            4.58649400E+00
USA.OIL.REFOIL                               8.26521600E+01
USA.OIL.ENERINT                              3.43070900E+00
USA.GAS.REFOIL                               1.56100400E+00
USA.GAS.ELEC                                 3.25966160E+01
USA.GAS.OTHERIND                             4.42238000E-01
USA.REFOIL.AGRIC                             7.24160000E+00
USA.REFOIL.COAL                              6.48980000E-01
USA.REFOIL.OIL                               2.39916000E-01
USA.REFOIL.GAS                               1.31325000E-01
USA.REFOIL.REFOIL                            9.72563500E+00
USA.REFOIL.ELEC                              1.33844550E+01
USA.REFOIL.ENERINT                           6.21344600E+00
USA.REFOIL.OTHERIND                          5.54082660E+01
USA.ELEC.AGRIC                               4.09908000E+00
USA.ELEC.COAL                                8.38636000E-01
USA.ELEC.OIL                                 1.17689600E+00
USA.ELEC.GAS                                 6.44209000E-01
USA.ELEC.REFOIL                              5.25536600E+00
USA.ELEC.ELEC                                4.47695020E+01
USA.ELEC.ENERINT                             2.21695830E+01
USA.ELEC.OTHERIND                            6.46578670E+01
USA.ENERINT.AGRIC                            8.83112300E+00
USA.ENERINT.COAL                             6.31538000E-01
USA.ENERINT.OIL                              6.73098000E-01
USA.ENERINT.GAS                              3.68440000E-01
USA.ENERINT.REFOIL                           4.78759100E+00
USA.ENERINT.ELEC                             7.21283000E-01
USA.ENERINT.ENERINT                          9.98424110E+01
USA.ENERINT.OTHERIND                         2.02882664E+02
USA.OTHERIND.AGRIC                           5.15344300E+01
USA.OTHERIND.COAL                            6.59244800E+00
USA.OTHERIND.OIL                             1.33842100E+01
USA.OTHERIND.GAS                             7.32624000E+00
USA.OTHERIND.REFOIL                          1.96459780E+01
USA.OTHERIND.ELEC                            2.24661970E+01
USA.OTHERIND.ENERINT                         1.01730315E+02
USA.OTHERIND.OTHERIND                        1.91935517E+03
JPN.AGRIC.AGRIC                              6.75519000E+00
JPN.AGRIC.COAL                               7.67610000E-02
JPN.AGRIC.OIL                                1.10000000E-05
JPN.AGRIC.GAS                                2.40000000E-05
JPN.AGRIC.ENERINT                            2.55819000E-01
JPN.AGRIC.OTHERIND                           4.67906930E+01
JPN.COAL.AGRIC                               6.33000000E-04
JPN.COAL.ELEC                                1.47104300E+00
JPN.COAL.ENERINT                             7.76790200E+00
JPN.COAL.OTHERIND                            2.96341200E+00
JPN.OIL.REFOIL                               1.09984000E-01
JPN.OIL.ELEC                                 1.00640000E-02
JPN.OIL.OTHERIND                             3.11000000E-04
JPN.GAS.OIL                                  2.24000000E-04
JPN.GAS.ELEC                                 4.51511000E-01
JPN.GAS.ENERINT                              1.13900000E-02
JPN.GAS.OTHERIND                             2.10600000E-03
JPN.REFOIL.AGRIC                             1.87220500E+00
JPN.REFOIL.COAL                              8.59807000E-01
JPN.REFOIL.OIL                               3.49200000E-03
JPN.REFOIL.GAS                               5.33100000E-03
JPN.REFOIL.REFOIL                            7.71015000E-01
JPN.REFOIL.ELEC                              5.32296500E+00
JPN.REFOIL.ENERINT                           7.01396100E+00
JPN.REFOIL.OTHERIND                          2.67794120E+01
JPN.ELEC.AGRIC                               3.96487000E-01
JPN.ELEC.COAL                                2.82262000E-01
JPN.ELEC.OIL                                 7.53400000E-03
JPN.ELEC.GAS                                 3.38440000E-02
JPN.ELEC.REFOIL                              3.61441000E-01
JPN.ELEC.ELEC                                2.43925600E+00
JPN.ELEC.ENERINT                             1.27708170E+01
JPN.ELEC.OTHERIND                            4.07296600E+01
JPN.ENERINT.AGRIC                            3.32547400E+00
JPN.ENERINT.COAL                             1.05444000E-01
JPN.ENERINT.GAS                              9.40000000E-05
JPN.ENERINT.REFOIL                           4.54255000E-01
JPN.ENERINT.ELEC                             2.22691000E-01
JPN.ENERINT.ENERINT                          1.08102148E+02
JPN.ENERINT.OTHERIND                         1.27435820E+02
JPN.OTHERIND.AGRIC                           1.72760650E+01
JPN.OTHERIND.COAL                            2.55293200E+00
JPN.OTHERIND.OIL                             3.32490000E-02
JPN.OTHERIND.GAS                             6.65480000E-02
JPN.OTHERIND.REFOIL                          5.40057600E+00
JPN.OTHERIND.ELEC                            1.54271830E+01
JPN.OTHERIND.ENERINT                         5.53105290E+01
JPN.OTHERIND.OTHERIND                        8.37746708E+02
EEC.AGRIC.AGRIC                              2.94454960E+01
EEC.AGRIC.COAL                               2.45600000E-02
EEC.AGRIC.REFOIL                             1.16000000E-03
EEC.AGRIC.ELEC                               1.90000000E-03
EEC.AGRIC.ENERINT                            7.22201000E-01
EEC.AGRIC.OTHERIND                           1.08425317E+02
EEC.COAL.AGRIC                               3.63440000E-02
EEC.COAL.ELEC                                9.77501700E+00
EEC.COAL.ENERINT                             5.34458900E+00
EEC.COAL.OTHERIND                            2.46855900E+00
EEC.OIL.REFOIL                               2.40773320E+01
EEC.OIL.ENERINT                              2.20000000E-05
EEC.OIL.OTHERIND                             1.76140000E-02
EEC.GAS.AGRIC                                4.07790000E-02
EEC.GAS.COAL                                 2.67000000E-02
EEC.GAS.REFOIL                               1.82727800E+00
EEC.GAS.ELEC                                 1.73228340E+01
EEC.GAS.ENERINT                              2.62918200E+00
EEC.GAS.OTHERIND                             2.24933300E+00
EEC.REFOIL.AGRIC                             4.96002100E+00
EEC.REFOIL.COAL                              1.82567000E-01
EEC.REFOIL.OIL                               3.15800000E-03
EEC.REFOIL.GAS                               3.36900000E-03
EEC.REFOIL.REFOIL                            7.95636400E+00
EEC.REFOIL.ELEC                              1.17530010E+01
EEC.REFOIL.ENERINT                           1.32290800E+01
EEC.REFOIL.OTHERIND                          4.32737320E+01
EEC.ELEC.AGRIC                               2.73517500E+00
EEC.ELEC.COAL                                1.26165400E+00
EEC.ELEC.OIL                                 2.83450000E-02
EEC.ELEC.GAS                                 1.21561000E-01
EEC.ELEC.REFOIL                              7.69108000E-01
EEC.ELEC.ELEC                                1.23457570E+01
EEC.ELEC.ENERINT                             1.99764540E+01
EEC.ELEC.OTHERIND                            5.34753190E+01
EEC.ENERINT.AGRIC                            1.18242380E+01
EEC.ENERINT.COAL                             6.23938000E-01
EEC.ENERINT.OIL                              6.42560000E-02
EEC.ENERINT.GAS                              7.63910000E-02
EEC.ENERINT.REFOIL                           1.34855100E+00
EEC.ENERINT.ELEC                             3.22785600E+00
EEC.ENERINT.ENERINT                          1.08553733E+02
EEC.ENERINT.OTHERIND                         1.17349160E+02
EEC.OTHERIND.AGRIC                           4.30385030E+01
EEC.OTHERIND.COAL                            5.10432200E+00
EEC.OTHERIND.OIL                             3.46759600E+00
EEC.OTHERIND.GAS                             2.61241100E+00
EEC.OTHERIND.REFOIL                          6.67081000E+00
EEC.OTHERIND.ELEC                            1.51410090E+01
EEC.OTHERIND.ENERINT                         6.81045560E+01
EEC.OTHERIND.OTHERIND                        1.89500355E+03
OOE.AGRIC.AGRIC                              1.31156490E+01
OOE.AGRIC.COAL                               1.89250000E-02
OOE.AGRIC.OIL                                1.70800000E-03
OOE.AGRIC.GAS                                2.55000000E-04
OOE.AGRIC.REFOIL                             6.07000000E-04
OOE.AGRIC.ELEC                               1.80570000E-02
OOE.AGRIC.ENERINT                            1.05076500E+00
OOE.AGRIC.OTHERIND                           2.90857730E+01
OOE.COAL.AGRIC                               1.13750000E-02
OOE.COAL.REFOIL                              1.34160000E-02
OOE.COAL.ELEC                                1.52787300E+00
OOE.COAL.ENERINT                             5.26272000E-01
OOE.COAL.OTHERIND                            4.01932000E-01
OOE.OIL.AGRIC                                1.94200000E-03
OOE.OIL.REFOIL                               1.25308820E+01
OOE.OIL.ELEC                                 1.56400000E-03
OOE.OIL.ENERINT                              1.00300000E-02
OOE.OIL.OTHERIND                             2.86684000E-01
OOE.GAS.COAL                                 2.00000000E-06
OOE.GAS.ELEC                                 7.37732900E+00
OOE.GAS.OTHERIND                             3.86510000E-02
OOE.REFOIL.AGRIC                             2.73669100E+00
OOE.REFOIL.COAL                              7.13060000E-02
OOE.REFOIL.OIL                               5.44150000E-02
OOE.REFOIL.GAS                               3.81890000E-02
OOE.REFOIL.REFOIL                            3.89613900E+00
OOE.REFOIL.ELEC                              1.74969000E+00
OOE.REFOIL.ENERINT                           3.75482300E+00
OOE.REFOIL.OTHERIND                          1.21108700E+01
OOE.ELEC.AGRIC                               8.82986000E-01
OOE.ELEC.COAL                                1.50056000E-01
OOE.ELEC.OIL                                 1.80378000E-01
OOE.ELEC.GAS                                 1.30445000E-01
OOE.ELEC.REFOIL                              9.67340000E-02
OOE.ELEC.ELEC                                7.59704200E+00
OOE.ELEC.ENERINT                             6.83160200E+00
OOE.ELEC.OTHERIND                            1.51146510E+01
OOE.ENERINT.AGRIC                            2.10854700E+00
OOE.ENERINT.COAL                             9.25310000E-02
OOE.ENERINT.OIL                              1.06121000E-01
OOE.ENERINT.GAS                              8.00910000E-02
OOE.ENERINT.REFOIL                           7.15432000E-01
OOE.ENERINT.ELEC                             3.78864000E-01
OOE.ENERINT.ENERINT                          1.67719460E+01
OOE.ENERINT.OTHERIND                         2.73780990E+01
OOE.OTHERIND.AGRIC                           1.80162870E+01
OOE.OTHERIND.COAL                            1.83676200E+00
OOE.OTHERIND.OIL                             4.86903900E+00
OOE.OTHERIND.GAS                             3.36081500E+00
OOE.OTHERIND.REFOIL                          6.25038100E+00
OOE.OTHERIND.ELEC                            5.78220800E+00
OOE.OTHERIND.ENERINT                         2.28282060E+01
OOE.OTHERIND.OTHERIND                        5.85126147E+02
EEX.AGRIC.AGRIC                              3.11134930E+01
EEX.AGRIC.COAL                               3.93600000E-03
EEX.AGRIC.OIL                                3.99700000E-03
EEX.AGRIC.GAS                                6.25000000E-04
EEX.AGRIC.REFOIL                             1.79900000E-03
EEX.AGRIC.ELEC                               1.03730000E-02
EEX.AGRIC.ENERINT                            1.95243000E-01
EEX.AGRIC.OTHERIND                           3.05322470E+01
EEX.COAL.AGRIC                               8.27100000E-03
EEX.COAL.REFOIL                              2.02170000E-02
EEX.COAL.ELEC                                1.09869900E+00
EEX.COAL.ENERINT                             4.96678000E-01
EEX.COAL.OTHERIND                            3.37298000E-01
EEX.OIL.REFOIL                               5.03006670E+01
EEX.OIL.ENERINT                              9.00820000E-02
EEX.GAS.REFOIL                               7.11160000E-02
EEX.GAS.ELEC                                 1.42006320E+01
EEX.REFOIL.AGRIC                             1.02763600E+00
EEX.REFOIL.COAL                              1.89230000E-01
EEX.REFOIL.OIL                               1.36091200E+00
EEX.REFOIL.GAS                               1.13060000E-01
EEX.REFOIL.REFOIL                            4.91587000E-01
EEX.REFOIL.ELEC                              1.15710540E+01
EEX.REFOIL.ENERINT                           6.01019400E+00
EEX.REFOIL.OTHERIND                          1.56576390E+01
EEX.ELEC.AGRIC                               3.57220000E-01
EEX.ELEC.COAL                                2.34667000E-01
EEX.ELEC.OIL                                 1.89939900E+00
EEX.ELEC.GAS                                 1.83727000E-01
EEX.ELEC.REFOIL                              1.70166000E-01
EEX.ELEC.ELEC                                8.45017000E-01
EEX.ELEC.ENERINT                             7.62965800E+00
EEX.ELEC.OTHERIND                            1.12278840E+01
EEX.ENERINT.AGRIC                            2.56012200E+00
EEX.ENERINT.COAL                             1.87904000E-01
EEX.ENERINT.OIL                              7.49289000E-01
EEX.ENERINT.GAS                              1.44569000E-01
EEX.ENERINT.REFOIL                           4.19755200E+00
EEX.ENERINT.ELEC                             2.73426000E-01
EEX.ENERINT.ENERINT                          1.90115230E+01
EEX.ENERINT.OTHERIND                         2.65199510E+01
EEX.OTHERIND.AGRIC                           1.00887580E+01
EEX.OTHERIND.COAL                            1.09956900E+00
EEX.OTHERIND.OIL                             8.19838300E+00
EEX.OTHERIND.GAS                             1.22059900E+00
EEX.OTHERIND.REFOIL                          1.21946560E+01
EEX.OTHERIND.ELEC                            4.93952400E+00
EEX.OTHERIND.ENERINT                         1.16605390E+01
EEX.OTHERIND.OTHERIND                        2.14479452E+02
CHN.AGRIC.AGRIC                              3.64561080E+01
CHN.AGRIC.COAL                               3.33905000E-01
CHN.AGRIC.ENERINT                            8.84626600E+00
CHN.AGRIC.OTHERIND                           9.30229810E+01
CHN.COAL.AGRIC                               5.11003000E-01
CHN.COAL.OIL                                 9.06800000E-03
CHN.COAL.GAS                                 6.22000000E-04
CHN.COAL.ELEC                                3.18925000E+00
CHN.COAL.ENERINT                             2.75724900E+00
CHN.COAL.OTHERIND                            3.77595900E+00
CHN.OIL.REFOIL                               1.62564570E+01
CHN.OIL.ELEC                                 1.16507600E+00
CHN.OIL.ENERINT                              1.01906700E+00
CHN.OIL.OTHERIND                             5.15806000E-01
CHN.GAS.ELEC                                 4.01075000E-01
CHN.GAS.ENERINT                              3.50812000E-01
CHN.GAS.OTHERIND                             1.77565000E-01
CHN.REFOIL.AGRIC                             2.83574100E+00
CHN.REFOIL.COAL                              9.83750000E-02
CHN.REFOIL.OIL                               1.79117000E-01
CHN.REFOIL.GAS                               1.22770000E-02
CHN.REFOIL.REFOIL                            2.99623000E-01
CHN.REFOIL.ELEC                              1.09130300E+00
CHN.REFOIL.ENERINT                           3.24725600E+00
CHN.REFOIL.OTHERIND                          5.64848600E+00
CHN.ELEC.AGRIC                               4.76254000E-01
CHN.ELEC.COAL                                3.25385000E-01
CHN.ELEC.OIL                                 1.13309000E-01
CHN.ELEC.GAS                                 7.76700000E-03
CHN.ELEC.REFOIL                              8.28570000E-02
CHN.ELEC.ELEC                                1.41523600E+00
CHN.ELEC.ENERINT                             2.26138300E+00
CHN.ELEC.OTHERIND                            1.89951900E+00
CHN.ENERINT.AGRIC                            1.43087640E+01
CHN.ENERINT.COAL                             5.90640000E-01
CHN.ENERINT.OIL                              6.64903000E-01
CHN.ENERINT.GAS                              4.55750000E-02
CHN.ENERINT.REFOIL                           1.82794000E-01
CHN.ENERINT.ELEC                             1.23293000E-01
CHN.ENERINT.ENERINT                          3.76085040E+01
CHN.ENERINT.OTHERIND                         7.13247560E+01
CHN.OTHERIND.AGRIC                           3.42121300E+00
CHN.OTHERIND.COAL                            2.72154300E+00
CHN.OTHERIND.OIL                             1.55337100E+00
CHN.OTHERIND.GAS                             1.06473000E-01
CHN.OTHERIND.REFOIL                          3.11814000E-01
CHN.OTHERIND.ELEC                            2.60266000E-01
CHN.OTHERIND.ENERINT                         1.89062710E+01
CHN.OTHERIND.OTHERIND                        1.40162609E+02
FSU.AGRIC.AGRIC                              2.67102900E+01
FSU.AGRIC.COAL                               6.57000000E-04
FSU.AGRIC.ELEC                               4.92000000E-04
FSU.AGRIC.ENERINT                            5.11258000E-01
FSU.AGRIC.OTHERIND                           8.32452730E+01
FSU.COAL.AGRIC                               3.15573000E-01
FSU.COAL.OIL                                 2.18000000E-04
FSU.COAL.GAS                                 1.55000000E-04
FSU.COAL.ELEC                                3.06591300E+00
FSU.COAL.ENERINT                             3.43458800E+00
FSU.COAL.OTHERIND                            1.11826000E+00
FSU.OIL.AGRIC                                1.09207000E+00
FSU.OIL.COAL                                 1.98380000E-02
FSU.OIL.REFOIL                               1.57526200E+00
FSU.OIL.ELEC                                 3.93825200E+00
FSU.OIL.ENERINT                              1.09464400E+00
FSU.OIL.OTHERIND                             3.77883000E+00
FSU.GAS.AGRIC                                7.16443000E-01
FSU.GAS.COAL                                 1.30140000E-02
FSU.GAS.ELEC                                 2.58365600E+00
FSU.GAS.ENERINT                              7.18132000E-01
FSU.GAS.OTHERIND                             3.51272100E+00
FSU.REFOIL.AGRIC                             5.10207000E-01
FSU.REFOIL.COAL                              4.15700000E-03
FSU.REFOIL.OIL                               1.68650000E-02
FSU.REFOIL.GAS                               1.19300000E-02
FSU.REFOIL.REFOIL                            1.22600000E-03
FSU.REFOIL.ELEC                              1.61200000E-03
FSU.REFOIL.ENERINT                           3.19774000E-01
FSU.REFOIL.OTHERIND                          2.90175000E-01
FSU.ELEC.AGRIC                               7.05767000E-01
FSU.ELEC.COAL                                3.35879000E-01
FSU.ELEC.OIL                                 6.09527000E-01
FSU.ELEC.GAS                                 4.31161000E-01
FSU.ELEC.REFOIL                              9.73700000E-03
FSU.ELEC.ELEC                                1.57311000E-01
FSU.ELEC.ENERINT                             4.62614700E+00
FSU.ELEC.OTHERIND                            7.54048500E+00
FSU.ENERINT.AGRIC                            3.81636100E+00
FSU.ENERINT.COAL                             4.40087000E-01
FSU.ENERINT.OIL                              1.83009000E-01
FSU.ENERINT.GAS                              1.29455000E-01
FSU.ENERINT.REFOIL                           3.36290000E-02
FSU.ENERINT.ELEC                             2.05214000E-01
FSU.ENERINT.ENERINT                          3.77672870E+01
FSU.ENERINT.OTHERIND                         4.02861330E+01
FSU.OTHERIND.AGRIC                           1.87830510E+01
FSU.OTHERIND.COAL                            1.22112000E+00
FSU.OTHERIND.OIL                             1.32823200E+00
FSU.OTHERIND.GAS                             9.39552000E-01
FSU.OTHERIND.REFOIL                          1.39705000E-01
FSU.OTHERIND.ELEC                            3.22830200E+00
FSU.OTHERIND.ENERINT                         1.26642270E+01
FSU.OTHERIND.OTHERIND                        1.65729544E+02
IND.AGRIC.AGRIC                              1.59055630E+01
IND.AGRIC.COAL                               9.67000000E-04
IND.AGRIC.REFOIL                             3.58400000E-03
IND.AGRIC.ELEC                               1.25540000E-02
IND.AGRIC.ENERINT                            6.44241000E-01
IND.AGRIC.OTHERIND                           1.55421220E+01
IND.COAL.AGRIC                               2.46410000E-02
IND.COAL.REFOIL                              3.05910000E-02
IND.COAL.ELEC                                1.05255700E+00
IND.COAL.ENERINT                             7.21197000E-01
IND.COAL.OTHERIND                            1.22943400E+00
IND.OIL.AGRIC                                3.00000000E-06
IND.OIL.REFOIL                               1.38486100E+00
IND.OIL.ELEC                                 3.04070000E-02
IND.OIL.ENERINT                              2.27530000E-02
IND.OIL.OTHERIND                             6.54100000E-03
IND.GAS.REFOIL                               2.51385000E-01
IND.GAS.ELEC                                 5.52000000E-03
IND.GAS.ENERINT                              4.13000000E-03
IND.GAS.OTHERIND                             2.96000000E-03
IND.REFOIL.AGRIC                             5.09999000E-01
IND.REFOIL.COAL                              4.63440000E-02
IND.REFOIL.OIL                               2.77410000E-02
IND.REFOIL.GAS                               2.83900000E-03
IND.REFOIL.REFOIL                            5.19428000E-01
IND.REFOIL.ELEC                              1.33077000E-01
IND.REFOIL.ENERINT                           8.37625000E-01
IND.REFOIL.OTHERIND                          2.99416500E+00
IND.ELEC.AGRIC                               4.44936000E-01
IND.ELEC.COAL                                1.63805000E-01
IND.ELEC.OIL                                 6.31500000E-03
IND.ELEC.GAS                                 6.46000000E-04
IND.ELEC.REFOIL                              3.18500000E-02
IND.ELEC.ELEC                                2.14588100E+00
IND.ELEC.ENERINT                             1.19932700E+00
IND.ELEC.OTHERIND                            3.09022800E+00
IND.ENERINT.AGRIC                            3.23229100E+00
IND.ENERINT.COAL                             7.69230000E-02
IND.ENERINT.OIL                              9.61000000E-04
IND.ENERINT.GAS                              9.80000000E-05
IND.ENERINT.REFOIL                           1.23647000E-01
IND.ENERINT.ELEC                             4.97050000E-02
IND.ENERINT.ENERINT                          6.30990700E+00
IND.ENERINT.OTHERIND                         1.21253660E+01
IND.OTHERIND.AGRIC                           5.72628200E+00
IND.OTHERIND.COAL                            6.63830000E-01
IND.OTHERIND.OIL                             2.12945000E-01
IND.OTHERIND.GAS                             2.17930000E-02
IND.OTHERIND.REFOIL                          6.26028000E-01
IND.OTHERIND.ELEC                            1.48929200E+00
IND.OTHERIND.ENERINT                         6.14800500E+00
IND.OTHERIND.OTHERIND                        5.33240130E+01
EET.AGRIC.AGRIC                              1.79663530E+01
EET.AGRIC.COAL                               6.16060000E-02
EET.AGRIC.GAS                                4.65200000E-03
EET.AGRIC.REFOIL                             2.85000000E-04
EET.AGRIC.ELEC                               8.80760000E-02
EET.AGRIC.ENERINT                            4.25894000E-01
EET.AGRIC.OTHERIND                           3.14133150E+01
EET.COAL.AGRIC                               2.09632000E-01
EET.COAL.REFOIL                              5.45070000E-01
EET.COAL.ELEC                                4.08854800E+00
EET.COAL.ENERINT                             9.17801000E-01
EET.COAL.OTHERIND                            1.26509900E+00
EET.OIL.AGRIC                                1.60400000E-02
EET.OIL.GAS                                  9.65200000E-03
EET.OIL.REFOIL                               1.35250100E+00
EET.OIL.ELEC                                 4.35000000E-04
EET.OIL.ENERINT                              2.66230000E-02
EET.OIL.OTHERIND                             9.47900000E-03
EET.GAS.AGRIC                                4.61720000E-02
EET.GAS.OIL                                  4.92000000E-04
EET.GAS.REFOIL                               8.98558000E-01
EET.GAS.ELEC                                 1.27805800E+00
EET.GAS.ENERINT                              4.23200000E-03
EET.GAS.OTHERIND                             4.41955000E-01
EET.REFOIL.AGRIC                             1.28995600E+00
EET.REFOIL.COAL                              2.19660000E-01
EET.REFOIL.OIL                               7.87000000E-03
EET.REFOIL.GAS                               2.71200000E-03
EET.REFOIL.REFOIL                            1.03968300E+00
EET.REFOIL.ELEC                              9.35596000E-01
EET.REFOIL.ENERINT                           3.11373800E+00
EET.REFOIL.OTHERIND                          5.34004700E+00
EET.ELEC.AGRIC                               8.80483000E-01
EET.ELEC.COAL                                4.15016000E-01
EET.ELEC.OIL                                 1.71620000E-02
EET.ELEC.GAS                                 1.09220000E-02
EET.ELEC.REFOIL                              6.06042000E-01
EET.ELEC.ELEC                                2.08706500E+00
EET.ELEC.ENERINT                             3.14834800E+00
EET.ELEC.OTHERIND                            7.24930600E+00
EET.ENERINT.AGRIC                            2.76926400E+00
EET.ENERINT.COAL                             2.94652000E-01
EET.ENERINT.OIL                              2.21770000E-02
EET.ENERINT.GAS                              7.07600000E-03
EET.ENERINT.REFOIL                           6.73067000E-01
EET.ENERINT.ELEC                             8.30646000E-01
EET.ENERINT.ENERINT                          2.93492430E+01
EET.ENERINT.OTHERIND                         2.55754680E+01
EET.OTHERIND.AGRIC                           1.32164690E+01
EET.OTHERIND.COAL                            3.42027400E+00
EET.OTHERIND.OIL                             1.73277000E-01
EET.OTHERIND.GAS                             1.99459000E-01
EET.OTHERIND.REFOIL                          3.28352000E+00
EET.OTHERIND.ELEC                            2.78185600E+00
EET.OTHERIND.ENERINT                         1.59252660E+01
EET.OTHERIND.OTHERIND                        1.32100178E+02
DAE.AGRIC.AGRIC                              3.22943600E+00
DAE.AGRIC.COAL                               2.62410000E-02
DAE.AGRIC.OIL                                2.00000000E-06
DAE.AGRIC.GAS                                6.00000000E-06
DAE.AGRIC.REFOIL                             3.29000000E-04
DAE.AGRIC.ELEC                               6.66000000E-04
DAE.AGRIC.ENERINT                            7.69470000E-02
DAE.AGRIC.OTHERIND                           1.71989070E+01
DAE.COAL.AGRIC                               4.83300000E-03
DAE.COAL.REFOIL                              5.45175000E-01
DAE.COAL.ELEC                                4.53402000E-01
DAE.COAL.ENERINT                             1.36545000E-01
DAE.COAL.OTHERIND                            2.09280000E-01
DAE.OIL.REFOIL                               1.84397000E-01
DAE.OIL.ELEC                                 7.10000000E-04
DAE.OIL.ENERINT                              2.18000000E-04
DAE.GAS.REFOIL                               4.62160000E-02
DAE.GAS.ELEC                                 4.24591000E-01
DAE.GAS.ENERINT                              4.01800000E-03
DAE.GAS.OTHERIND                             1.24571000E-01
DAE.REFOIL.AGRIC                             1.18769300E+00
DAE.REFOIL.COAL                              1.97190000E-02
DAE.REFOIL.OIL                               7.86000000E-04
DAE.REFOIL.GAS                               3.60000000E-03
DAE.REFOIL.REFOIL                            2.30924000E+00
DAE.REFOIL.ELEC                              2.82788000E+00
DAE.REFOIL.ENERINT                           2.27568100E+00
DAE.REFOIL.OTHERIND                          8.69162400E+00
DAE.ELEC.AGRIC                               8.45510000E-02
DAE.ELEC.COAL                                8.06170000E-02
DAE.ELEC.OIL                                 2.18400000E-03
DAE.ELEC.GAS                                 4.14700000E-03
DAE.ELEC.REFOIL                              3.58188000E-01
DAE.ELEC.ELEC                                1.26494600E+00
DAE.ELEC.ENERINT                             2.01937800E+00
DAE.ELEC.OTHERIND                            7.01901300E+00
DAE.ENERINT.AGRIC                            1.43076900E+00
DAE.ENERINT.COAL                             3.93160000E-02
DAE.ENERINT.OIL                              1.45900000E-03
DAE.ENERINT.GAS                              5.33700000E-03
DAE.ENERINT.REFOIL                           4.09153000E-01
DAE.ENERINT.ELEC                             2.22621000E-01
DAE.ENERINT.ENERINT                          1.77648770E+01
DAE.ENERINT.OTHERIND                         2.02747420E+01
DAE.OTHERIND.AGRIC                           5.96441700E+00
DAE.OTHERIND.COAL                            2.87264000E-01
DAE.OTHERIND.OIL                             2.45990000E-02
DAE.OTHERIND.GAS                             5.85770000E-02
DAE.OTHERIND.REFOIL                          2.59910100E+00
DAE.OTHERIND.ELEC                            1.61526600E+00
DAE.OTHERIND.ENERINT                         8.55409300E+00
DAE.OTHERIND.OTHERIND                        1.43111410E+02
BRA.AGRIC.AGRIC                              4.55515800E+00
BRA.AGRIC.COAL                               7.67000000E-04
BRA.AGRIC.REFOIL                             7.74000000E-04
BRA.AGRIC.ELEC                               7.40900000E-03
BRA.AGRIC.ENERINT                            7.80911000E-01
BRA.AGRIC.OTHERIND                           1.64549890E+01
BRA.COAL.REFOIL                              1.61000000E-04
BRA.COAL.ELEC                                1.68370000E-02
BRA.COAL.ENERINT                             2.14509000E-01
BRA.COAL.OTHERIND                            2.79730000E-02
BRA.OIL.REFOIL                               2.41660400E+00
BRA.OIL.ENERINT                              1.40700000E-03
BRA.OIL.OTHERIND                             2.71507000E-01
BRA.GAS.REFOIL                               2.17418000E-01
BRA.GAS.OTHERIND                             2.46090000E-02
BRA.REFOIL.AGRIC                             9.34251000E-01
BRA.REFOIL.COAL                              5.61300000E-03
BRA.REFOIL.OIL                               1.41190000E-02
BRA.REFOIL.GAS                               7.12000000E-04
BRA.REFOIL.REFOIL                            2.10471200E+00
BRA.REFOIL.ELEC                              1.98393000E-01
BRA.REFOIL.ENERINT                           2.50584600E+00
BRA.REFOIL.OTHERIND                          1.09487570E+01
BRA.ELEC.AGRIC                               8.00660000E-02
BRA.ELEC.COAL                                1.42760000E-02
BRA.ELEC.OIL                                 4.02220000E-02
BRA.ELEC.GAS                                 2.94400000E-03
BRA.ELEC.REFOIL                              8.38830000E-02
BRA.ELEC.ELEC                                2.02957900E+00
BRA.ELEC.ENERINT                             5.29917000E-01
BRA.ELEC.OTHERIND                            2.07458500E+00
BRA.ENERINT.AGRIC                            3.05471800E+00
BRA.ENERINT.COAL                             2.66530000E-02
BRA.ENERINT.OIL                              4.02270000E-02
BRA.ENERINT.GAS                              2.74900000E-03
BRA.ENERINT.REFOIL                           1.88977000E-01
BRA.ENERINT.ELEC                             7.20700000E-03
BRA.ENERINT.ENERINT                          1.26494860E+01
BRA.ENERINT.OTHERIND                         1.86543080E+01
BRA.OTHERIND.AGRIC                           4.73253100E+00
BRA.OTHERIND.COAL                            1.59180000E-01
BRA.OTHERIND.OIL                             9.47584000E-01
BRA.OTHERIND.GAS                             4.51520000E-02
BRA.OTHERIND.REFOIL                          1.13028800E+00
BRA.OTHERIND.ELEC                            1.62308600E+00
BRA.OTHERIND.ENERINT                         8.80315900E+00
BRA.OTHERIND.OTHERIND                        1.46323637E+02
ROW.AGRIC.AGRIC                              2.55333860E+01
ROW.AGRIC.COAL                               3.35800000E-03
ROW.AGRIC.OIL                                9.50000000E-04
ROW.AGRIC.GAS                                5.53000000E-04
ROW.AGRIC.REFOIL                             7.49000000E-04
ROW.AGRIC.ELEC                               5.59000000E-03
ROW.AGRIC.ENERINT                            1.84035000E-01
ROW.AGRIC.OTHERIND                           3.16904970E+01
ROW.COAL.AGRIC                               6.78100000E-03
ROW.COAL.REFOIL                              3.85500000E-03
ROW.COAL.ELEC                                2.78366500E+00
ROW.COAL.ENERINT                             2.54936000E-01
ROW.COAL.OTHERIND                            5.33768000E-01
ROW.OIL.REFOIL                               2.43552910E+01
ROW.GAS.COAL                                 3.07028000E-01
ROW.GAS.REFOIL                               1.63575000E-01
ROW.GAS.ELEC                                 5.51591700E+00
ROW.GAS.ENERINT                              1.92453400E+00
ROW.GAS.OTHERIND                             1.05102000E-01
ROW.REFOIL.AGRIC                             1.93171500E+00
ROW.REFOIL.COAL                              1.12261000E-01
ROW.REFOIL.OIL                               1.52179000E-01
ROW.REFOIL.GAS                               1.71940000E-02
ROW.REFOIL.REFOIL                            9.51160100E+00
ROW.REFOIL.ELEC                              1.07243910E+01
ROW.REFOIL.ENERINT                           2.87088500E+00
ROW.REFOIL.OTHERIND                          1.66677930E+01
ROW.ELEC.AGRIC                               7.11698000E-01
ROW.ELEC.COAL                                1.06934000E-01
ROW.ELEC.OIL                                 3.38700000E-01
ROW.ELEC.GAS                                 3.89320000E-02
ROW.ELEC.REFOIL                              5.16749000E-01
ROW.ELEC.ELEC                                4.42303200E+00
ROW.ELEC.ENERINT                             3.91099100E+00
ROW.ELEC.OTHERIND                            1.06857960E+01
ROW.ENERINT.AGRIC                            8.64092000E-01
ROW.ENERINT.COAL                             3.20170000E-02
ROW.ENERINT.OIL                              1.08006000E-01
ROW.ENERINT.GAS                              5.50320000E-02
ROW.ENERINT.REFOIL                           5.94001000E-01
ROW.ENERINT.ELEC                             6.42220000E-02
ROW.ENERINT.ENERINT                          2.85152600E+00
ROW.ENERINT.OTHERIND                         1.36830750E+01
ROW.OTHERIND.AGRIC                           1.24619000E+01
ROW.OTHERIND.COAL                            9.50993000E-01
ROW.OTHERIND.OIL                             4.27985800E+00
ROW.OTHERIND.GAS                             2.27917700E+00
ROW.OTHERIND.REFOIL                          6.52899000E+00
ROW.OTHERIND.ELEC                            4.45293900E+00
ROW.OTHERIND.ENERINT                         7.42397600E+00
ROW.OTHERIND.OTHERIND                        3.37361592E+02
/
PARAMETER XMP0(R,I,J)   Benchmark intermediate demand for imported goods /
USA.AGRIC.AGRIC                              1.36792200E+00
USA.AGRIC.COAL                               3.56000000E-04
USA.AGRIC.OIL                                8.40000000E-05
USA.AGRIC.GAS                                4.60000000E-05
USA.AGRIC.REFOIL                             3.20000000E-05
USA.AGRIC.ELEC                               6.47000000E-04
USA.AGRIC.ENERINT                            2.09360000E-02
USA.AGRIC.OTHERIND                           3.46562600E+00
USA.COAL.AGRIC                               9.20000000E-05
USA.COAL.REFOIL                              7.60000000E-05
USA.COAL.ELEC                                4.55430000E-02
USA.COAL.ENERINT                             1.46260000E-02
USA.COAL.OTHERIND                            1.55000000E-02
USA.OIL.REFOIL                               2.65612900E+01
USA.OIL.ENERINT                              1.10250100E+00
USA.GAS.REFOIL                               1.10344000E-01
USA.GAS.ELEC                                 2.30417900E+00
USA.GAS.OTHERIND                             3.12610000E-02
USA.REFOIL.AGRIC                             8.93344000E-01
USA.REFOIL.COAL                              8.00600000E-02
USA.REFOIL.OIL                               2.95970000E-02
USA.REFOIL.GAS                               1.62010000E-02
USA.REFOIL.REFOIL                            1.19978200E+00
USA.REFOIL.ELEC                              1.65114400E+00
USA.REFOIL.ENERINT                           7.66508000E-01
USA.REFOIL.OTHERIND                          6.83532100E+00
USA.ELEC.AGRIC                               6.89100000E-03
USA.ELEC.COAL                                1.41000000E-03
USA.ELEC.OIL                                 1.97900000E-03
USA.ELEC.GAS                                 1.08300000E-03
USA.ELEC.REFOIL                              8.83500000E-03
USA.ELEC.ELEC                                7.52660000E-02
USA.ELEC.ENERINT                             3.72710000E-02
USA.ELEC.OTHERIND                            1.08703000E-01
USA.ENERINT.AGRIC                            1.01380900E+00
USA.ENERINT.COAL                             7.25000000E-02
USA.ENERINT.OIL                              7.72710000E-02
USA.ENERINT.GAS                              4.22970000E-02
USA.ENERINT.REFOIL                           5.49613000E-01
USA.ENERINT.ELEC                             8.28030000E-02
USA.ENERINT.ENERINT                          1.14618610E+01
USA.ENERINT.OTHERIND                         2.32908330E+01
USA.OTHERIND.AGRIC                           3.13419300E+00
USA.OTHERIND.COAL                            4.00936000E-01
USA.OTHERIND.OIL                             8.13994000E-01
USA.OTHERIND.GAS                             4.45563000E-01
USA.OTHERIND.REFOIL                          1.19481800E+00
USA.OTHERIND.ELEC                            1.36633700E+00
USA.OTHERIND.ENERINT                         6.18697900E+00
USA.OTHERIND.OTHERIND                        1.16730301E+02
JPN.AGRIC.AGRIC                              1.38367800E+00
JPN.AGRIC.COAL                               1.57230000E-02
JPN.AGRIC.OIL                                2.00000000E-06
JPN.AGRIC.GAS                                5.00000000E-06
JPN.AGRIC.ENERINT                            5.24000000E-02
JPN.AGRIC.OTHERIND                           9.58422500E+00
JPN.COAL.AGRIC                               2.72000000E-04
JPN.COAL.ELEC                                6.31172000E-01
JPN.COAL.ENERINT                             3.33292900E+00
JPN.COAL.OTHERIND                            1.27149400E+00
JPN.OIL.REFOIL                               3.37730000E+01
JPN.OIL.ELEC                                 3.09047700E+00
JPN.OIL.OTHERIND                             9.54120000E-02
JPN.GAS.OIL                                  3.46900000E-03
JPN.GAS.ELEC                                 6.98769100E+00
JPN.GAS.ENERINT                              1.76268000E-01
JPN.GAS.OTHERIND                             3.25900000E-02
JPN.REFOIL.AGRIC                             3.52839000E-01
JPN.REFOIL.COAL                              1.62041000E-01
JPN.REFOIL.OIL                               6.58000000E-04
JPN.REFOIL.GAS                               1.00500000E-03
JPN.REFOIL.REFOIL                            1.45307000E-01
JPN.REFOIL.ELEC                              1.00317600E+00
JPN.REFOIL.ENERINT                           1.32186500E+00
JPN.REFOIL.OTHERIND                          5.04689900E+00
JPN.ENERINT.AGRIC                            2.59220000E-01
JPN.ENERINT.COAL                             8.21900000E-03
JPN.ENERINT.GAS                              7.00000000E-06
JPN.ENERINT.REFOIL                           3.54090000E-02
JPN.ENERINT.ELEC                             1.73590000E-02
JPN.ENERINT.ENERINT                          8.42655600E+00
JPN.ENERINT.OTHERIND                         9.93361400E+00
JPN.OTHERIND.AGRIC                           5.32866000E-01
JPN.OTHERIND.COAL                            7.87430000E-02
JPN.OTHERIND.OIL                             1.02600000E-03
JPN.OTHERIND.GAS                             2.05300000E-03
JPN.OTHERIND.REFOIL                          1.66576000E-01
JPN.OTHERIND.ELEC                            4.75839000E-01
JPN.OTHERIND.ENERINT                         1.70600800E+00
JPN.OTHERIND.OTHERIND                        2.58396110E+01
EEC.AGRIC.AGRIC                              5.54288500E+00
EEC.AGRIC.COAL                               4.62300000E-03
EEC.AGRIC.REFOIL                             2.18000000E-04
EEC.AGRIC.ELEC                               3.58000000E-04
EEC.AGRIC.ENERINT                            1.35949000E-01
EEC.AGRIC.OTHERIND                           2.04102190E+01
EEC.COAL.AGRIC                               8.29900000E-03
EEC.COAL.ELEC                                2.23212600E+00
EEC.COAL.ENERINT                             1.22043700E+00
EEC.COAL.OTHERIND                            5.63696000E-01
EEC.OIL.REFOIL                               5.93785350E+01
EEC.OIL.ENERINT                              5.40000000E-05
EEC.OIL.OTHERIND                             4.34380000E-02
EEC.GAS.AGRIC                                1.74470000E-02
EEC.GAS.COAL                                 1.14230000E-02
EEC.GAS.REFOIL                               7.81777000E-01
EEC.GAS.ELEC                                 7.41134900E+00
EEC.GAS.ENERINT                              1.12486100E+00
EEC.GAS.OTHERIND                             9.62348000E-01
EEC.REFOIL.AGRIC                             7.83984000E-01
EEC.REFOIL.COAL                              2.88570000E-02
EEC.REFOIL.OIL                               4.99000000E-04
EEC.REFOIL.GAS                               5.33000000E-04
EEC.REFOIL.REFOIL                            1.25758700E+00
EEC.REFOIL.ELEC                              1.85768500E+00
EEC.REFOIL.ENERINT                           2.09099500E+00
EEC.REFOIL.OTHERIND                          6.83986900E+00
EEC.ELEC.AGRIC                               1.13360000E-02
EEC.ELEC.COAL                                5.22900000E-03
EEC.ELEC.OIL                                 1.17000000E-04
EEC.ELEC.GAS                                 5.04000000E-04
EEC.ELEC.REFOIL                              3.18700000E-03
EEC.ELEC.ELEC                                5.11650000E-02
EEC.ELEC.ENERINT                             8.27900000E-02
EEC.ELEC.OTHERIND                            2.21621000E-01
EEC.ENERINT.AGRIC                            1.95441600E+00
EEC.ENERINT.COAL                             1.03130000E-01
EEC.ENERINT.OIL                              1.06210000E-02
EEC.ENERINT.GAS                              1.26270000E-02
EEC.ENERINT.REFOIL                           2.22901000E-01
EEC.ENERINT.ELEC                             5.33529000E-01
EEC.ENERINT.ENERINT                          1.79427360E+01
EEC.ENERINT.OTHERIND                         1.93965230E+01
EEC.OTHERIND.AGRIC                           1.73353600E+00
EEC.OTHERIND.COAL                            2.05596000E-01
EEC.OTHERIND.OIL                             1.39670000E-01
EEC.OTHERIND.GAS                             1.05225000E-01
EEC.OTHERIND.REFOIL                          2.68692000E-01
EEC.OTHERIND.ELEC                            6.09861000E-01
EEC.OTHERIND.ENERINT                         2.74316500E+00
EEC.OTHERIND.OTHERIND                        7.63283410E+01
OOE.AGRIC.AGRIC                              2.13810700E+00
OOE.AGRIC.COAL                               3.08500000E-03
OOE.AGRIC.OIL                                2.78000000E-04
OOE.AGRIC.GAS                                4.20000000E-05
OOE.AGRIC.REFOIL                             9.90000000E-05
OOE.AGRIC.ELEC                               2.94400000E-03
OOE.AGRIC.ENERINT                            1.71295000E-01
OOE.AGRIC.OTHERIND                           4.74155000E+00
OOE.COAL.AGRIC                               6.81800000E-03
OOE.COAL.REFOIL                              8.04100000E-03
OOE.COAL.ELEC                                9.15689000E-01
OOE.COAL.ENERINT                             3.15407000E-01
OOE.COAL.OTHERIND                            2.40887000E-01
OOE.OIL.AGRIC                                1.83400000E-03
OOE.OIL.REFOIL                               1.18376470E+01
OOE.OIL.ELEC                                 1.47800000E-03
OOE.OIL.ENERINT                              9.47500000E-03
OOE.OIL.OTHERIND                             2.70824000E-01
OOE.GAS.ELEC                                 1.15155700E+00
OOE.GAS.OTHERIND                             6.03300000E-03
OOE.REFOIL.AGRIC                             4.89352000E-01
OOE.REFOIL.COAL                              1.27500000E-02
OOE.REFOIL.OIL                               9.73000000E-03
OOE.REFOIL.GAS                               6.82900000E-03
OOE.REFOIL.REFOIL                            6.96674000E-01
OOE.REFOIL.ELEC                              3.12865000E-01
OOE.REFOIL.ENERINT                           6.71405000E-01
OOE.REFOIL.OTHERIND                          2.16556200E+00
OOE.ELEC.AGRIC                               4.17500000E-03
OOE.ELEC.COAL                                7.09000000E-04
OOE.ELEC.OIL                                 8.53000000E-04
OOE.ELEC.GAS                                 6.17000000E-04
OOE.ELEC.REFOIL                              4.57000000E-04
OOE.ELEC.ELEC                                3.59180000E-02
OOE.ELEC.ENERINT                             3.22990000E-02
OOE.ELEC.OTHERIND                            7.14610000E-02
OOE.ENERINT.AGRIC                            1.00645300E+00
OOE.ENERINT.COAL                             4.41670000E-02
OOE.ENERINT.OIL                              5.06540000E-02
OOE.ENERINT.GAS                              3.82290000E-02
OOE.ENERINT.REFOIL                           3.41490000E-01
OOE.ENERINT.ELEC                             1.80840000E-01
OOE.ENERINT.ENERINT                          8.00559700E+00
OOE.ENERINT.OTHERIND                         1.30681340E+01
OOE.OTHERIND.AGRIC                           2.24991300E+00
OOE.OTHERIND.COAL                            2.29379000E-01
OOE.OTHERIND.OIL                             6.08056000E-01
OOE.OTHERIND.GAS                             4.19706000E-01
OOE.OTHERIND.REFOIL                          7.80561000E-01
OOE.OTHERIND.ELEC                            7.22095000E-01
OOE.OTHERIND.ENERINT                         2.85083600E+00
OOE.OTHERIND.OTHERIND                        7.30718320E+01
EEX.AGRIC.AGRIC                              2.37434300E+00
EEX.AGRIC.COAL                               3.00000000E-04
EEX.AGRIC.OIL                                3.05000000E-04
EEX.AGRIC.GAS                                4.80000000E-05
EEX.AGRIC.REFOIL                             1.37000000E-04
EEX.AGRIC.ELEC                               7.92000000E-04
EEX.AGRIC.ENERINT                            1.48990000E-02
EEX.AGRIC.OTHERIND                           2.32998700E+00
EEX.COAL.AGRIC                               8.22000000E-04
EEX.COAL.REFOIL                              2.00900000E-03
EEX.COAL.ELEC                                1.09200000E-01
EEX.COAL.ENERINT                             4.93650000E-02
EEX.COAL.OTHERIND                            3.35240000E-02
EEX.OIL.REFOIL                               1.13104600E+00
EEX.OIL.ENERINT                              2.02600000E-03
EEX.GAS.REFOIL                               2.54700000E-03
EEX.GAS.ELEC                                 5.08582000E-01
EEX.REFOIL.AGRIC                             5.18780000E-02
EEX.REFOIL.COAL                              9.55300000E-03
EEX.REFOIL.OIL                               6.87030000E-02
EEX.REFOIL.GAS                               5.70800000E-03
EEX.REFOIL.REFOIL                            2.48170000E-02
EEX.REFOIL.ELEC                              5.84138000E-01
EEX.REFOIL.ENERINT                           3.03411000E-01
EEX.REFOIL.OTHERIND                          7.90440000E-01
EEX.ELEC.AGRIC                               2.00000000E-06
EEX.ELEC.COAL                                1.00000000E-06
EEX.ELEC.OIL                                 8.00000000E-06
EEX.ELEC.GAS                                 1.00000000E-06
EEX.ELEC.REFOIL                              1.00000000E-06
EEX.ELEC.ELEC                                4.00000000E-06
EEX.ELEC.ENERINT                             3.40000000E-05
EEX.ELEC.OTHERIND                            5.00000000E-05
EEX.ENERINT.AGRIC                            1.02557500E+00
EEX.ENERINT.COAL                             7.52740000E-02
EEX.ENERINT.OIL                              3.00162000E-01
EEX.ENERINT.GAS                              5.79140000E-02
EEX.ENERINT.REFOIL                           1.68152300E+00
EEX.ENERINT.ELEC                             1.09533000E-01
EEX.ENERINT.ENERINT                          7.61594300E+00
EEX.ENERINT.OTHERIND                         1.06237900E+01
EEX.OTHERIND.AGRIC                           1.83358100E+00
EEX.OTHERIND.COAL                            1.99841000E-01
EEX.OTHERIND.OIL                             1.49001400E+00
EEX.OTHERIND.GAS                             2.21838000E-01
EEX.OTHERIND.REFOIL                          2.21631700E+00
EEX.OTHERIND.ELEC                            8.97733000E-01
EEX.OTHERIND.ENERINT                         2.11924400E+00
EEX.OTHERIND.OTHERIND                        3.89805500E+01
CHN.AGRIC.AGRIC                              4.87958000E-01
CHN.AGRIC.COAL                               4.46900000E-03
CHN.AGRIC.ENERINT                            1.18405000E-01
CHN.AGRIC.OTHERIND                           1.24509400E+00
CHN.COAL.AGRIC                               1.92840000E-02
CHN.COAL.OIL                                 3.42000000E-04
CHN.COAL.GAS                                 2.30000000E-05
CHN.COAL.ELEC                                1.20357000E-01
CHN.COAL.ENERINT                             1.04054000E-01
CHN.COAL.OTHERIND                            1.42498000E-01
CHN.GAS.ELEC                                 1.00000000E-02
CHN.GAS.ENERINT                              8.74700000E-03
CHN.GAS.OTHERIND                             4.42700000E-03
CHN.REFOIL.AGRIC                             1.69140000E-02
CHN.REFOIL.COAL                              5.87000000E-04
CHN.REFOIL.OIL                               1.06800000E-03
CHN.REFOIL.GAS                               7.30000000E-05
CHN.REFOIL.REFOIL                            1.78700000E-03
CHN.REFOIL.ELEC                              6.50900000E-03
CHN.REFOIL.ENERINT                           1.93690000E-02
CHN.REFOIL.OTHERIND                          3.36910000E-02
CHN.ENERINT.AGRIC                            1.38253700E+00
CHN.ENERINT.COAL                             5.70690000E-02
CHN.ENERINT.OIL                              6.42440000E-02
CHN.ENERINT.GAS                              4.40300000E-03
CHN.ENERINT.REFOIL                           1.76620000E-02
CHN.ENERINT.ELEC                             1.19130000E-02
CHN.ENERINT.ENERINT                          3.63379600E+00
CHN.ENERINT.OTHERIND                         6.89151600E+00
CHN.OTHERIND.AGRIC                           3.92280000E-01
CHN.OTHERIND.COAL                            3.12055000E-01
CHN.OTHERIND.OIL                             1.78111000E-01
CHN.OTHERIND.GAS                             1.22080000E-02
CHN.OTHERIND.REFOIL                          3.57530000E-02
CHN.OTHERIND.ELEC                            2.98420000E-02
CHN.OTHERIND.ENERINT                         2.16781100E+00
CHN.OTHERIND.OTHERIND                        1.60711790E+01
FSU.AGRIC.AGRIC                              8.83067000E-01
FSU.AGRIC.COAL                               2.20000000E-05
FSU.AGRIC.ELEC                               1.60000000E-05
FSU.AGRIC.ENERINT                            1.69030000E-02
FSU.AGRIC.OTHERIND                           2.75216600E+00
FSU.COAL.AGRIC                               6.98800000E-03
FSU.COAL.OIL                                 5.00000000E-06
FSU.COAL.GAS                                 3.00000000E-06
FSU.COAL.ELEC                                6.78920000E-02
FSU.COAL.ENERINT                             7.60560000E-02
FSU.COAL.OTHERIND                            2.47630000E-02
FSU.GAS.AGRIC                                7.76800000E-03
FSU.GAS.COAL                                 1.41000000E-04
FSU.GAS.ELEC                                 2.80140000E-02
FSU.GAS.ENERINT                              7.78700000E-03
FSU.GAS.OTHERIND                             3.80880000E-02
FSU.REFOIL.AGRIC                             8.43410000E-02
FSU.REFOIL.COAL                              6.87000000E-04
FSU.REFOIL.OIL                               2.78800000E-03
FSU.REFOIL.GAS                               1.97200000E-03
FSU.REFOIL.REFOIL                            2.03000000E-04
FSU.REFOIL.ELEC                              2.66000000E-04
FSU.REFOIL.ENERINT                           5.28610000E-02
FSU.REFOIL.OTHERIND                          4.79680000E-02
FSU.ELEC.AGRIC                               2.26000000E-04
FSU.ELEC.COAL                                1.08000000E-04
FSU.ELEC.OIL                                 1.95000000E-04
FSU.ELEC.GAS                                 1.38000000E-04
FSU.ELEC.REFOIL                              3.00000000E-06
FSU.ELEC.ELEC                                5.00000000E-05
FSU.ELEC.ENERINT                             1.48100000E-03
FSU.ELEC.OTHERIND                            2.41500000E-03
FSU.ENERINT.AGRIC                            3.21399000E-01
FSU.ENERINT.COAL                             3.70620000E-02
FSU.ENERINT.OIL                              1.54120000E-02
FSU.ENERINT.GAS                              1.09020000E-02
FSU.ENERINT.REFOIL                           2.83200000E-03
FSU.ENERINT.ELEC                             1.72820000E-02
FSU.ENERINT.ENERINT                          3.18060800E+00
FSU.ENERINT.OTHERIND                         3.39273500E+00
FSU.OTHERIND.AGRIC                           1.41237900E+00
FSU.OTHERIND.COAL                            9.18210000E-02
FSU.OTHERIND.OIL                             9.98750000E-02
FSU.OTHERIND.GAS                             7.06490000E-02
FSU.OTHERIND.REFOIL                          1.05050000E-02
FSU.OTHERIND.ELEC                            2.42750000E-01
FSU.OTHERIND.ENERINT                         9.52278000E-01
FSU.OTHERIND.OTHERIND                        1.24619200E+01
IND.AGRIC.AGRIC                              2.00827000E-01
IND.AGRIC.COAL                               1.20000000E-05
IND.AGRIC.REFOIL                             4.50000000E-05
IND.AGRIC.ELEC                               1.59000000E-04
IND.AGRIC.ENERINT                            8.13400000E-03
IND.AGRIC.OTHERIND                           1.96239000E-01
IND.COAL.AGRIC                               2.24000000E-04
IND.COAL.REFOIL                              2.78000000E-04
IND.COAL.ELEC                                9.57300000E-03
IND.COAL.ENERINT                             6.55900000E-03
IND.COAL.OTHERIND                            1.11820000E-02
IND.OIL.AGRIC                                6.00000000E-06
IND.OIL.REFOIL                               3.23752600E+00
IND.OIL.ELEC                                 7.10860000E-02
IND.OIL.ENERINT                              5.31930000E-02
IND.OIL.OTHERIND                             1.52900000E-02
IND.REFOIL.AGRIC                             8.84750000E-02
IND.REFOIL.COAL                              8.04000000E-03
IND.REFOIL.OIL                               4.81200000E-03
IND.REFOIL.GAS                               4.93000000E-04
IND.REFOIL.REFOIL                            9.01110000E-02
IND.REFOIL.ELEC                              2.30860000E-02
IND.REFOIL.ENERINT                           1.45312000E-01
IND.REFOIL.OTHERIND                          5.19432000E-01
IND.ENERINT.AGRIC                            4.58555000E-01
IND.ENERINT.COAL                             1.09130000E-02
IND.ENERINT.OIL                              1.36000000E-04
IND.ENERINT.GAS                              1.40000000E-05
IND.ENERINT.REFOIL                           1.75410000E-02
IND.ENERINT.ELEC                             7.05100000E-03
IND.ENERINT.ENERINT                          8.95166000E-01
IND.ENERINT.OTHERIND                         1.72018600E+00
IND.OTHERIND.AGRIC                           2.27112000E-01
IND.OTHERIND.COAL                            2.63280000E-02
IND.OTHERIND.OIL                             8.44600000E-03
IND.OTHERIND.GAS                             8.64000000E-04
IND.OTHERIND.REFOIL                          2.48290000E-02
IND.OTHERIND.ELEC                            5.90670000E-02
IND.OTHERIND.ENERINT                         2.43838000E-01
IND.OTHERIND.OTHERIND                        2.11490300E+00
EET.AGRIC.AGRIC                              4.35089000E-01
EET.AGRIC.COAL                               1.49200000E-03
EET.AGRIC.GAS                                1.13000000E-04
EET.AGRIC.REFOIL                             7.00000000E-06
EET.AGRIC.ELEC                               2.13300000E-03
EET.AGRIC.ENERINT                            1.03140000E-02
EET.AGRIC.OTHERIND                           7.60732000E-01
EET.COAL.AGRIC                               2.03280000E-02
EET.COAL.REFOIL                              5.28560000E-02
EET.COAL.ELEC                                3.96468000E-01
EET.COAL.ENERINT                             8.90000000E-02
EET.COAL.OTHERIND                            1.22677000E-01
EET.OIL.AGRIC                                1.13050000E-01
EET.OIL.GAS                                  6.80320000E-02
EET.OIL.REFOIL                               9.53274800E+00
EET.OIL.ELEC                                 3.06600000E-03
EET.OIL.ENERINT                              1.87644000E-01
EET.OIL.OTHERIND                             6.68070000E-02
EET.GAS.AGRIC                                1.59000000E-02
EET.GAS.OIL                                  1.69000000E-04
EET.GAS.REFOIL                               3.09422000E-01
EET.GAS.ELEC                                 4.40105000E-01
EET.GAS.ENERINT                              1.45700000E-03
EET.GAS.OTHERIND                             1.52189000E-01
EET.REFOIL.AGRIC                             1.01483000E-01
EET.REFOIL.COAL                              1.72810000E-02
EET.REFOIL.OIL                               6.19000000E-04
EET.REFOIL.GAS                               2.13000000E-04
EET.REFOIL.REFOIL                            8.17940000E-02
EET.REFOIL.ELEC                              7.36050000E-02
EET.REFOIL.ENERINT                           2.44963000E-01
EET.REFOIL.OTHERIND                          4.20111000E-01
EET.ELEC.AGRIC                               5.46470000E-02
EET.ELEC.COAL                                2.57580000E-02
EET.ELEC.OIL                                 1.06500000E-03
EET.ELEC.GAS                                 6.78000000E-04
EET.ELEC.REFOIL                              3.76140000E-02
EET.ELEC.ELEC                                1.29533000E-01
EET.ELEC.ENERINT                             1.95402000E-01
EET.ELEC.OTHERIND                            4.49927000E-01
EET.ENERINT.AGRIC                            3.86838000E-01
EET.ENERINT.COAL                             4.11600000E-02
EET.ENERINT.OIL                              3.09800000E-03
EET.ENERINT.GAS                              9.88000000E-04
EET.ENERINT.REFOIL                           9.40210000E-02
EET.ENERINT.ELEC                             1.16033000E-01
EET.ENERINT.ENERINT                          4.09979200E+00
EET.ENERINT.OTHERIND                         3.57263400E+00
EET.OTHERIND.AGRIC                           1.05669200E+00
EET.OTHERIND.COAL                            2.73460000E-01
EET.OTHERIND.OIL                             1.38540000E-02
EET.OTHERIND.GAS                             1.59470000E-02
EET.OTHERIND.REFOIL                          2.62526000E-01
EET.OTHERIND.ELEC                            2.22417000E-01
EET.OTHERIND.ENERINT                         1.27326800E+00
EET.OTHERIND.OTHERIND                        1.05617640E+01
DAE.AGRIC.AGRIC                              7.11370000E-01
DAE.AGRIC.COAL                               5.78000000E-03
DAE.AGRIC.GAS                                1.00000000E-06
DAE.AGRIC.REFOIL                             7.30000000E-05
DAE.AGRIC.ELEC                               1.47000000E-04
DAE.AGRIC.ENERINT                            1.69500000E-02
DAE.AGRIC.OTHERIND                           3.78851900E+00
DAE.COAL.AGRIC                               5.93500000E-03
DAE.COAL.REFOIL                              6.69542000E-01
DAE.COAL.ELEC                                5.56834000E-01
DAE.COAL.ENERINT                             1.67694000E-01
DAE.COAL.OTHERIND                            2.57022000E-01
DAE.OIL.REFOIL                               1.28529520E+01
DAE.OIL.ELEC                                 4.95160000E-02
DAE.OIL.ENERINT                              1.51680000E-02
DAE.GAS.REFOIL                               1.63900000E-02
DAE.GAS.ELEC                                 1.50576000E-01
DAE.GAS.ENERINT                              1.42500000E-03
DAE.GAS.OTHERIND                             4.41770000E-02
DAE.REFOIL.AGRIC                             3.28573000E-01
DAE.REFOIL.COAL                              5.45500000E-03
DAE.REFOIL.OIL                               2.18000000E-04
DAE.REFOIL.GAS                               9.96000000E-04
DAE.REFOIL.REFOIL                            6.38846000E-01
DAE.REFOIL.ELEC                              7.82327000E-01
DAE.REFOIL.ENERINT                           6.29562000E-01
DAE.REFOIL.OTHERIND                          2.40451900E+00
DAE.ELEC.AGRIC                               4.70000000E-05
DAE.ELEC.COAL                                4.50000000E-05
DAE.ELEC.OIL                                 1.00000000E-06
DAE.ELEC.GAS                                 2.00000000E-06
DAE.ELEC.REFOIL                              2.00000000E-04
DAE.ELEC.ELEC                                7.06000000E-04
DAE.ELEC.ENERINT                             1.12800000E-03
DAE.ELEC.OTHERIND                            3.92000000E-03
DAE.ENERINT.AGRIC                            6.04203000E-01
DAE.ENERINT.COAL                             1.66030000E-02
DAE.ENERINT.OIL                              6.16000000E-04
DAE.ENERINT.GAS                              2.25400000E-03
DAE.ENERINT.REFOIL                           1.72782000E-01
DAE.ENERINT.ELEC                             9.40110000E-02
DAE.ENERINT.ENERINT                          7.50196800E+00
DAE.ENERINT.OTHERIND                         8.56186500E+00
DAE.OTHERIND.AGRIC                           1.24401800E+00
DAE.OTHERIND.COAL                            5.99150000E-02
DAE.OTHERIND.OIL                             5.13100000E-03
DAE.OTHERIND.GAS                             1.22180000E-02
DAE.OTHERIND.REFOIL                          5.42103000E-01
DAE.OTHERIND.ELEC                            3.36901000E-01
DAE.OTHERIND.ENERINT                         1.78415500E+00
DAE.OTHERIND.OTHERIND                        2.98492060E+01
BRA.AGRIC.AGRIC                              1.92022000E-01
BRA.AGRIC.COAL                               3.20000000E-05
BRA.AGRIC.REFOIL                             3.30000000E-05
BRA.AGRIC.ELEC                               3.12000000E-04
BRA.AGRIC.ENERINT                            3.29190000E-02
BRA.AGRIC.OTHERIND                           6.93657000E-01
BRA.COAL.REFOIL                              1.17000000E-04
BRA.COAL.ELEC                                1.22120000E-02
BRA.COAL.ENERINT                             1.55589000E-01
BRA.COAL.OTHERIND                            2.02890000E-02
BRA.OIL.REFOIL                               5.89669200E+00
BRA.OIL.ENERINT                              3.43300000E-03
BRA.OIL.OTHERIND                             6.62497000E-01
BRA.GAS.REFOIL                               1.93932000E-01
BRA.GAS.OTHERIND                             2.19510000E-02
BRA.REFOIL.AGRIC                             1.63020000E-02
BRA.REFOIL.COAL                              9.80000000E-05
BRA.REFOIL.OIL                               2.46000000E-04
BRA.REFOIL.GAS                               1.20000000E-05
BRA.REFOIL.REFOIL                            3.67260000E-02
BRA.REFOIL.ELEC                              3.46200000E-03
BRA.REFOIL.ENERINT                           4.37260000E-02
BRA.REFOIL.OTHERIND                          1.91049000E-01
BRA.ENERINT.AGRIC                            2.17755000E-01
BRA.ENERINT.COAL                             1.90000000E-03
BRA.ENERINT.OIL                              2.86800000E-03
BRA.ENERINT.GAS                              1.96000000E-04
BRA.ENERINT.REFOIL                           1.34710000E-02
BRA.ENERINT.ELEC                             5.14000000E-04
BRA.ENERINT.ENERINT                          9.01716000E-01
BRA.ENERINT.OTHERIND                         1.32976800E+00
BRA.OTHERIND.AGRIC                           8.85760000E-02
BRA.OTHERIND.COAL                            2.97900000E-03
BRA.OTHERIND.OIL                             1.77350000E-02
BRA.OTHERIND.GAS                             8.45000000E-04
BRA.OTHERIND.REFOIL                          2.11550000E-02
BRA.OTHERIND.ELEC                            3.03780000E-02
BRA.OTHERIND.ENERINT                         1.64763000E-01
BRA.OTHERIND.OTHERIND                        2.73863900E+00
ROW.AGRIC.AGRIC                              2.28957300E+00
ROW.AGRIC.COAL                               3.01000000E-04
ROW.AGRIC.OIL                                8.50000000E-05
ROW.AGRIC.GAS                                5.00000000E-05
ROW.AGRIC.REFOIL                             6.70000000E-05
ROW.AGRIC.ELEC                               5.01000000E-04
ROW.AGRIC.ENERINT                            1.65020000E-02
ROW.AGRIC.OTHERIND                           2.84168000E+00
ROW.COAL.AGRIC                               6.51000000E-04
ROW.COAL.REFOIL                              3.70000000E-04
ROW.COAL.ELEC                                2.67329000E-01
ROW.COAL.ENERINT                             2.44830000E-02
ROW.COAL.OTHERIND                            5.12600000E-02
ROW.OIL.REFOIL                               8.25176500E+00
ROW.GAS.COAL                                 1.64390000E-02
ROW.GAS.REFOIL                               8.75800000E-03
ROW.GAS.ELEC                                 2.95329000E-01
ROW.GAS.ENERINT                              1.03042000E-01
ROW.GAS.OTHERIND                             5.62700000E-03
ROW.REFOIL.AGRIC                             1.14352000E-01
ROW.REFOIL.COAL                              6.64600000E-03
ROW.REFOIL.OIL                               9.00900000E-03
ROW.REFOIL.GAS                               1.01800000E-03
ROW.REFOIL.REFOIL                            5.63057000E-01
ROW.REFOIL.ELEC                              6.34851000E-01
ROW.REFOIL.ENERINT                           1.69948000E-01
ROW.REFOIL.OTHERIND                          9.86682000E-01
ROW.ELEC.AGRIC                               1.02790000E-02
ROW.ELEC.COAL                                1.54400000E-03
ROW.ELEC.OIL                                 4.89200000E-03
ROW.ELEC.GAS                                 5.62000000E-04
ROW.ELEC.REFOIL                              7.46300000E-03
ROW.ELEC.ELEC                                6.38780000E-02
ROW.ELEC.ENERINT                             5.64830000E-02
ROW.ELEC.OTHERIND                            1.54327000E-01
ROW.ENERINT.AGRIC                            8.29041000E-01
ROW.ENERINT.COAL                             3.07180000E-02
ROW.ENERINT.OIL                              1.03625000E-01
ROW.ENERINT.GAS                              5.28000000E-02
ROW.ENERINT.REFOIL                           5.69907000E-01
ROW.ENERINT.ELEC                             6.16160000E-02
ROW.ENERINT.ENERINT                          2.73585800E+00
ROW.ENERINT.OTHERIND                         1.31280430E+01
ROW.OTHERIND.AGRIC                           1.97082400E+00
ROW.OTHERIND.COAL                            1.50398000E-01
ROW.OTHERIND.OIL                             6.76851000E-01
ROW.OTHERIND.GAS                             3.60447000E-01
ROW.OTHERIND.REFOIL                          1.03254600E+00
ROW.OTHERIND.ELEC                            7.04223000E-01
ROW.OTHERIND.ENERINT                         1.17408600E+00
ROW.OTHERIND.OTHERIND                        5.33530410E+01
/
PARAMETER WTFLOW0(R,R,I)        Benchmark bilateral trade /
USA.JPN.AGRIC                                1.21550000E-02
USA.JPN.COAL                                 2.25700000E-03
USA.JPN.REFOIL                               1.10136000E-01
USA.JPN.ENERINT                              4.91090200E+00
USA.JPN.OTHERIND                             7.79781290E+01
USA.EEC.AGRIC                                2.65512000E-01
USA.EEC.COAL                                 1.32800000E-03
USA.EEC.OIL                                  2.41158700E+00
USA.EEC.GAS                                  3.84690000E-02
USA.EEC.REFOIL                               3.24390900E+00
USA.EEC.ELEC                                 1.43000000E-04
USA.EEC.ENERINT                              9.95705400E+00
USA.EEC.OTHERIND                             7.53521230E+01
USA.OOE.AGRIC                                2.10488000E+00
USA.OOE.COAL                                 1.98310000E-02
USA.OOE.OIL                                  4.47822000E+00
USA.OOE.GAS                                  2.39391100E+00
USA.OOE.REFOIL                               2.15457500E+00
USA.OOE.ELEC                                 4.29857000E-01
USA.OOE.ENERINT                              1.48485870E+01
USA.OOE.OTHERIND                             7.60966390E+01
USA.EEX.AGRIC                                1.31331000E+00
USA.EEX.COAL                                 5.35210000E-02
USA.EEX.OIL                                  1.66440790E+01
USA.EEX.GAS                                  2.10454000E-01
USA.EEX.REFOIL                               6.94717600E+00
USA.EEX.ENERINT                              2.67436000E+00
USA.EEX.OTHERIND                             3.29210860E+01
USA.CHN.AGRIC                                2.97300000E-02
USA.CHN.OIL                                  6.09370000E-01
USA.CHN.GAS                                  3.78000000E-04
USA.CHN.REFOIL                               2.59655000E-01
USA.CHN.ENERINT                              2.39646000E-01
USA.CHN.OTHERIND                             5.51074000E+00
USA.FSU.AGRIC                                1.49000000E-04
USA.FSU.REFOIL                               5.92000000E-04
USA.FSU.ENERINT                              1.72191000E-01
USA.FSU.OTHERIND                             1.94430000E-02
USA.IND.AGRIC                                8.73540000E-02
USA.IND.OIL                                  4.78284000E-01
USA.IND.REFOIL                               2.13721000E-01
USA.IND.ENERINT                              9.61100000E-02
USA.IND.OTHERIND                             2.81293000E+00
USA.EET.AGRIC                                1.37410000E-02
USA.EET.REFOIL                               5.22962000E-01
USA.EET.ENERINT                              6.32382000E-01
USA.EET.OTHERIND                             1.68875700E+00
USA.DAE.AGRIC                                1.89206000E-01
USA.DAE.REFOIL                               9.17361000E-01
USA.DAE.ENERINT                              2.00871400E+00
USA.DAE.OTHERIND                             5.36182460E+01
USA.BRA.AGRIC                                4.43000000E-01
USA.BRA.REFOIL                               1.04412300E+00
USA.BRA.ENERINT                              1.18862300E+00
USA.BRA.OTHERIND                             5.51885100E+00
USA.ROW.AGRIC                                1.57096300E+00
USA.ROW.COAL                                 1.06300000E-03
USA.ROW.OIL                                  4.35846200E+00
USA.ROW.GAS                                  6.77876000E-01
USA.ROW.REFOIL                               5.77778800E+00
USA.ROW.ENERINT                              5.11843100E+00
USA.ROW.OTHERIND                             1.47860550E+01
JPN.USA.AGRIC                                3.51505500E+00
JPN.USA.COAL                                 6.78766000E-01
JPN.USA.GAS                                  1.43632000E-01
JPN.USA.REFOIL                               2.03248500E+00
JPN.USA.ENERINT                              4.85513900E+00
JPN.USA.OTHERIND                             2.75621370E+01
JPN.EEC.AGRIC                                2.03058000E-01
JPN.EEC.COAL                                 1.33000000E-04
JPN.EEC.GAS                                  5.00900000E-03
JPN.EEC.REFOIL                               8.94510000E-02
JPN.EEC.ENERINT                              2.80544500E+00
JPN.EEC.OTHERIND                             7.58642200E+00
JPN.OOE.AGRIC                                3.75846100E+00
JPN.OOE.COAL                                 2.54655000E+00
JPN.OOE.OIL                                  3.86606000E-01
JPN.OOE.GAS                                  1.48020000E-01
JPN.OOE.REFOIL                               1.40760000E-02
JPN.OOE.ENERINT                              2.39408000E+00
JPN.OOE.OTHERIND                             6.28757900E+00
JPN.EEX.AGRIC                                1.95115700E+00
JPN.EEX.COAL                                 3.34947000E-01
JPN.EEX.OIL                                  3.05100680E+01
JPN.EEX.GAS                                  6.73620800E+00
JPN.EEX.REFOIL                               3.04159300E+00
JPN.EEX.ENERINT                              1.86274000E+00
JPN.EEX.OTHERIND                             4.29021700E+00
JPN.CHN.AGRIC                                1.16460000E+00
JPN.CHN.COAL                                 1.29367000E-01
JPN.CHN.OIL                                  2.44970000E+00
JPN.CHN.GAS                                  5.26000000E-04
JPN.CHN.REFOIL                               6.52155000E-01
JPN.CHN.ENERINT                              4.70656000E-01
JPN.CHN.OTHERIND                             3.86941400E+00
JPN.FSU.AGRIC                                1.86270000E-02
JPN.FSU.COAL                                 1.68270000E-02
JPN.FSU.OIL                                  1.10800000E-03
JPN.FSU.REFOIL                               8.95000000E-04
JPN.FSU.ENERINT                              3.02441000E-01
JPN.FSU.OTHERIND                             8.87010000E-02
JPN.IND.AGRIC                                1.07710000E-01
JPN.IND.REFOIL                               5.97550000E-02
JPN.IND.ENERINT                              3.83560000E-02
JPN.IND.OTHERIND                             1.52709900E+00
JPN.EET.AGRIC                                2.56600000E-02
JPN.EET.REFOIL                               2.42160000E-02
JPN.EET.ENERINT                              2.25566000E-01
JPN.EET.OTHERIND                             1.08687000E-01
JPN.DAE.AGRIC                                1.81148300E+00
JPN.DAE.OIL                                  2.37100000E-03
JPN.DAE.GAS                                  3.48000000E-04
JPN.DAE.REFOIL                               2.73709100E+00
JPN.DAE.ENERINT                              1.99739200E+00
JPN.DAE.OTHERIND                             1.00329460E+01
JPN.BRA.AGRIC                                3.34931000E-01
JPN.BRA.REFOIL                               2.13900000E-03
JPN.BRA.ENERINT                              4.92484000E-01
JPN.BRA.OTHERIND                             9.22604000E-01
JPN.ROW.AGRIC                                1.97187800E+00
JPN.ROW.COAL                                 5.79300000E-03
JPN.ROW.GAS                                  2.20495000E-01
JPN.ROW.REFOIL                               1.32203300E+00
JPN.ROW.ENERINT                              3.82587500E+00
JPN.ROW.OTHERIND                             3.44190200E+00
EEC.USA.AGRIC                                3.19881200E+00
EEC.USA.COAL                                 1.19112100E+00
EEC.USA.OIL                                  4.32700000E-03
EEC.USA.GAS                                  3.66710000E-02
EEC.USA.REFOIL                               2.78632200E+00
EEC.USA.ELEC                                 1.25320000E-02
EEC.USA.ENERINT                              5.90792600E+00
EEC.USA.OTHERIND                             5.96725660E+01
EEC.JPN.AGRIC                                4.51420000E-02
EEC.JPN.COAL                                 2.44000000E-04
EEC.JPN.REFOIL                               5.30670000E-02
EEC.JPN.ENERINT                              1.19581100E+00
EEC.JPN.OTHERIND                             1.76115310E+01
EEC.OOE.AGRIC                                7.21146500E+00
EEC.OOE.COAL                                 5.13943000E-01
EEC.OOE.OIL                                  5.01849200E+00
EEC.OOE.GAS                                  4.67817500E+00
EEC.OOE.REFOIL                               2.20615300E+00
EEC.OOE.ELEC                                 6.18360000E-01
EEC.OOE.ENERINT                              1.40759730E+01
EEC.OOE.OTHERIND                             2.69920140E+01
EEC.EEX.AGRIC                                5.12429600E+00
EEC.EEX.COAL                                 7.03425000E-01
EEC.EEX.OIL                                  4.15947210E+01
EEC.EEX.GAS                                  5.29324700E+00
EEC.EEX.REFOIL                               7.26270600E+00
EEC.EEX.ENERINT                              1.95557600E+00
EEC.EEX.OTHERIND                             9.94120900E+00
EEC.CHN.AGRIC                                5.34454000E-01
EEC.CHN.COAL                                 1.02210000E-02
EEC.CHN.OIL                                  8.23210000E-02
EEC.CHN.GAS                                  1.70690000E-02
EEC.CHN.REFOIL                               1.26820000E-02
EEC.CHN.ENERINT                              2.74203000E-01
EEC.CHN.OTHERIND                             2.32631900E+00
EEC.FSU.AGRIC                                2.85500000E-02
EEC.FSU.COAL                                 1.08890000E-02
EEC.FSU.OIL                                  2.05371000E-01
EEC.FSU.GAS                                  8.96440000E-01
EEC.FSU.REFOIL                               3.53890000E-02
EEC.FSU.ELEC                                 6.30000000E-05
EEC.FSU.ENERINT                              6.09193000E-01
EEC.FSU.OTHERIND                             4.13504000E-01
EEC.IND.AGRIC                                2.82844000E-01
EEC.IND.COAL                                 6.40000000E-05
EEC.IND.OIL                                  4.88201000E-01
EEC.IND.REFOIL                               7.08700000E-03
EEC.IND.ENERINT                              9.49670000E-02
EEC.IND.OTHERIND                             2.07602400E+00
EEC.EET.AGRIC                                1.32160600E+00
EEC.EET.COAL                                 4.61449000E-01
EEC.EET.OIL                                  1.96450000E-02
EEC.EET.GAS                                  1.39630000E-02
EEC.EET.REFOIL                               1.96127200E+00
EEC.EET.ELEC                                 4.87000000E-04
EEC.EET.ENERINT                              3.74239200E+00
EEC.EET.OTHERIND                             6.36390800E+00
EEC.DAE.AGRIC                                1.38284500E+00
EEC.DAE.COAL                                 3.00000000E-06
EEC.DAE.GAS                                  8.62000000E-04
EEC.DAE.REFOIL                               1.58665000E-01
EEC.DAE.ENERINT                              5.09688000E-01
EEC.DAE.OTHERIND                             1.21698980E+01
EEC.BRA.AGRIC                                2.66458500E+00
EEC.BRA.COAL                                 2.30000000E-04
EEC.BRA.GAS                                  1.29200000E-03
EEC.BRA.REFOIL                               4.71230000E-02
EEC.BRA.ENERINT                              5.85958000E-01
EEC.BRA.OTHERIND                             3.71173500E+00
EEC.ROW.AGRIC                                1.47507930E+01
EEC.ROW.COAL                                 1.31295000E-01
EEC.ROW.OIL                                  1.03379110E+01
EEC.ROW.GAS                                  9.67360000E-01
EEC.ROW.REFOIL                               6.82838400E+00
EEC.ROW.ELEC                                 1.43600000E-03
EEC.ROW.ENERINT                              1.97160580E+01
EEC.ROW.OTHERIND                             2.35217340E+01
OOE.USA.AGRIC                                2.08933700E+00
OOE.USA.COAL                                 8.87401000E-01
OOE.USA.OIL                                  2.21671000E-01
OOE.USA.GAS                                  1.50528000E-01
OOE.USA.REFOIL                               1.42838800E+00
OOE.USA.ELEC                                 2.36883000E-01
OOE.USA.ENERINT                              6.64870300E+00
OOE.USA.OTHERIND                             9.09917950E+01
OOE.JPN.AGRIC                                3.93930000E-02
OOE.JPN.COAL                                 4.43000000E-04
OOE.JPN.REFOIL                               2.85410000E-02
OOE.JPN.ENERINT                              1.39339500E+00
OOE.JPN.OTHERIND                             1.15456490E+01
OOE.EEC.AGRIC                                1.95047100E+00
OOE.EEC.COAL                                 2.05281000E-01
OOE.EEC.OIL                                  3.09595500E+00
OOE.EEC.GAS                                  2.91077000E-01
OOE.EEC.REFOIL                               2.05085200E+00
OOE.EEC.ELEC                                 1.61120000E-02
OOE.EEC.ENERINT                              1.14267970E+01
OOE.EEC.OTHERIND                             4.20441920E+01
OOE.EEX.AGRIC                                1.23005400E+00
OOE.EEX.COAL                                 5.82820000E-02
OOE.EEX.OIL                                  7.75676300E+00
OOE.EEX.GAS                                  2.91172000E-01
OOE.EEX.REFOIL                               8.45177000E-01
OOE.EEX.ENERINT                              4.15303000E-01
OOE.EEX.OTHERIND                             2.04628800E+00
OOE.CHN.AGRIC                                7.15330000E-02
OOE.CHN.OIL                                  6.94680000E-02
OOE.CHN.GAS                                  5.24000000E-04
OOE.CHN.REFOIL                               1.90600000E-02
OOE.CHN.ENERINT                              7.24990000E-02
OOE.CHN.OTHERIND                             9.50534000E-01
OOE.FSU.AGRIC                                1.21010000E-02
OOE.FSU.COAL                                 1.55090000E-02
OOE.FSU.OIL                                  1.27855000E-01
OOE.FSU.GAS                                  3.25429000E-01
OOE.FSU.REFOIL                               4.54300000E-03
OOE.FSU.ELEC                                 4.30000000E-05
OOE.FSU.ENERINT                              2.94383000E-01
OOE.FSU.OTHERIND                             1.17971000E-01
OOE.IND.AGRIC                                8.17340000E-02
OOE.IND.REFOIL                               1.40630000E-02
OOE.IND.ENERINT                              1.98880000E-02
OOE.IND.OTHERIND                             3.60528000E-01
OOE.EET.AGRIC                                3.27569000E-01
OOE.EET.COAL                                 3.04998000E-01
OOE.EET.GAS                                  8.35300000E-03
OOE.EET.REFOIL                               4.35903000E-01
OOE.EET.ELEC                                 1.35000000E-04
OOE.EET.ENERINT                              1.20233500E+00
OOE.EET.OTHERIND                             1.13883000E+00
OOE.DAE.AGRIC                                4.04905000E-01
OOE.DAE.COAL                                 3.00000000E-06
OOE.DAE.GAS                                  1.21000000E-04
OOE.DAE.REFOIL                               5.58604000E-01
OOE.DAE.ENERINT                              5.25041000E-01
OOE.DAE.OTHERIND                             6.14764000E+00
OOE.BRA.AGRIC                                7.31416000E-01
OOE.BRA.COAL                                 3.24000000E-04
OOE.BRA.GAS                                  2.40000000E-05
OOE.BRA.REFOIL                               2.57510000E-02
OOE.BRA.ENERINT                              1.92176000E-01
OOE.BRA.OTHERIND                             5.75564000E-01
OOE.ROW.AGRIC                                2.74984300E+00
OOE.ROW.COAL                                 6.73600000E-03
OOE.ROW.OIL                                  9.11170000E-01
OOE.ROW.GAS                                  1.17936000E-01
OOE.ROW.REFOIL                               1.67728400E+00
OOE.ROW.ELEC                                 8.00000000E-06
OOE.ROW.ENERINT                              3.98127500E+00
OOE.ROW.OTHERIND                             3.91350500E+00
EEX.USA.AGRIC                                2.96302400E+00
EEX.USA.COAL                                 1.65069000E-01
EEX.USA.GAS                                  3.52881000E-01
EEX.USA.REFOIL                               1.07083700E+00
EEX.USA.ENERINT                              5.12388100E+00
EEX.USA.OTHERIND                             6.01329030E+01
EEX.JPN.AGRIC                                1.11040000E-02
EEX.JPN.COAL                                 2.87900000E-03
EEX.JPN.REFOIL                               1.75026000E-01
EEX.JPN.ENERINT                              3.77659800E+00
EEX.JPN.OTHERIND                             1.86486690E+01
EEX.EEC.AGRIC                                1.31959900E+00
EEX.EEC.COAL                                 1.87650000E-02
EEX.EEC.OIL                                  4.71620000E-02
EEX.EEC.GAS                                  1.06801000E-01
EEX.EEC.REFOIL                               8.67455000E-01
EEX.EEC.ELEC                                 1.64000000E-04
EEX.EEC.ENERINT                              1.14788580E+01
EEX.EEC.OTHERIND                             6.23294110E+01
EEX.OOE.AGRIC                                4.99666200E+00
EEX.OOE.COAL                                 1.49215000E-01
EEX.OOE.GAS                                  3.54200000E-03
EEX.OOE.REFOIL                               6.25270000E-02
EEX.OOE.ENERINT                              2.73433600E+00
EEX.OOE.OTHERIND                             9.31217800E+00
EEX.CHN.AGRIC                                4.37305000E-01
EEX.CHN.COAL                                 2.18790000E-02
EEX.CHN.OIL                                  1.73750000E-01
EEX.CHN.REFOIL                               2.97510000E-02
EEX.CHN.ENERINT                              7.32670000E-02
EEX.CHN.OTHERIND                             1.59567200E+00
EEX.FSU.AGRIC                                8.17200000E-03
EEX.FSU.COAL                                 1.13750000E-02
EEX.FSU.OIL                                  8.41550000E-02
EEX.FSU.GAS                                  6.01200000E-03
EEX.FSU.REFOIL                               1.32800000E-03
EEX.FSU.ELEC                                 4.00000000E-06
EEX.FSU.ENERINT                              1.29416000E-01
EEX.FSU.OTHERIND                             4.15872000E-01
EEX.IND.AGRIC                                2.01991000E-01
EEX.IND.COAL                                 2.10000000E-05
EEX.IND.ENERINT                              1.74730000E-02
EEX.IND.OTHERIND                             4.77007000E-01
EEX.EET.AGRIC                                1.71767000E-01
EEX.EET.COAL                                 7.02640000E-02
EEX.EET.GAS                                  1.75000000E-04
EEX.EET.REFOIL                               2.34800000E-02
EEX.EET.ELEC                                 1.00000000E-06
EEX.EET.ENERINT                              9.53378000E-01
EEX.EET.OTHERIND                             2.67565700E+00
EEX.DAE.AGRIC                                8.04655000E-01
EEX.DAE.COAL                                 9.08000000E-04
EEX.DAE.OIL                                  2.65300000E-03
EEX.DAE.GAS                                  6.63100000E-03
EEX.DAE.REFOIL                               8.44080000E-01
EEX.DAE.ENERINT                              1.26299600E+00
EEX.DAE.OTHERIND                             9.38324000E+00
EEX.BRA.AGRIC                                2.31099000E-01
EEX.BRA.COAL                                 7.20000000E-05
EEX.BRA.GAS                                  5.73000000E-04
EEX.BRA.REFOIL                               4.10847000E-01
EEX.BRA.ENERINT                              7.61523000E-01
EEX.BRA.OTHERIND                             2.94558400E+00
EEX.ROW.AGRIC                                2.10995900E+00
EEX.ROW.COAL                                 3.31500000E-03
EEX.ROW.OIL                                  1.47408500E+00
EEX.ROW.GAS                                  1.77857000E-01
EEX.ROW.REFOIL                               4.30881000E-01
EEX.ROW.ELEC                                 3.10000000E-05
EEX.ROW.ENERINT                              3.45780300E+00
EEX.ROW.OTHERIND                             6.73601600E+00
CHN.USA.AGRIC                                2.58271000E-01
CHN.USA.COAL                                 1.70000000E-04
CHN.USA.GAS                                  9.50000000E-05
CHN.USA.REFOIL                               3.81900000E-03
CHN.USA.ENERINT                              8.38020000E-01
CHN.USA.OTHERIND                             1.12881430E+01
CHN.JPN.AGRIC                                3.05200000E-03
CHN.JPN.REFOIL                               3.31320000E-02
CHN.JPN.ENERINT                              4.30875000E+00
CHN.JPN.OTHERIND                             1.61225470E+01
CHN.EEC.AGRIC                                4.40150000E-02
CHN.EEC.GAS                                  4.33960000E-02
CHN.EEC.REFOIL                               5.01800000E-03
CHN.EEC.ENERINT                              2.12925200E+00
CHN.EEC.OTHERIND                             7.91629000E+00
CHN.OOE.AGRIC                                1.08597300E+00
CHN.OOE.COAL                                 1.33597000E-01
CHN.OOE.REFOIL                               1.41000000E-04
CHN.OOE.ENERINT                              8.20276000E-01
CHN.OOE.OTHERIND                             2.00634800E+00
CHN.EEX.AGRIC                                3.85566000E-01
CHN.EEX.COAL                                 4.53430000E-02
CHN.EEX.REFOIL                               3.44510000E-02
CHN.EEX.ENERINT                              7.03575000E-01
CHN.EEX.OTHERIND                             1.17883100E+00
CHN.FSU.AGRIC                                7.04000000E-03
CHN.FSU.COAL                                 8.83810000E-02
CHN.FSU.REFOIL                               5.30000000E-05
CHN.FSU.ENERINT                              3.38278000E-01
CHN.FSU.OTHERIND                             2.03294000E-01
CHN.IND.AGRIC                                1.50950000E-02
CHN.IND.COAL                                 2.08000000E-04
CHN.IND.ENERINT                              7.33000000E-03
CHN.IND.OTHERIND                             6.21620000E-02
CHN.EET.AGRIC                                5.70380000E-02
CHN.EET.COAL                                 6.03148000E-01
CHN.EET.REFOIL                               2.08000000E-04
CHN.EET.ENERINT                              3.40691000E-01
CHN.EET.OTHERIND                             1.88961100E+00
CHN.DAE.AGRIC                                4.09617000E-01
CHN.DAE.COAL                                 7.78400000E-03
CHN.DAE.GAS                                  1.06800000E-03
CHN.DAE.REFOIL                               2.63860000E-02
CHN.DAE.ENERINT                              1.41281100E+00
CHN.DAE.OTHERIND                             1.41257970E+01
CHN.BRA.AGRIC                                2.29790000E-02
CHN.BRA.ENERINT                              7.05567000E-01
CHN.BRA.OTHERIND                             1.16563000E-01
CHN.ROW.AGRIC                                4.69939000E-01
CHN.ROW.COAL                                 2.56240000E-02
CHN.ROW.REFOIL                               1.57900000E-02
CHN.ROW.ENERINT                              1.30039700E+00
CHN.ROW.OTHERIND                             2.12809200E+00
FSU.USA.AGRIC                                3.67931000E-01
FSU.USA.REFOIL                               7.59030000E-02
FSU.USA.ENERINT                              1.81137000E-01
FSU.USA.OTHERIND                             1.80929000E-01
FSU.JPN.AGRIC                                1.71000000E-04
FSU.JPN.COAL                                 1.44043000E-01
FSU.JPN.REFOIL                               6.16720000E-02
FSU.JPN.ENERINT                              5.84585000E-01
FSU.JPN.OTHERIND                             6.00995000E-01
FSU.EEC.AGRIC                                3.13093000E-01
FSU.EEC.COAL                                 2.98591000E-01
FSU.EEC.GAS                                  7.67039000E-01
FSU.EEC.REFOIL                               5.86910000E-02
FSU.EEC.ELEC                                 5.29800000E-03
FSU.EEC.ENERINT                              2.04126300E+00
FSU.EEC.OTHERIND                             2.35622300E+00
FSU.OOE.AGRIC                                9.19474000E-01
FSU.OOE.GAS                                  1.08500000E-03
FSU.OOE.REFOIL                               1.53870000E-02
FSU.OOE.ELEC                                 5.92000000E-04
FSU.OOE.ENERINT                              7.52153000E-01
FSU.OOE.OTHERIND                             1.46116800E+00
FSU.EEX.AGRIC                                6.04006000E-01
FSU.EEX.REFOIL                               6.00000000E-06
FSU.EEX.ENERINT                              3.14274000E-01
FSU.EEX.OTHERIND                             4.47642400E+00
FSU.CHN.AGRIC                                6.54430000E-02
FSU.CHN.ENERINT                              1.81590000E-02
FSU.CHN.OTHERIND                             5.98729000E-01
FSU.IND.AGRIC                                2.52765000E-01
FSU.IND.ENERINT                              2.59679000E-01
FSU.IND.OTHERIND                             1.16047500E+00
FSU.EET.AGRIC                                3.59298000E-01
FSU.EET.REFOIL                               1.44300000E-03
FSU.EET.ENERINT                              1.97917500E+00
FSU.EET.OTHERIND                             2.06197540E+01
FSU.DAE.AGRIC                                1.33617000E-01
FSU.DAE.REFOIL                               1.58630000E-02
FSU.DAE.ENERINT                              2.60620000E-02
FSU.DAE.OTHERIND                             3.45386000E-01
FSU.BRA.AGRIC                                9.01080000E-02
FSU.BRA.ENERINT                              2.16510000E-02
FSU.BRA.OTHERIND                             6.90680000E-02
FSU.ROW.AGRIC                                1.78649900E+00
FSU.ROW.REFOIL                               2.03400000E-03
FSU.ROW.ENERINT                              2.07301100E+00
FSU.ROW.OTHERIND                             9.05770900E+00
IND.USA.AGRIC                                5.43080000E-02
IND.USA.COAL                                 5.90000000E-05
IND.USA.REFOIL                               5.82710000E-02
IND.USA.ENERINT                              5.92580000E-01
IND.USA.OTHERIND                             1.63103500E+00
IND.JPN.AGRIC                                1.20900000E-03
IND.JPN.COAL                                 1.63000000E-04
IND.JPN.REFOIL                               3.11990000E-02
IND.JPN.ENERINT                              4.99839000E-01
IND.JPN.OTHERIND                             8.50500000E-01
IND.EEC.AGRIC                                3.95270000E-02
IND.EEC.COAL                                 1.09000000E-04
IND.EEC.REFOIL                               4.24830000E-02
IND.EEC.ENERINT                              1.12545200E+00
IND.EEC.OTHERIND                             3.38072200E+00
IND.OOE.AGRIC                                5.43667000E-01
IND.OOE.COAL                                 4.82920000E-02
IND.OOE.REFOIL                               3.87420000E-02
IND.OOE.ENERINT                              3.32952000E-01
IND.OOE.OTHERIND                             4.02458000E-01
IND.EEX.AGRIC                                7.64720000E-02
IND.EEX.OIL                                  4.89671800E+00
IND.EEX.REFOIL                               7.42849000E-01
IND.EEX.ENERINT                              5.35340000E-02
IND.EEX.OTHERIND                             9.66000000E-02
IND.CHN.AGRIC                                4.34020000E-02
IND.CHN.OIL                                  4.82880000E-02
IND.CHN.REFOIL                               4.35200000E-02
IND.CHN.ENERINT                              6.83100000E-03
IND.CHN.OTHERIND                             2.27360000E-02
IND.FSU.AGRIC                                1.10200000E-03
IND.FSU.OIL                                  9.14840000E-02
IND.FSU.REFOIL                               7.14300000E-03
IND.FSU.ENERINT                              1.22492000E-01
IND.FSU.OTHERIND                             1.17680000E-02
IND.EET.AGRIC                                4.88340000E-02
IND.EET.REFOIL                               3.80000000E-03
IND.EET.ENERINT                              1.99696000E-01
IND.EET.OTHERIND                             5.17260000E-02
IND.DAE.AGRIC                                2.08861000E-01
IND.DAE.REFOIL                               2.22450000E-02
IND.DAE.ENERINT                              2.18792000E-01
IND.DAE.OTHERIND                             7.08237000E-01
IND.BRA.AGRIC                                4.76500000E-03
IND.BRA.ENERINT                              7.62140000E-02
IND.BRA.OTHERIND                             2.48238000E-01
IND.ROW.AGRIC                                1.03451000E-01
IND.ROW.OIL                                  7.97006000E-01
IND.ROW.REFOIL                               2.77536000E-01
IND.ROW.ENERINT                              2.84408000E-01
IND.ROW.OTHERIND                             2.32244000E-01
EET.USA.AGRIC                                1.18878000E-01
EET.USA.COAL                                 2.31323000E-01
EET.USA.GAS                                  4.00000000E-06
EET.USA.REFOIL                               7.51290000E-02
EET.USA.ENERINT                              1.09148000E-01
EET.USA.OTHERIND                             1.27385300E+00
EET.JPN.AGRIC                                2.44200000E-03
EET.JPN.COAL                                 1.67940000E-02
EET.JPN.REFOIL                               1.05020000E-02
EET.JPN.ENERINT                              8.34360000E-02
EET.JPN.OTHERIND                             2.63098000E-01
EET.EEC.AGRIC                                3.33890000E-01
EET.EEC.COAL                                 2.68476000E-01
EET.EEC.GAS                                  3.23800000E-03
EET.EEC.REFOIL                               2.81006000E-01
EET.EEC.ELEC                                 3.21684000E-01
EET.EEC.ENERINT                              2.36282800E+00
EET.EEC.OTHERIND                             8.49221600E+00
EET.OOE.AGRIC                                3.93336000E-01
EET.OOE.COAL                                 1.16563000E-01
EET.OOE.GAS                                  7.60000000E-05
EET.OOE.REFOIL                               1.44995000E-01
EET.OOE.ELEC                                 1.93136000E-01
EET.OOE.ENERINT                              5.98041000E-01
EET.OOE.OTHERIND                             1.59016700E+00
EET.EEX.AGRIC                                1.09208000E-01
EET.EEX.COAL                                 9.35570000E-02
EET.EEX.OIL                                  2.05401800E+00
EET.EEX.GAS                                  1.16700000E-01
EET.EEX.REFOIL                               4.68027000E-01
EET.EEX.ENERINT                              2.71994000E-01
EET.EEX.OTHERIND                             8.34977000E-01
EET.CHN.AGRIC                                5.73620000E-02
EET.CHN.COAL                                 1.48321000E-01
EET.CHN.OIL                                  9.70050000E-02
EET.CHN.REFOIL                               1.21680000E-02
EET.CHN.ENERINT                              9.64210000E-02
EET.CHN.OTHERIND                             9.10438000E-01
EET.FSU.AGRIC                                3.32870000E-02
EET.FSU.COAL                                 4.67431000E-01
EET.FSU.OIL                                  1.00138300E+00
EET.FSU.GAS                                  5.31943000E-01
EET.FSU.REFOIL                               1.09890000E-02
EET.FSU.ELEC                                 4.22631000E-01
EET.FSU.ENERINT                              3.55016800E+00
EET.FSU.OTHERIND                             9.61995500E+00
EET.IND.AGRIC                                8.47800000E-03
EET.IND.COAL                                 1.09000000E-04
EET.IND.ENERINT                              1.18270000E-02
EET.IND.OTHERIND                             2.47057000E-01
EET.DAE.AGRIC                                2.40320000E-02
EET.DAE.COAL                                 3.12000000E-04
EET.DAE.OIL                                  7.67200000E-03
EET.DAE.REFOIL                               9.88000000E-04
EET.DAE.ENERINT                              1.95700000E-02
EET.DAE.OTHERIND                             2.50275000E-01
EET.BRA.AGRIC                                1.16422000E-01
EET.BRA.ENERINT                              2.04580000E-02
EET.BRA.OTHERIND                             3.90632000E-01
EET.ROW.AGRIC                                3.43445000E-01
EET.ROW.COAL                                 1.83430000E-02
EET.ROW.OIL                                  1.34074670E+01
EET.ROW.GAS                                  2.21463200E+00
EET.ROW.REFOIL                               5.87498000E-01
EET.ROW.ELEC                                 1.24649000E-01
EET.ROW.ENERINT                              2.04645400E+00
EET.ROW.OTHERIND                             3.21227800E+00
DAE.USA.AGRIC                                2.05932300E+00
DAE.USA.COAL                                 3.00383000E-01
DAE.USA.GAS                                  1.19000000E-04
DAE.USA.REFOIL                               1.79931600E+00
DAE.USA.ENERINT                              2.92554900E+00
DAE.USA.OTHERIND                             2.12622900E+01
DAE.JPN.AGRIC                                1.36313000E-01
DAE.JPN.COAL                                 3.35500000E-03
DAE.JPN.OIL                                  8.00000000E-06
DAE.JPN.REFOIL                               7.57961000E-01
DAE.JPN.ENERINT                              6.93635900E+00
DAE.JPN.OTHERIND                             1.92315530E+01
DAE.EEC.AGRIC                                1.46717000E-01
DAE.EEC.COAL                                 1.01000000E-04
DAE.EEC.OIL                                  1.83800000E-03
DAE.EEC.GAS                                  3.72300000E-03
DAE.EEC.REFOIL                               1.41660000E-01
DAE.EEC.ELEC                                 9.44800000E-03
DAE.EEC.ENERINT                              3.16588200E+00
DAE.EEC.OTHERIND                             1.07498910E+01
DAE.OOE.AGRIC                                1.28056200E+00
DAE.OOE.COAL                                 9.10200000E-01
DAE.OOE.OIL                                  2.10458000E-01
DAE.OOE.GAS                                  3.36500000E-03
DAE.OOE.REFOIL                               1.25702000E-01
DAE.OOE.ENERINT                              1.42080400E+00
DAE.OOE.OTHERIND                             3.09598700E+00
DAE.EEX.AGRIC                                1.87589600E+00
DAE.EEX.COAL                                 1.43696000E-01
DAE.EEX.OIL                                  8.69056000E+00
DAE.EEX.GAS                                  1.37893000E-01
DAE.EEX.REFOIL                               1.59450900E+00
DAE.EEX.ENERINT                              1.22707800E+00
DAE.EEX.OTHERIND                             4.07458500E+00
DAE.CHN.AGRIC                                1.23485200E+00
DAE.CHN.COAL                                 4.57730000E-02
DAE.CHN.OIL                                  1.12740200E+00
DAE.CHN.GAS                                  4.92000000E-04
DAE.CHN.REFOIL                               5.76284000E-01
DAE.CHN.ENERINT                              7.32883000E-01
DAE.CHN.OTHERIND                             1.03494350E+01
DAE.FSU.AGRIC                                1.43000000E-03
DAE.FSU.COAL                                 1.03100000E-03
DAE.FSU.OIL                                  1.41140000E-02
DAE.FSU.GAS                                  2.74000000E-04
DAE.FSU.REFOIL                               8.50000000E-05
DAE.FSU.ENERINT                              1.45530000E-02
DAE.FSU.OTHERIND                             2.00410000E-02
DAE.IND.AGRIC                                9.14540000E-02
DAE.IND.COAL                                 6.91000000E-04
DAE.IND.OIL                                  8.99240000E-02
DAE.IND.REFOIL                               3.21410000E-02
DAE.IND.ENERINT                              3.08550000E-02
DAE.IND.OTHERIND                             7.02015000E-01
DAE.EET.AGRIC                                4.08400000E-03
DAE.EET.COAL                                 2.18500000E-03
DAE.EET.OIL                                  4.43000000E-04
DAE.EET.REFOIL                               3.33610000E-02
DAE.EET.ENERINT                              1.25737000E-01
DAE.EET.OTHERIND                             1.46772000E-01
DAE.BRA.AGRIC                                5.73380000E-02
DAE.BRA.REFOIL                               8.08600000E-03
DAE.BRA.ENERINT                              2.30448000E-01
DAE.BRA.OTHERIND                             2.54997000E-01
DAE.ROW.AGRIC                                1.80289900E+00
DAE.ROW.COAL                                 4.59160000E-02
DAE.ROW.OIL                                  8.62926400E+00
DAE.ROW.GAS                                  1.36700000E-02
DAE.ROW.REFOIL                               8.88932000E-01
DAE.ROW.ENERINT                              2.30142900E+00
DAE.ROW.OTHERIND                             3.40499700E+00
BRA.USA.AGRIC                                3.06277000E-01
BRA.USA.COAL                                 1.78049000E-01
BRA.USA.GAS                                  2.47000000E-04
BRA.USA.REFOIL                               4.48320000E-02
BRA.USA.ENERINT                              5.03863000E-01
BRA.USA.OTHERIND                             2.71194200E+00
BRA.JPN.AGRIC                                2.11700000E-03
BRA.JPN.COAL                                 3.10000000E-05
BRA.JPN.REFOIL                               5.80000000E-05
BRA.JPN.ENERINT                              7.39050000E-02
BRA.JPN.OTHERIND                             4.69435000E-01
BRA.EEC.AGRIC                                4.61130000E-02
BRA.EEC.COAL                                 5.62800000E-03
BRA.EEC.GAS                                  2.77000000E-04
BRA.EEC.REFOIL                               2.70830000E-02
BRA.EEC.ENERINT                              5.34702000E-01
BRA.EEC.OTHERIND                             1.65729000E+00
BRA.OOE.AGRIC                                2.26804000E-01
BRA.OOE.COAL                                 5.97940000E-02
BRA.OOE.REFOIL                               6.00000000E-06
BRA.OOE.ENERINT                              1.13799000E-01
BRA.OOE.OTHERIND                             4.14338000E-01
BRA.EEX.AGRIC                                1.44314000E-01
BRA.EEX.COAL                                 1.58000000E-03
BRA.EEX.OIL                                  6.88388800E+00
BRA.EEX.GAS                                  5.78900000E-03
BRA.EEX.REFOIL                               6.14850000E-02
BRA.EEX.ENERINT                              1.14234000E-01
BRA.EEX.OTHERIND                             2.21917000E-01
BRA.CHN.AGRIC                                4.23200000E-03
BRA.CHN.OIL                                  7.10234000E-01
BRA.CHN.ENERINT                              5.34400000E-03
BRA.CHN.OTHERIND                             2.55400000E-03
BRA.FSU.OIL                                  4.48600000E-03
BRA.FSU.ENERINT                              4.70700000E-03
BRA.FSU.OTHERIND                             6.69000000E-04
BRA.IND.AGRIC                                7.28000000E-04
BRA.IND.ENERINT                              6.70000000E-05
BRA.IND.OTHERIND                             1.68800000E-03
BRA.EET.AGRIC                                1.75900000E-03
BRA.EET.COAL                                 4.49020000E-02
BRA.EET.REFOIL                               7.95500000E-03
BRA.EET.ENERINT                              5.49560000E-02
BRA.EET.OTHERIND                             9.08260000E-02
BRA.DAE.AGRIC                                6.87510000E-02
BRA.DAE.REFOIL                               4.20000000E-05
BRA.DAE.ENERINT                              3.90500000E-03
BRA.DAE.OTHERIND                             7.62660000E-02
BRA.ROW.AGRIC                                4.63306000E-01
BRA.ROW.COAL                                 7.49000000E-04
BRA.ROW.OIL                                  2.06933000E-01
BRA.ROW.GAS                                  1.59553000E-01
BRA.ROW.REFOIL                               8.76910000E-02
BRA.ROW.ENERINT                              8.06217000E-01
BRA.ROW.OTHERIND                             4.97068000E-01
ROW.USA.AGRIC                                1.34597600E+00
ROW.USA.COAL                                 3.16440000E-02
ROW.USA.GAS                                  2.67790000E-02
ROW.USA.REFOIL                               4.40156000E-01
ROW.USA.ENERINT                              2.33843200E+00
ROW.USA.OTHERIND                             3.76739440E+01
ROW.JPN.AGRIC                                1.73970000E-02
ROW.JPN.COAL                                 3.98000000E-04
ROW.JPN.REFOIL                               7.53400000E-03
ROW.JPN.ENERINT                              1.21047600E+00
ROW.JPN.OTHERIND                             1.19160000E+01
ROW.EEC.AGRIC                                2.05781500E+00
ROW.EEC.COAL                                 2.72190000E-02
ROW.EEC.OIL                                  7.74880000E-02
ROW.EEC.GAS                                  4.39070000E-02
ROW.EEC.REFOIL                               1.37313500E+00
ROW.EEC.ELEC                                 4.36207000E-01
ROW.EEC.ENERINT                              1.22138210E+01
ROW.EEC.OTHERIND                             5.37667880E+01
ROW.OOE.AGRIC                                1.96394100E+00
ROW.OOE.COAL                                 3.29890000E-02
ROW.OOE.OIL                                  6.92010000E-02
ROW.OOE.GAS                                  2.72201000E-01
ROW.OOE.REFOIL                               1.29945000E-01
ROW.OOE.ELEC                                 6.78500000E-02
ROW.OOE.ENERINT                              3.56386100E+00
ROW.OOE.OTHERIND                             8.79019700E+00
ROW.EEX.AGRIC                                9.82325000E-01
ROW.EEX.COAL                                 1.50250000E-02
ROW.EEX.OIL                                  9.67762600E+00
ROW.EEX.GAS                                  4.19650000E-02
ROW.EEX.REFOIL                               6.59118000E-01
ROW.EEX.ENERINT                              3.64821000E-01
ROW.EEX.OTHERIND                             5.08489100E+00
ROW.CHN.AGRIC                                8.79396000E-01
ROW.CHN.COAL                                 1.59560000E-02
ROW.CHN.OIL                                  1.86495000E-01
ROW.CHN.REFOIL                               2.98320000E-02
ROW.CHN.ENERINT                              1.38934000E-01
ROW.CHN.OTHERIND                             2.38475100E+00
ROW.FSU.AGRIC                                2.99400000E-02
ROW.FSU.COAL                                 1.68190000E-02
ROW.FSU.OIL                                  1.38746000E-01
ROW.FSU.GAS                                  6.55130000E-02
ROW.FSU.REFOIL                               2.24400000E-03
ROW.FSU.ELEC                                 3.64100000E-03
ROW.FSU.ENERINT                              1.32121400E+00
ROW.FSU.OTHERIND                             2.55657100E+00
ROW.IND.AGRIC                                1.03325000E-01
ROW.IND.COAL                                 2.00000000E-05
ROW.IND.OIL                                  6.88460000E-02
ROW.IND.ENERINT                              2.11420000E-02
ROW.IND.OTHERIND                             3.95316000E-01
ROW.EET.AGRIC                                1.70120000E-01
ROW.EET.COAL                                 3.61800000E-02
ROW.EET.GAS                                  8.66000000E-04
ROW.EET.REFOIL                               4.54340000E-02
ROW.EET.ELEC                                 2.46500000E-03
ROW.EET.ENERINT                              1.01857300E+00
ROW.EET.OTHERIND                             3.06234400E+00
ROW.DAE.AGRIC                                5.99556000E-01
ROW.DAE.COAL                                 5.42000000E-04
ROW.DAE.OIL                                  4.60500000E-03
ROW.DAE.GAS                                  3.62000000E-03
ROW.DAE.REFOIL                               6.02333000E-01
ROW.DAE.ELEC                                 8.43500000E-02
ROW.DAE.ENERINT                              9.44452000E-01
ROW.DAE.OTHERIND                             8.16985500E+00
ROW.BRA.AGRIC                                3.68024000E-01
ROW.BRA.COAL                                 7.40000000E-05
ROW.BRA.GAS                                  9.10800000E-03
ROW.BRA.REFOIL                               7.47820000E-02
ROW.BRA.ENERINT                              6.32823000E-01
ROW.BRA.OTHERIND                             2.18075200E+00
/

TABLE ETA(R,*)  Income elasticities of demand

         FOODBEV      ENERGY   TRNSPCOMM       OTHER
 USA       0.500       0.500       0.800       1.100
 JPN       0.500       0.500       0.800       1.100
 EEC       0.500       0.500       0.800       1.100
 OOE       0.500       0.500       0.800       1.100
 EEX       0.600       0.600       0.900       1.200
 CHN       0.700       0.800       1.200       1.500
 FSU       0.600       0.600       0.900       1.200
 IND       0.700       0.800       1.200       1.500
 EET       0.600       0.600       0.900       1.200
 DAE       0.600       0.600       0.900       1.200
 BRA       0.600       0.600       0.900       1.200
 ROW       0.600       0.600       0.900       1.200  ;

TABLE ETAF(R,G) Supply elasticities for fixed factors

                  AGRIC   COAL     OIL     GAS     ELEC
 USA                 2       4               0      0.2
 JPN                 1       4               0      0.2
 EEC                 1       4               0      0.2
 OOE                 1       4               0      0.2
 EEX                 3       4      0        0      0.2
 CHN                 3       5               0      0.2
 FSU                 3       5               0      0.2
 IND                 3       5               0      0.2
 EET                 3       5               0      0.2
 DAE                 3       5               0      0.2
 BRA                 3       5               0      0.2
 ROW                 3       5               0      0.2;

TABLE CONVRATE(R,G,*) Reserves conversion rates for oil and gas

           OIL.LOW      OIL.HIGH    OIL.REF
 USA      0.022600      0.028500    0.02630
 JPN      0.069800      0.069800    0.06980
 EEC      0.042300      0.058300    0.05200
 OOE      0.009800      0.011600    0.01090
 EEX      0.100000      0.100000    0.10000
 CHN      0.022500      0.026300    0.02490
 FSU      0.027700      0.033400    0.03120
 IND      0.083900      0.123300    0.10510
 EET      0.029320      0.035500    0.03316
 DAE      0.003430      0.003430    0.00343
 BRA      0.073750      0.095000    0.08613
 ROW      0.073750      0.095000    0.08613

 +        GAS.LOW       GAS.HIGH    GAS.REF
 USA      0.018640      0.032190    0.02569
 JPN      0.012640      0.021700    0.01743
 EEC      0.049480      0.065680    0.05154
 OOE      0.049480      0.065680    0.05154
 EEX      0.100000      0.100000    0.10000
 CHN      0.028310      0.028310    0.02831
 FSU      0.062210      0.062210    0.06221
 IND      0.028310      0.028310    0.02831
 EET      0.049480      0.065680    0.05154
 DAE      0.028310      0.028310    0.02831
 BRA      0.018640      0.032190    0.02569
 ROW      0.018640      0.032190    0.02569;

TABLE RES0YTF(R,X)      Base year oil and gas reserves to yet-to-find ratio

           OIL       GAS
 USA   0.69300   0.31810
 JPN   1.00000   0.18630
 EEC   1.13570   0.76180
 OOE   0.20820   0.76180
 EEX   1.65900   1.65900
 CHN   0.23660   0.06424
 FSU   0.44200   0.50680
 IND   0.64290   0.06424
 EET   0.50000   1.00000
 DAE   0.06670   0.05308
 BRA   0.28000   0.03800
 ROW   0.28000   0.03800  ;

TABLE RES0ADJ(R,X)      Adjustment factor for base year oil and gas reserves

           OIL       GAS
 USA   1.00000   0.80000
 JPN   1.00000   1.00000
 EEC   1.00000   0.90000
 OOE   1.00000   0.90000
 EEX   0.43000   1.00000
 CHN   1.00000   1.00000
 FSU   1.00000   1.00000
 IND   1.00000   1.00000
 EET   1.00000   0.90000
 DAE   1.00000   1.00000
 BRA   1.00000   1.00000
 ROW   1.00000   1.00000;

TABLE EXTRATE(R,X)      Reserve extraction rates for oil and gas

        OIL       GAS   
 USA   0.06250   0.05470
 JPN   0.04170   0.01710
 EEC   0.04500   0.02730
 OOE   0.05390   0.02730
 EEX   0.01300   0.01300
 CHN   0.04550   0.01670
 FSU   0.05560   0.01600
 IND   0.04000   0.01670
 EET   0.06670   0.02730
 DAE   0.05000   0.01670
 BRA   0.06000   0.05470
 ROW   0.06000   0.05470  ;

* ============================================================================
*       Compute subsistence consumption levels consistent with the specified
*       income elasticities of demand:

PARAMETER   C0(R)  Benchmark private consumption;   C0(R) = SUM(C, CONS0(R,C));

VARIABLE        SC(R,C)         Subsistence consumption;
EQUATION        INCELAS(R,C)    Income elasticity of demand;

INCELAS(R,C)..  
  ETA(R,C)*(C0(R)-SUM(CC,SC(R,CC))) =E= C0(R)*(CONS0(R,C)-SC(R,C))/CONS0(R,C);

MODEL CALIB /INCELAS/;  
SOLVE CALIB USING MCP;  
DISPLAY SC.L;
* --- end bmkdata.gms

*=====================================================================
*       Define some additional benchmark parameters to facilitate
*       model specification:

PARAMETER
        A0(R,I)         Benchmark Armington supply,
        G0(R)           Benchmark public expenditure,
        GS0(R)          Benchmark government income
        INV0(R)         Benchmark capital formation 
        L0(R)           Benchmark labor income
        KE0(G,R)        Benchmark value of capital-energy-fixed factor inputs
        EN0(G,R)        Benchmark value of energy inputs to intermediate demand
        ENC0(C,R)       Benchmark value of energy inputs to consumer demand
        ENG0(R)         Benchmark value of energy inputs to government demand
        ENI0(R)         Benchmark value of energy inputs to investment
        EUSE0(E,R)      Benchmark value of energy use - intermediate + final;

A0(R,G) = XP0(R,G) - ES0(R,G) + XM0(R,G) - STXY0(R,G) - TARY0(R,G);

G0(R)   = KAPDG0(R)+LABDG0(R)+SUM(G, XDG0(R,G)+XMG0(R,G))+TRG0(R);

GS0(R)  = TAXH0(R) + SAVG0(R) + SUM(I,PTXY0(R,I) - STXY0(R,I) - TARY0(R,I));

INV0(R) = SUM(G, XDI0(R,G)+XMI0(R,G));

L0(R)   = SUM(I, LABD0(R,I)) + LABDG0(R);

KE0(G,R)        = KAPD0(R,G) + FFACTD0(R,G) + SUM(E, XDP0(R,E,G)+XMP0(R,E,G));

EN0(G,R)        = SUM(E, XDP0(R,E,G) + XMP0(R,E,G));

ENC0(C,R)       = SUM(E, XDC0(R,E,C) + XMC0(R,E,C));

ENG0(R)         = SUM(E, XDG0(R,E) + XMG0(R,E)); 

ENI0(R)         = SUM(E, XDI0(R,E) + XMI0(R,E));

EUSE0(E,R)      =  SUM(G, XDP0(R,E,G) + XMP0(R,E,G)) + XDG0(R,E) + XMG0(R,E)
                 + SUM(C, XDC0(R,E,C) + XMC0(R,E,C)) + XDI0(R,E) + XMI0(R,E);
                 
*=====================================================================
*       Clean up an imbalance in the oil supply and demand data:

PARAMETER       CJ(E,R) Oil market adjustment equalizing supply and demand (?);

CJ(E,R) = 1;
CJ("OIL",R) = (EUSE0("OIL",R)-XDP0(R,"OIL","REFOIL") - XMP0(R,"OIL","REFOIL"))
                 / EUSE0("OIL",R);
DISPLAY CJ; 

* ============================================================================
*       Convert base year tax revenues into rates for application in the
*       model:

PARAMETER       TA(R,G)         Tax rate on domestic sales (energy tax),
                TD(R,G)         Tax rate on domestic production;

TA(R,G)  = -(STXY0(R,G)+TARY0(R,G)) / A0(R,G);
TD(R,G)  = PTXY0(R,G) / XP0(R,G);

* ============================================================================
*       Declare and specify some additional benchmark statistics:

PARAMETER 
        ROR(R)          Benchmark rate of return,
        DEPR(R)         Benchmark depreciation rate
        SRVSHR(R)       Single period survival share;


ROR(R)      = (KAPDG0(R) + SUM(I, KAPD0(R,I))) / KSTOCK0(R);
DEPR(R)     = DEPREC0(R) / KSTOCK0(R);
SRVSHR(R) = (1-DEPR(R))**5;

* ============================================================================
*       Generate an echo-print of some interesting benchmark statistics:
*
PARAMETER       ECHOP           Benchmark statistics;

ECHOP(R,"STK")  = round( SUM(I,XDST0(R,I)+XMST0(R,I)), 1);
ECHOP(R,"INV")  = round( SUM(I,XDI0(R,I)+XMI0(R,I)), 1);
ECHOP(R,"ROR")  = round( 100 * ROR(R), 1);
ECHOP(R,"DEPR") = round(100 * DEPR(R), 1);

OPTION ECHOP:1;
DISPLAY ECHOP,
        "STK    Total value of change in stocks",
        "INV    Total value of invement",
        "ROR    Implicit rate of return (%)",
        "DEPR   Implicit depreciation rate (%)";

*=====================================================================
*       Check consistency of the benchmark data by doing some summations.

*       In these calculations, we round results to three decimal points 
*       so that it is easier to scan results  (we don't care about errors 
*       of 1.0E-4 or less).

PARAMETER
        MKTDOM(R,I)     Domestic market check      -- should = 0
        MKTEXP(R,I)     Export balance             -- should = 0
        MKTIMP(R,I)     Import balance             -- should = 0,
        MKTCON(R,C)     Consumptiton market        -- should = 0,
        INCBAL(R)       Household income balance   -- should = 0,
        OILBAL(OIL)     Oil supply demand balance  -- should = 0,
        FXCBAL(R)       Foreign exchange balance   -- should = 0,
        GOVBAL(*)       Government budget          -- should = 0,
        SAVBAL(R)       Investment-savings balance -- should = 0;

$eolcom !

MKTDOM(R,I) = round(
        XP0(R,I)                ! value of output gross of tax
        - STXY0(R,I)            ! less sales tax payment
        - SUM(J,XDP0(R,I,J))    ! less intermediate demand
        - SUM(C,XDC0(R,I,C))    ! less final demand for consumer goods
        - XDG0(R,I)             ! less final demand for government
        - XDI0(R,I)             ! less final demand for investment
        - XDST0(R,I)            ! less stock change
        - ES0(R,I)              ! less exports  
                , 3);
DISPLAY MKTDOM;

MKTEXP(R,I) = round( 
        ES0(R,I)                        ! Total exports
        - SUM(RR, WTFLOW0(RR,R,I))      ! less exports in bilateral trade flows
                , 3)
DISPLAY MKTEXP;

MKTIMP(R,I) = round(
        XM0(R,I)                        ! Total imports
        - SUM(RR, WTFLOW0(R,RR,I))      ! less imports in bilateral trade flows
                , 3);
DISPLAY MKTIMP;

MKTCON(R,C) = round(
        CONS0(R,C)              ! Value of consumer expenditure for good C
        - SUM(I, XDC0(R,I,C))   ! Less value of domestic inputs to good C
        - SUM(I, XMC0(R,I,C))   ! Less value of imported inputs to good C
                ,3);
DISPLAY MKTCON; 

INCBAL(R) = round(
        + SUM(G,LABD0(R,G))     ! Labor income
        + LABDG0(R)
        + SUM(G,KAPD0(R,G))     ! Capital income
        + KAPDG0(R)
        + SUM(G,FFACTD0(R,G))   ! Fixed factor rents
        + TRG0(R)               ! Transfers from the government
        - SUM(C,CONS0(R,C))     ! Less final demand
        - TAXH0(R)              ! Less tax payments
        - DEPREC0(R)            ! Less depreciation costs
        - SAVH0(R)              ! Less savings
                ,3);

DISPLAY INCBAL;                

OILBAL(OIL) = round(
        SUM(R,                  ! World total:
          XP0(R,OIL)            ! Value of production gross taxes
        - STXY0(R,OIL)          ! Less stock increases
        - SUM(J,XDP0(R,OIL,J))  ! Less intermediate demand
        - SUM(C,XDC0(R,OIL,C))  ! Less consumer demand
        - XDG0(R,OIL)           ! Less government demand
        - XDI0(R,OIL)           ! Less investment demand
        - XDST0(R,OIL)          ! Less tax payments
        - ES0(R,OIL))           ! Less exports
                ,3);
DISPLAY OILBAL;      

FXCBAL(R) = round(
        SUM(I, ES0(R,I))        ! Value of exports
        + SAVF0(R)              ! Value of net foreign borrowing
        - SUM(I, XM0(R,I))      ! Less value of imports
                ,3);
DISPLAY FXCBAL;

GOVBAL(R) = round(
        TAXH0(R)                ! Tax revenue from households
        + SUM(I, PTXY0(R,I))    ! Indirect tax revenue
        - SUM(I, TARY0(R,I))    ! Tariff revenue
        - SUM(I, STXY0(R,I))    ! Sales tax revenue 
        - TRG0(R)               ! Less transfers to households
        - LABDG0(R)             ! Less public wage payments
        - KAPDG0(R)             ! Less capital payments
        - SUM(G,XDG0(R,G))      ! Less government purchases of domestic goods
        - SUM(G, XMG0(R,G))     ! Less government purchases of imported goods
        + SAVG0(R)              ! Less government borrowing
                ,3);
DISPLAY GOVBAL;

SAVBAL(R)= round( 
        SAVH0(R)                ! Household savings
        + SAVF0(R)              ! Foreign savings
        + DEPREC0(R)            ! Depreciation 
        - SAVG0(R)              ! Less government borrowing
        - SUM(I,XDST0(R,I))     ! Less changes in domestic stock 
        - SUM(I,XMST0(R,I))     ! Less changes in imported stock 
        - SUM(I,XDI0(R,I))      ! Less changes in domestic investment demand
        - SUM(I,XMI0(R,I))      ! Less changes in imported investment demand
                ,3);
DISPLAY SAVBAL;

* ============================================================================
*       Read the carbon and energy data: 

PARAMETER   CO2perTJ(E) Carbon intensity (tons carbon per terajoule)

        /COAL           24.686
         OIL            20.730
         GAS            13.473
         REFOIL         20.730
         ELEC           0/;

TABLE TJ_85D(R,E) Energy transformation coefficients (TJ per billion US$1985)

            COAL            OIL            GAS        REFOIL        ELEC
USA     0.77392863     0.21500844     0.35049142     0.14487117    0.03666328
JPN     0.18333706     0.19020428     0.20264218     0.11774523    0.02878860
EEC     0.44055759     0.20084558     0.21657994     0.12084787    0.03611633
OOE     0.87697120     0.24021348     0.36637941     0.13963108    0.06265089
EEX     1.09960583     0.32586471     0.34825090     0.13934171    0.04533677
CHN     1.56175400     0.21069774     0.31063511     0.13201714    0.13791845
FSU     1.59455539     1.18700000     2.36671885     1.18697639    0.29648470
IND     1.20249187     0.35550614     0.55303922     0.16871833    0.07785827
EET     1.17001266     0.33892263     0.64022308     0.13810134    0.08988690
DAE     0.46830608     0.25073499     0.20418787     0.09398377    0.04111171
BRA     0.30533072     0.27395807     0.47145186     0.12541675    0.08605055
ROW     1.26048079     0.22679826     0.14891489     0.10603939    0.04468788;

* ============================================================================
*       Declare and initialize parameters which evolve over time::

PARAMETER
        KAPITAL(R)      Capital supply
        LABOR(R)        Labor supply in efficiency units
        STOCK(G,R)      Stock demand (set to zero after first period),
        PFBAR(G,R)      Lagged value of fixed-factor relative price
        FFACT(G,R)      Fixed factor supply
        XINV(R)         Exogenous investment
        CARBLIM(R)      Regional CO2 emission target
        LABD(R,G)       Reference level of labor use
        ENE(G,R)        Reference value of energy use
        POPINDEX(R)     Population index
        SAVH(R)         Household savings
        SAVF(R)         Foreign savings
        ENCE(C,R)       Total energy demand for consumption 
        ENGE(R)         Government demand for energy bundle
        ENIE(R)         Energy demand for investment;

KAPITAL(R)  = SUM(G,KAPD0(R,G))+KAPDG0(R);
LABOR(R)    = L0(R);
STOCK(G,R)  = XDST0(R,G)+XMST0(R,G);
PFBAR(G,R)  = 1;
XINV(R)     = INV0(R)-SAVH0(R);
SAVF(R)     = SAVF0(R);
CARBLIM(R)  = 0;
LABD(R,G)   = LABD0(R,G);
ENE(G,R)    = EN0(G,R);
POPINDEX(R) = 1;
FFACT(G,R)  = FFACTD0(R,G);
SAVH(R)     = SAVH0(R);
ENCE(C,R)   = ENC0(C,R); 
ENGE(R)     = ENG0(R);
ENIE(R)     = ENI0(R);

*======================================================================
*       Read assumptions for backstop technologies:

* --- begin backstop.gms (folded in from the MCPLIB file)
*==file backstop.gms  --- GAMS source code

$ontext
===============================================================================
       The EPPA (Emission Projection and Policy Analysis) Model

     MIT Joint Program on the Science and Policy of Global Change

Zili Yang, Richard Eckaus, A. Denny Ellerman, Henry Jacoby, Thomas Rutherford

               Originally based on the OECD Green Model

                    Current Version: August, 1995

This file (BACKSTOP.GMS) contains GAMS source code which: 

        (i)   Declares the set of backstop technologies.
        (ii)  Declares when backstop technologies become available.
        (iii) Specifies parameter values for cost and supply characteristics.

              Currently, this file is a "place holder".

===============================================================================
$offtext

SETS
        BT              Backstop energy-supply technologies /
                        SYNF-OIL        Synthetic oil from coal shale /,

        INUSE(BT,R)     Identifies currently available backstop technologies,

        INTRO(BT,R,T)   Identifies when the backstops become active;


*       In the initial version of the model do not introduce backstops:

INUSE(BT,R)   = NO;
INTRO(BT,R,T) = NO;

*       Uncomment following statement to introduce SYNF-OIL in 2020:

*       INTRO("SYNF-OIL",R,"2020") = YES;

TABLE BSOUT(BT,G) Backstop technology energy output coefficients

                REFOIL   
SYNF-OIL            1

TABLE BSINP(BT,*) Backstop technology input coefficients

                  K     COAL    L   
SYNF-OIL         1.0    1.5     0.3


TABLE BSADJ(R,*)  Backstop region-specific factor cost adjustment factors

                L       K
        USA     1       1  
        JPN     1       1  
        EEC     1       1  
        OOE     1       1  
        EEX     1       1  
        CHN     2       2  
        FSU     1       2  
        IND     2       1.5
        EET     1       1.5
        DAE     1       2  
        BRA     1.5     1.5
        ROW     1       1 ;
* --- end backstop.gms

*=====================================================================
*       Define elasticities of substitution ("free" parameters which
*       are not subject to benchmark consistency.

TABLE   ESUB   Elasticities of substitution common across regions
               
*       DM      Domestic versus import Armington elasticity
*       MM      Intra-import Armington elasticity
*       L_KEF   Labor versus capital-energy-fixed factor
*       E_KF    Energy versus capital-fixed factor
*       K_F     Capital versus fixed factor

               DM      MM      L_KEF   E_KF    K_F      E
AGRIC          2        3       1.0     0.7     0.2     2
COAL           3        4       1.0     0.7     0.2     2
OIL            3        4       1.0     0.7     0.2     2
GAS            3        4       1.0     0.7     0.2     2
REFOIL         3        4       1.0     0.7     0.2     2
ELEC           0.3      0.5     1.0     0.7     0.2     2
ENERINT        2        3       1.0     0.7     0.2     2
OTHERIND       2        3       1.0     0.7     0.2     2
GOVT                                                    2
CONS                                                    2 
INV                                                     2

SCALAR ESUBG Elasticity in government demand /1.2/;

*=====================================================================
*       Declare and initialize putty-clay input coefficients, assuming
*       that extant capital has identical characteristics to new 
*       vintage in the base year:

SET     PCLAY(G,R)      Flag for putty-clay capital,
        V               Vintages identified by age /V5,V10,V15,V20/,
        V5(V)           Youngest vintage with rigid coefficients /V5/,
        VINTG(G,R)      Pointer to operating vintages;


PARAMETER

        X_DE(R,E,G)     Energy input coefficient for extant production
        X_DF(R,G)       Fixed-factor input coefficient for extant production
        X_DK(R,G)       Capital input coefficient for extant production
        X_DL(R,G)       Labor input coefficient for extant production
        X_K(G,R)        Extant capital endowment

        V_DE(R,E,G,V)   Energy input coefficient for vintage production
        V_DF(R,G,V)     Fixed-factor input coefficient for vintage production
        V_DK(R,G,V)     Capital input coefficient for vintage production
        V_DL(R,G,V)     Labor input coefficient for vintage production
        V_K(G,V,R)      Vintage capital endowment;

*       Check the benchmark with the putty-putty model:

PCLAY(G,R) = NO;        VINTG(G,R) = NO;
X_DE(R,E,G) = 0;        V_DE(R,E,G,V) = 0;
X_DF(R,G) = 0;          V_DF(R,G,V) = 0;
X_DK(R,G) = 0;          V_DK(R,G,V) = 0;
X_DL(R,G) = 0;          V_DL(R,G,V) = 0;
X_K(G,R) = 0;           V_K(G,V,R) = 0;

$ONTEXT

*=====================================================================
*       SPECIFY THE SINGLE-PERIOD SUBMODEL:
*=====================================================================

$MODEL:EPPA

$SECTORS:
        D(G,R)                  ! Domestic production 
        DX(G,R)$PCLAY(G,R)      ! Extant production (clay)
        DV(G,V,R)$V_K(G,V,R)    ! Vintage productino (clay)
        KE(G,R)                 ! Capital-energy-fixed factor demand 
        EN(G,R)                 ! Energy inputs to production

        A(G,R)$(NOT X(G))       ! Armington aggregator

        GOVT(R)                 ! Government output index
        INV(R)                  ! Investment index
        Z(C,R)                  ! Consumption index

        W(R)                    ! LES consumption demand index

        OILC(R)                 ! Oil consumption
        GASC(R)                 ! Gas consumption

        ENC(C,R)$ENC0(C,R)      ! Energy inputs to consumption
        ENG(R)                  ! Energy inputs to government
        ENI(R)$ENI0(R)          ! Energy inputs to investment

        ED(E,R)                 ! Conventional energy demand
        EB(BT,R)$INUSE(BT,R)    ! Backstop energy supply

$COMMODITIES:

        PD(G,R)$(NOT X(G))      ! Domestic output price

        PL(R)                   ! Labor wage index 
        PK(R)                   ! Capital price index
        PKX(G,R)$PCLAY(G,R)     ! Extant capital price index
        PKV(G,V,R)$V_K(G,V,R)   ! Extant capital price index

        PKE(G,R)                ! Capital-energy-fixed factor composite price 
        PEN(G,R)                ! Energy inputs price index

        PWOIL                   ! World market price of oil
        PWGAS                   ! World market price of gas

        PA(G,R)$(NOT X(G))      ! Armington composite supply price

        PC(C,R)                 ! Consumer goods price 

        PF(G,R)$FFACTD0(R,G)    ! Fixed factor price index

        PG(R)                   ! Government provision cost index
        PINV(R)                 ! Investment cost index
        PU(R)                   ! ELES supernumerary consumption price index 

        PA_C(E,R)               ! Energy price gross of carbon tax       

        PENG(R)                 ! Energy input price index -- government demand
        PENC(C,R)$ENC0(C,R)     ! Energy input price index -- consumption
        PENI(R)$ENI0(R)         ! Energy input price index -- investment

        POIL(R)                 ! Domestic price index -- oil
        PGAS(R)                 ! Domestic price index -- gas

        PCARB(R)$CARBLIM(R)     ! Regional CO2 emission permit price
        
$CONSUMERS:
        RA(R)                   ! Nominal regional income

$AUXILIARY:
        SFF(G,R)$ETAF(R,G)      ! Fixed factor supply index

*       Domestic (new vintage) production:

$PROD:D(G,R)  s:0  a:ESUB(G,"L_KEF")
        O:PD(G,R)$(NOT X(G))    Q:XP0(R,G)      A:RA(R) T:TD(R,G)   
        O:PWOIL$OIL(G)          Q:XP0(R,G)      A:RA(R) T:TD(R,G)
        O:PWGAS$GAS(G)          Q:XP0(R,G)      A:RA(R) T:TD(R,G)
        I:PA(NE,R)              Q:(XDP0(R,NE,G)+XMP0(R,NE,G))
        I:PL(R)                 Q:LABD(R,G)     a:
        I:PKE(G,R)              Q:KE0(G,R)      a:

*       Capital-energy aggregate for new vintage production:

$PROD:KE(G,R)  s:ESUB(G,"E_KF")  a:ESUB(G,"K_F")
        O:PKE(G,R)      Q:KE0(G,R)
        I:PEN(G,R)      Q:ENE(G,R)
        I:PK(R)         Q:KAPD0(R,G)     a:
        I:PF(G,R)       Q:FFACTD0(R,G)   a:

*       Energy aggregate for new vintage production:

$PROD:EN(G,R) s:ESUB(G,"E")  
        O:PEN(G,R)      Q:EN0(G,R)
        I:PA_C(E,R)     Q:(XDP0(R,E,G)+XMP0(R,E,G))
    
$REPORT:
        V:DL(G,R)$(VINTG(G,R)+PCLAY(G,R))       I:PL(R)         PROD:D(G,R)    
        V:DK(G,R)$(VINTG(G,R)+PCLAY(G,R))       I:PK(R)         PROD:KE(G,R)
        V:DF(G,R)$(VINTG(G,R)+PCLAY(G,R))       I:PF(G,R)       PROD:KE(G,R)
        V:DE(E,G,R)$(VINTG(G,R)+PCLAY(G,R))     I:PA_C(E,R)     PROD:EN(G,R)   

*       Extant production in the putty-clay model:

$PROD:DX(G,R)$PCLAY(G,R)  s:0  
        O:PD(G,R)          Q:1      A:RA(R) T:TD(R,G)   
        I:PA(NE,R)         Q:((XDP0(R,NE,G)+XMP0(R,NE,G))/XP0(R,G))
        I:PL(R)            Q:X_DL(R,G)     
        I:PKX(G,R)         Q:X_DK(R,G)     
        I:PF(G,R)          Q:X_DF(R,G)   
        I:PA_C(E,R)        Q:X_DE(R,E,G)

*       Vintaged production:

$PROD:DV(G,V,R)$V_K(G,V,R)  s:0  
        O:PD(G,R)          Q:1      A:RA(R) T:TD(R,G)   
        I:PA(NE,R)         Q:((XDP0(R,NE,G)+XMP0(R,NE,G))/XP0(R,G))
        I:PL(R)            Q:V_DL(R,G,V)
        I:PKV(G,V,R)       Q:V_DK(R,G,V)
        I:PF(G,R)          Q:V_DF(R,G,V)
        I:PA_C(E,R)        Q:V_DE(R,E,G,V)

*       Armington aggregation for differentiated goods:

$PROD:A(G,R)$(NOT X(G))  s:ESUB(G,"DM")  a:ESUB(G,"MM")
        O:PA(G,R)       Q:A0(R,G)               A:RA(R) T:TA(R,G)
        I:PD(G,R)       Q:(XP0(R,G)-ES0(R,G))
        I:PD(G,RR)      Q:WTFLOW0(R,RR,G)  a:

*       Government demand:

$PROD:GOVT(R)  s:ESUBG  
        O:PG(R)         Q:(G0(R)-TRG0(R))
        I:PK(R)         Q:KAPDG0(R)
        I:PL(R)         Q:LABDG0(R)    
        I:PA(NE,R)      Q:(XDG0(R,NE)+XMG0(R,NE))
        I:PENG(R)       Q:ENGE(R)

*       Investment demand:

$PROD:INV(R)  s:0
        O:PINV(R)       Q:INV0(R)
        I:PA(NE,R)      Q:(XDI0(R,NE)+XMI0(R,NE))
        I:PENI(R)       Q:ENIE(R)

*       Consumer demand:

$PROD:Z(C,R)  s:0
        O:PC(C,R)       Q:CONS0(R,C)
        I:PA(NE,R)      Q:(XDC0(R,NE,C)+XMC0(R,NE,C))
        I:PENC(C,R)     Q:ENCE(C,R)

*       LES demand above subsistence:

$PROD:W(R)  s:1
        O:PU(R)         Q:C0(R)
        I:PC(C,R)       Q:CONS0(R,C)

*       Regional consumption of oil and gas: 

$PROD:OILC(R)
        O:POIL(R)       Q:A0(R,"OIL")           A:RA(R) T:TA(R,"OIL")
        I:PWOIL         Q:(XP0(R,"OIL")-ES0(R,"OIL")+XM0(R,"OIL"))

$PROD:GASC(R)
        O:PGAS(R)       Q:A0(R,"GAS")           A:RA(R) T:TA(R,"GAS")
        I:PWGAS         Q:(XP0(R,"GAS")-ES0(R,"GAS")+XM0(R,"GAS")) 

*       Energy inputs to consumption demand, government demand and investment:

$PROD:ENC(C,R)$ENC0(C,R)  s:ESUB("CONS","E")   
        O:PENC(C,R)     Q:ENC0(C,R)
        I:PA_C(E,R)     Q:(XDC0(R,E,C)+XMC0(R,E,C)) 

$PROD:ENG(R)    s:ESUB("GOVT","E")   
        O:PENG(R)       Q:ENG0(R)
        I:PA_C(E,R)     Q:(XDG0(R,E)+XMG0(R,E))

$PROD:ENI(R)$ENI0(R)    s:ESUB("INV","E")
        O:PENI(R)       Q:ENI0(R)
        I:PA_C(E,R)     Q:(XDI0(R,E)+XMI0(R,E))

*       Apply carbon emission permit for energy use:

$PROD:ED(E,R)$(NOT X(E))  s:0
        O:PA_C(E,R)             Q:EUSE0(E,R)
        I:PA(E,R)               Q:EUSE0(E,R)
        I:PCARB(R)$CARBLIM(R)   Q:(CJ(E,R)*TJ_85D(R,E)*CO2perTJ(E)*EUSE0(E,R))

$PROD:ED(E,R)$OIL(E)    s:0
        O:PA_C("OIL",R)         Q:EUSE0("OIL",R)
        I:POIL(R)               Q:EUSE0("OIL",R)
        I:PCARB(R)$CARBLIM(R)   Q:(CJ(E,R)*TJ_85D(R,E)*CO2perTJ(E)*EUSE0(E,R))

$PROD:ED(E,R)$GAS(E)    s:0
        O:PA_C("GAS",R)         Q:EUSE0("GAS",R)
        I:PGAS(R)               Q:EUSE0("GAS",R)
        I:PCARB(R)$CARBLIM(R)   Q:(CJ(E,R)*TJ_85D(R,E)*CO2perTJ(E)*EUSE0(E,R))

*       Backstop energy supply:

$PROD:EB(BT,R)$INUSE(BT,R)   s:0
        O:PD(G,R)               Q:BSOUT(BT,G)
        I:PA(G,R)               Q:BSINP(BT,G)
        I:PL(R)                 Q:(BSINP(BT,"L")*BSADJ(R,"L"))
        I:PK(R)                 Q:(BSINP(BT,"K")*BSADJ(R,"K"))

*       Income accounting for final demand:

$DEMAND:RA(R) 

*       Final demand for goods:

        D:PU(R)         Q:C0(R)
      
*       Subsistence demands for ELES model:

*        E:PC(C,R)       Q:(-POPINDEX(R)*SC.L(R,C))

*       New vintage capital stock:

        E:PK(R)         Q:KAPITAL(R)

*       Extant capital stock:

        E:PKX(G,R)      Q:X_K(G,R)

*       Vintage capital stock:

        E:PKV(G,V,R)      Q:V_K(G,V,R)

*       Labor supply:

        E:PL(R)         Q:LABOR(R)     

*       Fixed factor endowmenets for goods except oil and gas:

        E:PF(G,R)       Q:FFACT(G,R)    R:SFF(G,R)$ETAF(R,G)

*       Foreign saving:

        E:PU("USA")     Q:SAVF(R)

*       Carbon emission permits:

        E:PCARB(R)      Q:CARBLIM(R)

*       Demand for public output:

        E:PG(R)         Q:(POPINDEX(R)*(-G0(R)+TRG0(R)))

*       Exogenous component of investment demeand (adjustment factor):

        E:PINV(R)       Q:(-XINV(R)-SAVH(R))

*       Demand for stocks (adjustment factor):

        E:PA(G,R)$(NOT X(G))    Q:-STOCK(G,R)
        E:POIL(R)               Q:-STOCK("OIL",R)   
        E:PGAS(R)               Q:-STOCK("GAS",R)

*       "FIXED FACTOR" SUPPLY EQUATION:

$CONSTRAINT:SFF(G,R)$ETAF(R,G)

*       We calibrate   PFBAR(G,R) = PF.L(G,R)/PU.L(R) from the previous period.

        (   SFF(G,R) * PU(R)**ETAF(R,G) 
          - (PF(G,R)/PFBAR(G,R))**ETAF(R,G)     )$(ETAF(R,G) LT +INF) +

*       For one sector (GAS production in EEX) the price of the fixed
*       factor is fixed:

        (       PF(G,R) - PU(R)                 )$(ETAF(R,G) EQ +INF) =E= 0;

$OFFTEXT
$SYSINCLUDE mpsgeset EPPA 

*       Omit fixed factor supplies where not used:

ETAF(R,G)$(FFACT(G,R) EQ 0) = 0;

*       Default initial value for auxiliary variables is zero!

SFF.L(G,R) = 1;

*       CHECK THE CALIBRATION:

* [testing repository: commented out, a check of the benchmark or a solution]
* EPPA.ITERLIM = 0;
* $INCLUDE EPPA.GEN
* SOLVE EPPA USING MCP;
* EPPA.ITERLIM = 8000; 

*=====================================================================
*       Set variables which are not part of the equilibrium to
*       zero to avoid extraneous reporting:

A.L(G,R)$X(G) = 0;
PD.L(G,R)$X(G) = 0;
PA.L(G,R)$X(G) = 0;
ENI.L(R)$(NOT ENI0(R)) = 0;
PENI.L(R)$(NOT ENI0(R)) = 0;
PENC.L(C,R)$(NOT ENC0(C,R)) = 0;
PF.L(G,R)$(NOT FFACTD0(R,G)) = 0;


* --- testing repository: second stage (solve.gms; MCPLIB restarts from the first stage's save file)
*==file solve.gms  --- GAMS source code 

$ontext
===============================================================================
       The EPPA (Emission Projection and Policy Analysis) Model

     MIT Joint Program on the Science and Policy of Global Change

Zili Yang, Richard Eckaus, A. Denny Ellerman, Henry Jacoby, Thomas Rutherford

               Originally based on the OECD Green Model

                    Current Version: August, 1995

 This file (SOLVE.GMS) contains GAMS source code which: 

        (i)   Specifies some standard model assumptions (HORIZON, etc.)
        (ii)  Loops over periods in the model horizon to compute a
	      sequence of equilibria.
        (iii) Updates dynamic parameters between each solution.
	(iv)  Dumps all solution values into the SOL.

This file must be invoke from a a case file.  A scenario file can
have as few as one lines, as illustrated by bau.cas:

To run this file, you enter:

	solve bau 

===============================================================================
$offtext

* =============================================================================
*       Default assumptions on population and productivity growth:

* --- begin growth.gms (folded in from the MCPLIB file)
*==file solve.gms  --- GAMS source code 

$ontext
===============================================================================
       The EPPA (Emission Projection and Policy Analysis) Model

     MIT Joint Program on the Science and Policy of Global Change

Zili Yang, Richard Eckaus, A. Denny Ellerman, Henry Jacoby, Thomas Rutherford

               Originally based on the OECD Green Model

                    Current Version: August, 1995

 This file (GROWTH.GMS) contains standard growth assumptions.

===============================================================================
$offtext


TABLE POPULATION(R,*)  Population in base year and at t=infinity (millions)

           BASE    ULTIMATE
USA         239         294
JPN         121         125
EEC         322         354
OOE         118         136
EEX         655        3079
CHN        1040        1685
FSU         278         368
IND         751        1950
EET         118         151
DAE         174         340
BRA         136         304
ROW         869        5649

TABLE RATES(R,*) Base year growth and savings rates (%)

            POP         PRD        AEEI      SAVING
USA         0.9         2.0        0.75        13.4
JPN         0.5         3.9        0.75        29.6
EEC         0.3         2.4        0.75        27.3
OOE         1.5         1.1        0.75        28.6
EEX         2.5         1.3        0.75        34.6
CHN         1.6         4.8        0.75        30.4
FSU         0.8         3.9        0.075       52.7
IND         2.1         3.4        0.75        16.9
EET         0.4         2.3        0.75        35.1
DAE         1.6         4.2        0.75        31.0
BRA         2.0         2.9        0.75        15.4
ROW         2.7         1.1        0.75        16.8

ABORT$(SMIN(R, RATES(R,"PRD")) LE 1.0) 
" Error: initial productivity growth is <= 1 -- cannot calibrate function";

PARAMETER
         POP0(R)        Base year population
         POPGR0(R)      Base year population growth rate (%)
         POPINF(R)      Terminal (t=infinity) population

         ALPHA_POP(R)   Population growth parameter alpha
         BETA_POP(R)    Population growth parameter beta

         PRDGR0(R)      Base year productivity growth rate (%)
         PRDGR100(R)    Productivity growth rate after 100 years (%)

         ALPHA_PRD(R)   Productivity growth parameter alpha
         BETA_PRD(R)    Productivity growth parameter beta

         POP(T,R)       Population size index
         PRD(T,R)       Productivity index

         AEEI(T,R)	Autonomous energy efficiency improvement indices
         SAVC(R)        Savings as a share of household income,

	 CLIMIT(R,T)    Carbon emission limits (0 = unconstrained);

*       Calibrate the population and productivity time paths to be
*       consistent with initial and terminal conditions:

POP0(R)   = POPULATION(R,"BASE");
POPGR0(R) = RATES(R,"POP");
POPINF(R) = POPULATION(R,"ULTIMATE");

ALPHA_POP(R) = LOG( POPINF(R) / POP0(R) );
BETA_POP(R)  = 0.01 * POPGR0(R) / ALPHA_POP(R);
POP(T,R)   = EXP( ALPHA_POP(R) * (1 - EXP(-BETA_POP(R)*YRS(T)) ) );


*       Assume all regions have 1% productivity growth rates after
*       100 years:

PRDGR100(R) = 1;
PRDGR0(R)   = RATES(R,"PRD");
BETA_PRD(R)  = LOG( PRDGR0(R) / PRDGR100(R) ) / 100;
ALPHA_PRD(R) = (0.01 * PRDGR0(R) / BETA_PRD(R))$BETA_PRD(R);
PRD(T,R)   = EXP( ALPHA_PRD(R) * (1 - EXP(-BETA_PRD(R)*YRS(T)) ) );

AEEI(T,R)  = EXP(-0.01*RATES(R,"AEEI")*YRS(T));
SAVC(R)    = 0.01 * RATES(R,"SAVING");
CLIMIT(R,T) = 0;


*	The flexible share of capital increases over the model
*	horizon:

PARAMETER
	THETA(T)	Share of new vintage which is frozen each period;

SCALAR
	THETA0		Base year share of new vintage which is frozen /0.75/;

*	Assume that after 40 years, we move to putty-putty:

THETA(T)   = MAX( THETA0 * (1 - YRS(T)/40), 0);
* --- end growth.gms

* =============================================================================
*       Read the case file:

* --- testing repository: the case file eppa.cas that the MCPLIB run script writes
*==file bau.cas --- GAMS Source Code

$STITLE  Putty-putty model --- BAU scenario

*       Default population and growth assumptions --- no changes in any values.
file sol /bau.sol/;

* =============================================================================
*       Declare the model horizon:

SCALAR  HORIZON Date of the final period  /2020/;

ABORT$(SMIN(T, ABS(YEAR(T)-HORIZON)) NE 0) " HORIZON is not a model year!";

* =============================================================================
*       Declare some parameters which will be used for the run-time log:

SCALAR  N2SOLVE  Number of solutions remaining to be calculated
        CPUTIME  Total CPU time elapsed,
	CPUSOLVE CPU time spent in the solver /0/;

        N2SOLVE = 1 + (HORIZON-BYEAR)/5;
* =============================================================================
*       Declare parameters for updating and reporting:

SET XCOL /P_TILDA, OMEGA,DRATE,EXTRATE,GCOEF,SFF/;

PARAMETER 
        NEWCAP(R)       Amount of newly-formed capital, 
        GDP(R)          Value of capital & labor & fixed factor income,
        GDP0(R)         Benchmark GDP,
        XLOG(X,*)       Log report of exhaustible resource time path;

GDP0(R) = SUM(G,KAPD0(R,G))+KAPDG0(R) + L0(R) + SUM(G, FFACTD0(R,G));

*=====================================================================
*       Define and initial parameters for the exhaustible resource submodel:

SCALAR  P_HI            Upper bound on price path /1/,
        P_LO            Lower bound on price path /1/,
        P_REF           Reference price path /1/,
        P_TILDA         Current period relative price
        D_REF           Reference depletion rate
        D_LO            Lower bound on depletion rate
        D_HI            Upper bound on depletion rate
        OMEGA           Elasticity of depletion rate wrt PTILDA
        DRATE           Realized depletion rate
        GCOEF           Parameter G in reserve update equation;
        
PARAMETER
        P_LAST(X,R)             Previous period energy price
        RESERVE(R,X)            Reserve profile
        RESERVE_P(R,X)          Potential reserve profile
        YTFR(R,X)               Yet to find reserves
        SFFLAST(X,R)            Previous period supply of fixed factor;

P_LAST(X,R) = 1;
RESERVE(R,X)    = FFACTD0(R,X)/EXTRATE(R,X);
RESERVE_P(R,X)  = FFACTD0(R,X)/EXTRATE(R,X);
YTFR(R,X)$RES0YTF(R,X) = RESERVE_P(R,X) * RES0YTF(R,X);
SFFLAST(X,R) = 1;
* ============================================================================
*       Open the console for communicating the current status  and
*       initialize the clock:

FILE CON;

* =============================================================================
*       Declare the temporary array for transfering the solution, 
*       set up the file which will receive the solution output, and 
*       do a first pass through gams2txt so that we get everything
*       declared before entering the loop:

PARAMETER SOLUTION   Temporary vector used for writing the solution file;
PUT SOL '$OFFLISTING'/; 
PUTCLOSE SOL; 
SOL.AP = 1; 
SOLUTION("Y","xxx","xxx","xxx",T) = 0;

*=====================================================================
*       Adjust new vintage capital stock and readjust activity
*       levels to retain a calibrated benchmark:

ABORT$(SMIN(R, KAPITAL(R)) LT 0) " Error - negative capital stock.", KAPITAL;

*=====================================================================
*       Set variables which are not part of the equilibrium to
*       zero to avoid extraneous reporting:

DF.L(G,R)$(NOT (PCLAY(G,R)+VINTG(G,R))) = 0;
DE.L(E,G,R)$(NOT (PCLAY(G,R)+VINTG(G,R))) = 0;
DL.L(G,R)$(NOT (PCLAY(G,R)+VINTG(G,R))) = 0;
DK.L(G,R)$(NOT (PCLAY(G,R)+VINTG(G,R))) = 0;
DX.L(G,R)$(NOT PCLAY(G,R)) = 0;
PKX.L(G,R)$(NOT PCLAY(G,R)) = 0;
DV.L( G,V,R)$(NOT VINTG(G,R)) = 0;
PKV.L(G,V,R)$(NOT VINTG(G,R)) = 0;
* ============================================================================
*	Declare some parameters used for a graphical report of
*	model progress:

SET	ENERGY_REP / POIL, PGAS, SUP_OIL, SUP_GAS/

ALIAS (T,TP);
PARAMETER
	 G_CONSUM(T,R) Consumption levels   (relative to potential)
	    G_GDP(T,R) Factor income levels (relative to potential)
           G_SAVE(T,R) Savings levels       (relative to potential)
G_ENERGY(T,ENERGY_REP) Energy price and supply indices
	  G_WAGES(T,R) Real wages rates       (relative to potential)
       G_WAGERENT(T,R) Wage-rental ratio    (relative to benchmark)
       G_TRMOFTRD(T,R) Terms of trade       (relative to USA)
         G_OILCON(T,R) Oil consumption      (relative to potential)
	 G_GASCON(T,R) Gas consumption      (relative to potential);

* ============================================================================
*       Begin the loop over all time periods:

LOOP(T$(YEAR(T) LE HORIZON),

* ============================================================================
*       Activate backstop technology which is introduced in this period:
  
        INUSE(BT,R)$INTRO(BT,R,T) = YES;

* ============================================================================
*       Install carbon emission limits for this period if they are
*       present (need to work on this):

        CARBLIM(R) = CLIMIT(R,T);

* ============================================================================
*       Set the population index:

        POPINDEX(R) = POP(T,R);

* ============================================================================
*       Update labor endowment:

        LABOR(R)   = L0(R) * POP(T,R) * PRD(T,R);

* ============================================================================
*       Phase out exogenous investment, stock building and capital
*       flows over a 20 year period:
  
        IF (YRS(T) LE 20,
          XINV(R)    = (INV0(R)-SAVH0(R))       * (1-YRS(T)/20);
          STOCK(I,R) = (XDST0(R,I)+XMST0(R,I))  * (1-YRS(T)/20);
          SAVF(R)    = SAVF0(R)                 * (1-YRS(T)/20);
        );

* ============================================================================
*       Update energy efficiency units (AEEI):

        ENGE(R)                 = ENG0(R)   * AEEI(T,R);
        ENCE(C,R)               = ENC0(C,R) * AEEI(T,R);
        ENIE(R)                 = ENI0(R)   * AEEI(T,R);
        ENE(I,R)$(NOT E(I))     = EN0(I,R)  * AEEI(T,R);

* ============================================================================
*       Dump the current control parameters prior to solving:

* $LIBINCLUDE PRMDUMP KAPITAL R
* $LIBINCLUDE PRMDUMP X_K G R
* $LIBINCLUDE PRMDUMP FFACT X R
* $LIBINCLUDE PRMDUMP RESERVE R X
* $LIBINCLUDE PRMDUMP RESERVE_P R X
* $LIBINCLUDE PRMDUMP YTFR R X

* ============================================================================
*	Savings is determined prior to the period in which it applies:

	G_SAVE(T,R)   = SAVH(R) / (SAVH0(R)*POP(T,R)*PRD(T,R));

* ============================================================================
*       Generate and solve the current period model. The next two statements
*	tell PATH to use option file PATH.OPT and take 10 megabytes of 
*	memory:

* [testing repository: commented out, a solver limit]
* 	EPPA.WORKSPACE = 10;
$INCLUDE EPPA.GEN
        SOLVE EPPA USING MCP;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

        N2SOLVE = N2SOLVE - 1;

* ============================================================================
*       Write out a log to keep the operator informed of progress:
        
	CPUSOLVE = CPUSOLVE + EPPA.RESUSD ;
        CPUTIME = CPUSOLVE + TIMEEXEC;
        PUT CON;  
        PUT / 'Year: ',YEAR(T):4:0,' (',HORIZON:4:0,')  ',
                (CPUTIME/60):5:1,' min. elapsed, roughly ',
                (N2SOLVE*EPPA.RESUSD/60):5:1,' min. to completion.';
        PUTCLOSE CON;
 
* ============================================================================
*	In the vintaged model, we omit activities when the capital
*	stock vanishes.  We therefore need to set activity levels
*	and prices for vintages which are not in the model to zero:

	DV.L( G,V,R)$(NOT V_K(G,V,R)) = 0;
	PKV.L(G,V,R)$(NOT V_K(G,V,R)) = 0;

* ============================================================================
*       Compute GDP and household saving:
  
        SFF.L(G,R)$(NOT ETAF(R,G)) = 1;
        GDP(R) = ( PK.L(R)*KAPITAL(R) 
                   + SUM(G$PCLAY(G,R),     PKX.L(G,R)   * X_K(G,R)) 
                   + SUM((G,V)$VINTG(G,R), PKV.L(G,V,R) * V_K(G,V,R)) 
                   + PL.L(R)*LABOR(R) 
                   + SUM(G, PF.L(G,R)*FFACT(G,R)*SFF.L(G,R)) ) / PL.L("USA");
        SAVH(R) = (PK.L(R)/PL.L(R)) * SAVC(R) * GDP(R);

* ============================================================================
*       Capital stocks are measured in units of benchmark rental value
*       We use the benchmark rate of return to convert investment into
*       units of new capital. New capital consists of total investment, 
*       plus stock plus foreign capital flows:

        NEWCAP(R)   = 
          (SAVH(R) + SAVG0(R)) *  ROR(R) * (1 - SRVSHR(R)) / DEPR(R) 
          + ( SUM(G$(NOT X(G)), PA.L(G,R) * STOCK(G,R))
                + PGAS.L(R) * STOCK("GAS",R) 
                + POIL.L(R) * STOCK("OIL",R) 
            ) / PINV.L(R)
          + SAVF(R) * PU.L("USA") / PINV.L(R);

* ============================================================================
*       Update capital stocks (Use it or lose it!):

        X_K(G,R)$PCLAY(G,R)
          = SRVSHR(R) * (DX.L(G,R)*X_DK(R,G) + THETA(T) * DK.L(G,R));
        
        V_K(G,V+1,R)$VINTG(G,R) = SRVSHR(R) * DV.L(G,V,R) * V_DK(R,G,V);

        V_K(G,V5,R)$VINTG(G,R)  = SRVSHR(R) * THETA(T) * DK.L(G,R);

        KAPITAL(R) = NEWCAP(R) + SRVSHR(R) * 
          (KAPITAL(R) - SUM(G$(VINTG(G,R)+PCLAY(G,R)), THETA(T) * DK.L(G,R)));

* ============================================================================
*       Update coefficients for extant production (exploiting the evaporative
*       decay assumption):

        LOOP((G,R)$PCLAY(G,R),

          X_DE(R,E,G) = (DX.L(G,R) * X_DE(R,E,G) + THETA(T) * DE.L(E,G,R)) /
                        (DX.L(G,R) + THETA(T) * D.L(G,R)*XP0(R,G));

          X_DF(R,G)   = (DX.L(G,R) * X_DF(R,G) + THETA(T) * DF.L(G,R)) /
                        (DX.L(G,R) + THETA(T) * D.L(G,R)*XP0(R,G));

          X_DK(R,G)   = (DX.L(G,R) * X_DK(R,G) + THETA(T) * DK.L(G,R)) / 
                        (DX.L(G,R) + THETA(T) * D.L(G,R)*XP0(R,G));

          X_DL(R,G)   = (DX.L(G,R) * X_DL(R,G) + THETA(T) * DL.L(G,R)) /
                        (DX.L(G,R) + THETA(T) * D.L(G,R)*XP0(R,G));
        );

*       Update the coefficients for vintaged capital:

        LOOP((G,R)$VINTG(G,R),

*       Vintage V+1 inherits the coefficients from vintage V:

          LOOP(V,
            V_DE(R,E,G,V+1) = V_DE(R,E,G,V);
            V_DF(R,G,V+1)   = V_DF(R,G,V);
            V_DK(R,G,V+1)   = V_DK(R,G,V);
            V_DL(R,G,V+1)   = V_DL(R,G,V);
          );

*       Vintage V5 inherits the latest new-vintage coefficients:

          V_DE(R,E,G,V5)    = DE.L(E,G,R) / (D.L(G,R)*XP0(R,G));
          V_DF(R,G,V5)      = DF.L(G,R)   / (D.L(G,R)*XP0(R,G));
          V_DK(R,G,V5)      = DK.L(G,R)   / (D.L(G,R)*XP0(R,G));
          V_DL(R,G,V5)      = DL.L(G,R)   / (D.L(G,R)*XP0(R,G));
        );

* ============================================================================
*       Update reference factor prices:

        PFBAR(G,R)$FFACTD0(R,G) = PF.L(G,R) / PU.L(R);

* ============================================================================
*       Update exhaustible resources and reserves:


*       Update reference price profile for determining the EEX depletion:

        P_HI  = P_HI  * 1.0559;
        P_LO  = P_LO  * 1.0000;
        P_REF = P_REF * 1.0359;
        LOOP((X,R)$(ETAF(R,X) LT +INF),

          P_TILDA = ((POIL.L(R)/PU.L(R)) / P_LAST(X,R))$(OIL(X)) +
                    ((PD.L(X,R)/PU.L(R)) / P_LAST(X,R))$(NOT OIL(X));

          D_REF   = CONVRATE(R,X,"REF");
          D_LO    = CONVRATE(R,X,"LOW");
          D_HI    = CONVRATE(R,X,"HIGH");

*       Determine the depletion rate - price responsive, but
*       subject to upper and lower bounds:

          IF (P_TILDA GT P_REF,
            OMEGA = LOG(D_HI/D_REF) / LOG(P_HI/P_REF);
            DRATE = MIN(D_REF * (P_TILDA/P_REF)**OMEGA, D_HI);
          ELSE
            OMEGA = LOG(D_LO/D_REF) / LOG(P_LO/P_REF);
            DRATE = MAX(D_REF * (P_TILDA/P_REF)**OMEGA, D_LO);
          );

*       POTENTIAL RESERVES:

          RESERVE_P(R,X) = (1-EXTRATE(R,X))**5 * RESERVE_P(R,X) 
                + DRATE*YTFR(R,X) 
                  * ((1-EXTRATE(R,X))**5-(1-DRATE)**5)/(DRATE-EXTRATE(R,X));

          XLOG(X,"P_TILDA") = P_TILDA;
          XLOG(X,"OMEGA") = OMEGA;
          XLOG(X,"DRATE") = DRATE;
          XLOG(X,"EXTRATE") = EXTRATE(R,X);

*       Oil production in all regions but OPEC follows the potential
*       reserve profile:

          IF (ETAF(R,X) EQ 0,

*       This logic applies for oil production outside of EEX. This 
*       is the case in which the extraction profile is exogenous.

            RESERVE(R,X) = RESERVE_P(R,X);

          ELSE

*       This logic applies for oil production in EEX and gas production
*       outside of EEX in which cases, current period prices affect the 
*       production-reserve ratio:

*       Gas is price-responsive:

            IF (ABS(SFF.L(X,R)/SFFLAST(X,R)-1) GT 1.0E-4,
              GCOEF = (SFF.L(X,R)/SFFLAST(X,R)-1) /
                        ((SFF.L(X,R)/SFFLAST(X,R))**(1/5)-1);
            ELSE
              GCOEF = 5;
            );

            XLOG(X,"GCOEF") = GCOEF;
            XLOG(X,"SFF") = SFF.L(X,R);

            RESERVE(R,X) = RESERVE(R,X) 
              + (1 - (1-DRATE)**5) * YTFR(R,X) 
              - FFACT(X,R) * SFFLAST(X,R) * GCOEF;

*       Store the lagged value of the supply index for the 
*       fixed factor:

            SFFLAST(X,R) = SFF.L(X,R);
          );

          FFACT(X,R) = EXTRATE(R,X) * RESERVE_P(R,X) + 
                        MAX(RESERVE(R,X)-RESERVE_P(R,X), 0) / 5;

          YTFR(R,X) = (1 - DRATE)**5 * YTFR(R,X);

          IF (OIL(X),
            P_LAST(X,R) = POIL.L(R) / PU.L(R);
          ELSE
            P_LAST(X,R) = PGAS.L(R) / PU.L(R);
          );
        );


*       Set variables which are not part of the equilibrium to
*       zero to avoid extraneous reporting,  the dump out the 
*       solution level values:

        EB.L(BT,R)$(NOT INUSE(BT,R)) = 0;
        PCARB.L(R)$(NOT CARBLIM(R)) = 0;

* ============================================================================
*	Load some graphical parameters for the running log:

	G_CONSUM(T,R) = W.L(R)  / (POP(T,R)*PRD(T,R));
	G_GDP(T,R)    = GDP(R)  / (GDP0(R)*POP(T,R)*PRD(T,R));
	G_ENERGY(T,"POIL") = PWOIL.L / PL.L("USA");
	G_ENERGY(T,"PGAS") = PWGAS.L / PL.L("USA");
	G_ENERGY(T,"SUP_OIL") = SUM(R, ED.L("OIL",R)*EUSE0("OIL",R)) /
				SUM(R, EUSE0("OIL",R)*POP(T,R)*PRD(T,R));
	G_ENERGY(T,"SUP_GAS") = SUM(R, ED.L("GAS",R)*EUSE0("GAS",R)) /
				SUM(R, EUSE0("GAS",R)*POP(T,R)*PRD(T,R));
	G_TRMOFTRD(T,R) = PU.L(R) / PU.L("USA");
	G_WAGES(T,R)  = PL.L(R) / PU.L(R);
	G_WAGERENT(T,R) = PL.L(R) / PK.L(R);
	G_OILCON(T,R)  = ED.L("OIL",R) / (POP(T,R)*PRD(T,R));
	G_GASCON(T,R)  = ED.L("GAS",R) / (POP(T,R)*PRD(T,R));

* ============================================================================
*       Save a bunch of stuff for the report writer:

* $LIBINCLUDE PRMDUMP GDP R
* $LIBINCLUDE PRMDUMP SAVH R
* $LIBINCLUDE PRMDUMP NEWCAP R
* $LIBINCLUDE PRMDUMP XLOG X XCOL
* $BATINCLUDE LVLDUMP D G R
* $BATINCLUDE LVLDUMP DX G R
* $BATINCLUDE LVLDUMP KE G R
* $BATINCLUDE LVLDUMP EN G R
* $BATINCLUDE LVLDUMP A G R
* $BATINCLUDE LVLDUMP Z C R
* $BATINCLUDE LVLDUMP ENC C R
* $BATINCLUDE LVLDUMP ED E R
* $BATINCLUDE LVLDUMP EB BT R
* $BATINCLUDE LVLDUMP PD G R
* $BATINCLUDE LVLDUMP PKE G R
* $BATINCLUDE LVLDUMP PEN G R
* $BATINCLUDE LVLDUMP PA G R
* $BATINCLUDE LVLDUMP PF G R
* $BATINCLUDE LVLDUMP PA_C E R
* $BATINCLUDE LVLDUMP PENC C R
* $BATINCLUDE LVLDUMP PC C R
* $BATINCLUDE LVLDUMP GOVT R
* $BATINCLUDE LVLDUMP INV R
* $BATINCLUDE LVLDUMP W R
* $BATINCLUDE LVLDUMP OILC R
* $BATINCLUDE LVLDUMP GASC R
* $BATINCLUDE LVLDUMP ENG R
* $BATINCLUDE LVLDUMP PL R
* $BATINCLUDE LVLDUMP PK R
* $BATINCLUDE LVLDUMP PKX G R
* $BATINCLUDE LVLDUMP PG R
* $BATINCLUDE LVLDUMP PINV R
* $BATINCLUDE LVLDUMP PU R
* $BATINCLUDE LVLDUMP PENG R
* $BATINCLUDE LVLDUMP POIL R
* $BATINCLUDE LVLDUMP PGAS R
* $BATINCLUDE LVLDUMP ENI R
* $BATINCLUDE LVLDUMP PENI R
* $BATINCLUDE LVLDUMP PCARB R
* $BATINCLUDE LVLDUMP DL G R
* $BATINCLUDE LVLDUMP DK G R
* $BATINCLUDE LVLDUMP DV G V R
* $BATINCLUDE LVLDUMP PKV G V R
* $BATINCLUDE LVLDUMP DE E G R

);
