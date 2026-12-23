*! title: Model M1_4AS: Closed 2x2 economy with labor-leisure (alt. formulation)
*! source: MCPLIB, markusen/m1_4as
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of markusen/m1_4as.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: James R. Markusen's MPSGE teaching models (General-Equilibrium Modeling using GAMS and MPSGE: Some Basics), as in MCPLIB.
* The benchmark check (a solve with iterlim = 0) is commented out.
* Solver limits and option files are commented out.
$TITLE Model M1_4AS: Closed 2x2 economy with labor-leisure (alt. formulation) 
$ontext

November, 1995 (revised)


Activity T transforms leisure into labor supply:

                  Production Sectors               Consumers
   Markets   |    A       B        W       T  |       CONS
   ---------------------------------------------------------
        PX   |   80      20     -100          |
        PY   |   20      80     -100          |
        PW   |                   300          |       -300
        PLS  |  -40     -60              100  |        
        PL   |                  -100    -100  |        200
        PK   |  -60     -40                   |        100
   ---------------------------------------------------------

$offtext

*       GAMS parameters which we will use in model specification:

SCALAR  TX      Ad-valorem tax rate for X sector inputs /0/;

$ONTEXT
$MODEL:M1_4AS

$SECTORS:
        X       ! Activity level for sector X
        Y       ! Activity level for sector Y
        T       ! Labor supply  
        W       ! Activity level for sector W (Hicksian welfare index)

$COMMODITIES:
        PX      ! Price index for commodity X
        PY      ! Price index for commodity Y
        PL      ! Price index for leisure
        PLS     ! Price index for labor supply (factor L input)
        PK      ! Price index for primary factor K
        PW      ! Price index for welfare (expenditure function)

$CONSUMERS:
        CONS    ! Income level for consumer CONS

$PROD:X s:1
        O:PX  Q:100
        I:PLS Q:40 A:CONS T:TX
        I:PK  Q:60 A:CONS T:TX

$PROD:Y s:1
        O:PY  Q:100
        I:PLS Q:60
        I:PK  Q:40

$PROD:T
        O:PLS Q:100
        I:PL  Q:100

$PROD:W s:0.5  cons:1
        O:PW   Q:300
        I:PX   Q:100  cons:
        I:PY   Q:100  cons:
        I:PL   Q:100

$DEMAND:CONS
        D:PW   Q:300
        E:PL   Q:200
        E:PK   Q:100

$OFFTEXT
$SYSINCLUDE mpsgeset M1_4AS

*       Replicate the benchmark:

* [testing repository: commented out, a check of the benchmark or a solution]
*         M1_4AS.ITERLIM = 0;
* $INCLUDE M1_4AS.GEN
*         SOLVE M1_4AS USING MCP;
*         M1_4AS.ITERLIM = 2000;

*       Solve a counter-factual:

        TX=1;
$INCLUDE M1_4AS.GEN
        SOLVE M1_4AS USING MCP;

