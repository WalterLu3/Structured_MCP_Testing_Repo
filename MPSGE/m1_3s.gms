*! title: Model M1_3S: Closed 2x2 Economy with Joint Production
*! source: MCPLIB, markusen/m1_3s
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of markusen/m1_3s.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: James R. Markusen's MPSGE teaching models (General-Equilibrium Modeling using GAMS and MPSGE: Some Basics), as in MCPLIB.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, earlier
* solves included (they give it its starting point), and stops after it.
* The benchmark check (a solve with iterlim = 0) is commented out.
* The solves of the algebraic version of the model (checks with iterlim = 0) are commented
* out.
* Solver limits and option files are commented out.
* Instances, selected with --run (default 1):
*   run=1  counterfactual 1
*   run=2  counterfactual 2
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
scalar instance_ 'solves done (testing repository: --run selects the instance)' /0/;
$TITLE  Model M1_3S: Closed 2x2 Economy with Joint Production
$ontext

November, 1995 (revised)

Joint production is easily accomodated in the general equilibrium
framework.  Here we revise the data from model M1_1 so that goods
X and Y are each produced by sectors A and B.


                  Production Sectors          Consumers
   Markets   |    A       B        W    |       CONS
   ------------------------------------------------------
        PX   |   80      20     -100    |
        PY   |   20      80     -100    |
        PW   |                   200    |       -200
        PL   |  -40     -60             |        100
        PK   |  -60     -40             |        100
   ------------------------------------------------------

$offtext

*       Declare GAMS parameters which we will use in model
*       specification:

SCALAR  TA      Ad-valorem tax rate for sector A inputs /0/;

$ONTEXT

$MODEL: M1_3S

$SECTORS:
        A       ! Activity level for sector A (80:20 for X:Y)
        B       ! Activity level for sector B (20:80 for X:Y)
        W       ! Activity level for sector W (Hicksian welfare index)

$COMMODITIES:
        PX      ! Price index for commodity X
        PY      ! Price index for commodity Y
        PL      ! Price index for primary factor L
        PK      ! Price index for primary factor K
        PW      ! Price index for welfare (expenditure function)

$CONSUMERS:
        CONS    ! Income level for consumer CONS


*       On the first line of the production declaration, the t:<tvalue> 
*       field specifies the transformation elasticity between outputs.  
*       <tvalue> can be zero but not infinity.  (If the transformation
*       elasticity is infinite, then two activities are warranted -- 
*       one for each output.)

$PROD:A  t:2  s:1
        O:PX    Q:80
        O:PY    Q:20
        I:PL    Q:40.0  A:CONS T:TA
        I:PK    Q:60.0  A:CONS T:TA

$PROD:B t:1.5 s:1
        O:PX    Q:20
        O:PY    Q:80
        I:PL    Q:60
        I:PK    Q:40

$PROD:W s:1
        O:PW    Q:200
        I:PX    Q:100
        I:PY    Q:100
        
$DEMAND:CONS
        D:PW    Q:200
        E:PL    Q:100
        E:PK    Q:100

$OFFTEXT
$SYSINCLUDE mpsgeset M1_3S

*       Fix a numeraire to avoid the work involved in scaling
*       the solution:

        PL.FX = 1;

*       Benchmark replication:

* [testing repository: commented out, a check of the benchmark or a solution]
*         M1_3S.ITERLIM = 0;
* $INCLUDE M1_3S.GEN
*         SOLVE M1_3S USING MCP;
*         M1_3S.ITERLIM = 2000;

*       Counterfactual: 10% tax on X sector inputs:

        TA = 0.10;
$INCLUDE M1_3S.GEN
        SOLVE M1_3S USING MCP;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

*       Counterfactual: 100% tax on X sector inputs:

        TA = 1.00;
$INCLUDE M1_3S.GEN
        SOLVE M1_3S USING MCP;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

EQUATIONS
        PRF_A   Zero profit for sector X
        PRF_B   Zero profit for sector Y
        PRF_W   Zero profit for sector W (Hicksian welfare index)

        MKT_X   Supply-demand balance for commodity X
        MKT_Y   Supply-demand balance for commodity Y
        MKT_L   Supply-demand balance for primary factor L
        MKT_K   Supply-demand balance for primary factor L
        MKT_W   Supply-demand balance for aggregate demand

        I_CONS  Income definition for CONS;

*       Write the profit constraints as inequalities -- the tax
*       can cause sector A to shut down completely:

PRF_A.. 100 * PL**0.4 * PK**0.6 * (1+TA) =G= 
        100 * (0.8 * PX**(1+2.0) + 0.2 * PY**(1+2.0))**(1/(1+2.0));

PRF_B.. 100 * PL**0.6 * PK**0.4 =G= 
        100 * (0.2 * PX**(1+1.5) + 0.8 * PY**(1+1.5))**(1/(1+1.5));

PRF_W.. 200 * PX**0.5 * PY**0.5 =E= 200 * PW;

MKT_X.. 80 * A * (PX/(0.8*PX**(1+2.0)+0.2*PY**(1+2.0))**(1/(1+2.0)))**2
     +  20 * B * (PX/(0.2*PX**(1+1.5)+0.8*PY**(1+1.5))**(1/(1+1.5)))**1.5
        =E= 100 * W * PX**0.5 * PY**0.5 / PX;

MKT_Y.. 20 * A * (PY/(0.8*PX**(1+2.0)+0.2*PY**(1+2.0))**(1/(1+2.0)))**2.0
     +  80 * B * (PY/(0.2*PX**(1+1.5)+0.8*PY**(1+1.5))**(1/(1+1.5)))**1.5
        =E= 100 * W * PX**0.5 * PY**0.5 / PY;

MKT_W.. 200 * W =E= CONS / PW;

MKT_L.. 100  =E= 40 * A * PL**0.4 * PK**0.6 / PL +
                 60 * B * PL**0.6 * PK**0.4 / PL;

MKT_K.. 100 =E= 60 * A * PL**0.4 * PK**0.6 / PK +
                40 * B * PL**0.6 * PK**0.4 / PK;

I_CONS.. CONS =E= 100*PL + 100*PK + TA*100*A*PL**0.4*PK**0.6;

MODEL ALGEBRAIC /PRF_A.A, PRF_B.B, PRF_W.W, MKT_X.PX, MKT_Y.PY, MKT_L.PL, 
                 MKT_K.PK, MKT_W.PW, I_CONS.CONS /;

*       Check the benchmark:

        A.L=1; B.L=1; W.L=1; PX.L=1; PY.L=1; PK.L=1; PW.L=1; CONS.L=200;

        TA = 0; 
* [testing repository: commented out, another formulation solved for comparison]
* ALGEBRAIC.ITERLIM = 0;
* [testing repository: commented out, another formulation solved for comparison]
* SOLVE ALGEBRAIC USING MCP;
* [testing repository: commented out, another formulation solved for comparison]
* ALGEBRAIC.ITERLIM = 2000;

*       Solve the same counterfactuals:

        TA = 0.10;
* [testing repository: commented out, another formulation solved for comparison]
* SOLVE ALGEBRAIC USING MCP;

        TA = 1.00;
* [testing repository: commented out, another formulation solved for comparison]
* SOLVE ALGEBRAIC USING MCP;
