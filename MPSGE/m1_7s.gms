*! title: Model M1_7S: Closed 2x2 Economy with an Unprofitable Activity
*! source: MCPLIB, markusen/m1_7s
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of markusen/m1_7s.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: James R. Markusen's MPSGE teaching models (General-Equilibrium Modeling using GAMS and MPSGE: Some Basics), as in MCPLIB.
* The MCPLIB file misspells USING as USINCP in its solve statements, so it did not compile;
* corrected.
* The benchmark check (a solve with iterlim = 0) is commented out.
* Solver limits and option files are commented out.
$TITLE  Model M1_7S: Closed 2x2 Economy with an Unprofitable Activity
$ontext

November, 1995 (revised)

                  Production Sectors          Consumers
   Markets   |    X       Y        W    |       CONS
   ------------------------------------------------------
        PX   |  100             -100    |
        PY   |          100     -100    |
        PW   |                   200    |       -200
        PL   |  -40     -60             |        100
        PK   |  -60     -40             |        100
   ------------------------------------------------------

Activity Z is unprofitable at initial equilibrium prices.  It is
therefore not operated, and we cannot infer its technical properties
from the benchmark social accounting data.  

In situations like this, we must use other information such as
engineering cost estimates to specify the unobserved technology.
Here, we will assume that Z is very similar to sector X but roughly
10% less efficient.  (Can you guess how this will affect the excess
burden of a tax on sector X?)

$offtext

*       Declare GAMS parameters which we will use in model:

SCALAR  TX      Ad-valorem tax rate for X sector inputs /0/;

$ONTEXT

$MODEL:M1_7S

$SECTORS:
        X       ! Activity level for sector X
        Y       ! Activity level for sector Y
        W       ! Activity level for sector W (Hicksian welfare index)
        Z       ! Alternative activity for producing X.

$COMMODITIES:
        PX      ! Price index for commodity X
        PY      ! Price index for commodity Y
        PL      ! Price index for primary factor L
        PK      ! Price index for primary factor K
        PW      ! Price index for welfare (expenditure function)

$CONSUMERS:
        CONS    ! Income level for consumer CONS

$PROD:X s:1
        O:PX   Q:100
        I:PL   Q: 40  A:CONS T:TX
        I:PK   Q: 60  A:CONS T:TX

$PROD:Y s:1
        O:PY  Q:100
        I:PL   Q:60
        I:PK   Q:40

*       Note that at the benchmark (when all prices equal unity), the
*       cost of Z inputs equals 1.1 and the value of outputs equals 1.0.
*       An economic equilibrium prevails provided that this sector is
*       idle:

$PROD:Z s:1
        O:PX    Q: 1.00
        I:PL    Q: 0.44
        I:PK    Q: 0.66

$PROD:W s:1
        O:PW    Q:200
        I:PX    Q:100
        I:PY    Q:100

$DEMAND:CONS
        D:PW    Q:200
        E:PL    Q:100
        E:PK    Q:100

$OFFTEXT
$SYSINCLUDE mpsgeset M1_7S

*       Check the benchmark calibration --- after setting the activity
*       level for Z equal to 0:

        Z.L = 0;

* [testing repository: commented out, a check of the benchmark or a solution]
*         M1_7S.ITERLIM = 0;
* $INCLUDE M1_7S.GEN
*         SOLVE M1_7S USING MCP;
*         M1_7S.ITERLIM = 2000;


*       Lets levy a high tax on sector X and see what happens:

        TX = 1.00;
$INCLUDE M1_7S.GEN
        SOLVE M1_7S USING MCP;
