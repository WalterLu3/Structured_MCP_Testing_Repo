*! title: Model M1_5S: Closed 2x2 Economy with Specific Factors
*! source: MCPLIB, markusen/m1_5s
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of markusen/m1_5s.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: James R. Markusen's MPSGE teaching models (General-Equilibrium Modeling using GAMS and MPSGE: Some Basics), as in MCPLIB.
* The benchmark check (a solve with iterlim = 0) is commented out.
* Solver limits and option files are commented out.
$TITLE  Model M1_5S: Closed 2x2 Economy with Specific Factors
$ontext

November, 1995 (revised)

Sector-specific inputs can represent decreasing returns to scale.
Rents accrue to a ficticious factor called "capital".

                   Production Sectors          Consumers
    Markets   |    X       Y        W    |       CONS
    ------------------------------------------------------
         PX   |  100             -100    |
         PY   |          100     -100    |
         PW   |                   200    |       -200
         PL   |  -50     -50             |        100
         PKX  |  -50                     |         50
         PKY  |          -50             |         50
    ------------------------------------------------------

$offtext

*       Declare GAMS parameters which we will use in model:

SCALAR  TX      Ad-valorem tax rate for X sector inputs /0/;

$ONTEXT

$MODEL:M1_5S

$SECTORS:
        X       ! Activity level for sector X
        Y       ! Activity level for sector Y
        W       ! Activity level for sector W (Hicksian welfare index)

$COMMODITIES:
        PW      ! Price index for welfare (expenditure function)
        PX      ! Price index for commodity X
        PY      ! Price index for commodity Y
        PL      ! Price index for primary factor L
        PKX     ! Price index for sector-specific input for sector X
        PKY     ! Price index for sector-specific input for sector Y

$CONSUMERS:
        CONS    ! Income level for consumer CONS

$PROD:X s:1
        O:PX   Q:100
        I:PL   Q: 50  A:CONS T:TX
        I:PKX  Q: 50  A:CONS T:TX

$PROD:Y s:1
        O:PY   Q:100
        I:PL   Q: 50
        I:PKY  Q: 50

$PROD:W s:1
        O:PW   Q:200
        I:PX   Q:100
        I:PY   Q:100

*       Note: If we wanted to think of the specific factor earnings
*       as the rents of firms with decreasing returns, we could
*       introduce separate agents with endowments equal to the
*       specific factors returns to the specific factors would then
*       be the "profits of the firms see exercise 1.6 for multiple
*       consumers.

$DEMAND:CONS
        D:PW  Q:200
        E:PL  Q:100
        E:PKX Q:50
        E:PKY Q:50

$OFFTEXT
$SYSINCLUDE mpsgeset M1_5S

*       Benchmark replication:

* [testing repository: commented out, a check of the benchmark or a solution]
*         M1_5S.ITERLIM = 0;
* $INCLUDE M1_5S.GEN
*         SOLVE M1_5S USING MCP;
*         M1_5S.ITERLIM = 2000;

*       Solve a counterfactual:

        TX = 1;
$INCLUDE M1_5S.GEN
        SOLVE M1_5S USING MCP;
