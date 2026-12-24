*! title: Model M1_8S: Closed 2x2 Economy -- Stone Geary (LES) Preferences
*! source: MCPLIB, markusen/m1_8s
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of markusen/m1_8s.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: James R. Markusen's MPSGE teaching models (General-Equilibrium Modeling using GAMS and MPSGE: Some Basics), as in MCPLIB.
* The benchmark check (a solve with iterlim = 0) is commented out.
* Solver limits and option files are commented out.
$TITLE  Model M1_8S: Closed 2x2 Economy --  Stone Geary (LES) Preferences
$ontext

November, 1995 (revised)


This model poses a simple calibration problem.


The benchmark data is identical to problem M1_1:

                  Production Sectors          Consumers
   Markets   |    X       Y        W    |       CONS
   ------------------------------------------------------
        PX   |  100             -100    |
        PY   |          100     -100    |
        PW   |                   200    |       -200
        PL   |  -40     -60             |        100
        PK   |  -60     -40             |        100
   ------------------------------------------------------

We want to produce a benchmark in which the income elasticity of
demand for X equals 0.75.

Begin with a utility function of the form:

        U(X,Y) = a ln(X - X*) + (1-a) ln(Y)             

where X* is a "minimum consumption level"

Demand function for X is given by:

                   a (I - PX X*)
        X = X*  +  ------------- 
                        PX

in which I is income and PX is the price of X.  The income share of
good X is then:

                PX X      (a I + (1-a) PX X*) 
                ----   =  --------------------  ,
                  I                I


and the income elasticity of demand is give by:

                 I    d X            a I
                ---   ---   =   -----------------  .
                 X    d I       a I + (1-a) PX X*

Knowing the share from the data and the chosen income elasticity, we
can solve for X*/I (with PX=1).  This level of X* is then specified
as a negative endowment for the consumer, and (X - X*) is the value
used in specifying the utility function.

$offtext

*       First, declare GAMS parameters which we will use in model
*       specification.

SCALAR ENDOW  Economy factor endowment index /1/;

$ONTEXT

$MODEL:M1_8S

$SECTORS:
        X       ! Activity level for sector X
        Y       ! Activity level for sector Y
        W       ! Activity level for sector W (Hicksian welfare index)

$COMMODITIES:
        PX      ! Price index for commodity X
        PY      ! Price index for commodity Y
        PL      ! Price index for primary factor L
        PK      ! Price index for primary factor K
        PW      ! Price index for welfare (expenditure function)

$CONSUMERS:
        CONS    ! Income level for consumer CONS

$PROD:X s:1
        O:PX    Q:100
        I:PL    Q: 40
        I:PK    Q: 60

$PROD:Y s:1
        O:PY    Q:100
        I:PL    Q: 60
        I:PK    Q: 40

$PROD:W s:1
        O:PW    Q:160
        I:PX    Q: 60
        I:PY    Q:100

$DEMAND:CONS
        D:PW    Q:160
        E:PL    Q:(100*ENDOW)
        E:PK    Q:(100*ENDOW)
        E:PX    Q:-40

$OFFTEXT
$SYSINCLUDE mpsgeset M1_8S

*       Benchmark replication:

* [testing repository: commented out, a check of the benchmark or a solution]
*         M1_8S.ITERLIM = 0;
* $INCLUDE M1_8S.GEN
*         SOLVE M1_8S USING MCP;
*         M1_8S.ITERLIM = 2000;

*       Counterfactual: double the factor endowment.

        ENDOW = 2;
$INCLUDE M1_8S.GEN
        SOLVE M1_8S USING MCP;
