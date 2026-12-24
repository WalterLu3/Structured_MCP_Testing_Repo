*! title: Model M1_6S: Closed 2x2 Economy with Two Consumers
*! source: MCPLIB, markusen/m1_6s
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of markusen/m1_6s.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: James R. Markusen's MPSGE teaching models (General-Equilibrium Modeling using GAMS and MPSGE: Some Basics), as in MCPLIB.
* The benchmark check (a solve with iterlim = 0) is commented out.
* Solver limits and option files are commented out.
$TITLE  Model M1_6S: Closed 2x2 Economy with Two Consumers
$ontext

November, 1995 (revised)


Two consumers in a closed economy.

                  Production Sectors               Consumers
   Markets   |    X       Y      WA      WB  |     A      B
   ----------------------------------------------------------
        PX   |  100             -25     -75  |
        PY   |          100     -75     -25  |
        PWA  |                  100          |  -100    
        PWB  |                          100  |          -100
        PL   |  -40     -60                  |    90      10
        PK   |  -60     -40                  |    10      90
   ----------------------------------------------------------

$offtext

*       Declare GAMS parameters which we will use in model:

SCALAR  TX      Ad-valorem tax rate for X sector inputs /0/;

$ONTEXT

$MODEL:M1_6S

$SECTORS:
        X       ! Activity level for sector X
        Y       ! Activity level for sector Y
        WA      ! Welfare index for consumer A
        WB      ! Welfare index for consumer B

$COMMODITIES:
        PX      ! Price index for commodity X
        PY      ! Price index for commodity Y
        PL      ! Price index for primary factor L
        PK      ! Price index for primary factor K
        PWA     ! Price index for consumer A welfare (expenditure function)
        PWB     ! Price index for consumer B welfare (expenditure function)

$CONSUMERS:
        CONSA   ! Income level for consumer A
        CONSB   ! Income level for consumer B

*       More than one tax may be levied on a single transaction with
*       revenues acruing to different agents.  As specified here, the
*       ad-valorem tax rate on inputs to sector X equals 2*TX.  Half
*       of the tax revenue acrues to A and half to B.

$PROD:X s:1
        O:PX    Q:100
        I:PL    Q: 40 A:CONSA T:TX A:CONSB T:TX
        I:PK    Q: 60 A:CONSA T:TX A:CONSB T:TX

$PROD:Y s:1
        O:PY    Q:100
        I:PL    Q: 60
        I:PK    Q: 40

$PROD:WA s:1
        O:PWA   Q:100
        I:PX    Q:25
        I:PY    Q:75

$PROD:WB s:1
        O:PWB   Q:100
        I:PX    Q:75
        I:PY    Q:25

$DEMAND:CONSA
        D:PWA   Q:100
        E:PL    Q: 90
        E:PK    Q: 10

$DEMAND:CONSB
        D:PWB   Q:100
        E:PL    Q: 10
        E:PK    Q: 90

$OFFTEXT
$SYSINCLUDE mpsgeset M1_6S

* [testing repository: commented out, a check of the benchmark or a solution]
*         M1_6S.ITERLIM = 0;
* $INCLUDE M1_6S.GEN
*         SOLVE M1_6S USING MCP;
*         M1_6S.ITERLIM = 2000;

*       Solve a counterfactual:

        TX = 0.5;
$INCLUDE M1_6S.GEN
        SOLVE M1_6S USING MCP;
