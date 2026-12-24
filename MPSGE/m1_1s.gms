*! title: Model M1_1S: Closed 2x2 Economy -- A Quick Introduction to the Basics
*! source: MCPLIB, markusen/m1_1s
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of markusen/m1_1s.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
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
$TITLE  Model M1_1S: Closed 2x2 Economy --  A Quick Introduction to the Basics
$ontext

November, 1995 (revised)

The Social Accounting Matrix

The starting point for many models is a balanced input social
accounting matrix (SAM).  Traditionally, SAMs are presented as square
matrices in which row i and column i refer to a single account.  In
the traditional SAM, rows correspond to receipts and columns are
expenditures.  A 9x9 SAM describes the benchmark equilibrium for the
first model we consider:

        PX      PY      PW      PL      PK      X       Y       W       CONS
PX                                                              100
PY                                                              100
PW                                                                      200
PL                                              40      60
PK                                              60      40
X       100
Y               100
W                       200
CONS                            100     100

Reading rows as receipts, we see from the first row of the SAM that
100 is spent on good X in sector W.  Likewise, reading across row 4
we see that 40 units of labor enter sector X and 60 units enter
sector Y.  SAMS can be quite detailed in their representation of an
economy, and they are also quite flexible.  All sorts of
inter-account taxes, subsidies and transfers can be represented
through an appropriate definition of the accounts.  (For an
introduction, see Pyatt and Round, "Social Accounting Matrices: A
Basis for Planning", The World Bank, 1985.)

For simple MPSGE models, it is convenient to use a rectangular SAM
format.  This format emphasizes how the MPSGE program structure is
connected to the benchmark data.  In the rectangular SAM, we have one
row for every market (traded commodity).  In the present model, there
are five markets, for goods X, Y and W and factors L and K.  

There are two types of columns in the rectangular SAM, corresponding
to production sectors and consumers.  In the present model, there are
three production sectors (X, Y and W) and a single consumer (CONS).

The numbers which appear in a conventional SAM are typically
positive, apart from very special circumstances.  In the MPSGE SAM,
there are both positive and negative entries.  A positive entry
signifies a receipt (sale) in a particular market.  A negative entry
signifies an expenditure (purchase) in a particular market.  Reading
down a production column, we then observe a complete list of the
transactions associated with that activity.  

The following rectangular SAM conveys the same information as the
traditional square SAM presented above:

                  Production Sectors          Consumers
   Markets   |    X       Y        W    |       CONS
   ------------------------------------------------------
        PX   |  100             -100    |
        PY   |          100     -100    |
        PW   |                   200    |       -200
        PL   |  -40     -60             |        100
        PK   |  -60     -40             |        100
   ------------------------------------------------------

A square SAM is "balanced" when the vector of row sums equals the
vector of column sums.  A rectangular SAM is "balanced" when row and
column sums are zeros.  

Positive numbers represent the value of commodity flows into the
economy (sales or factor supplies), while negative numbers represent
the value of commodity flows out of the economy (factor demands or
final demands).  With this interpretation, a row sum is zero if the
total amount of commodity flowing into the economy equals the total
amount of commodity flowing out of the economy.  This is market
clearance, and one such condition applies for each commodity in the
model.

Columns in this matrix correspond to production sectors or consumers.
A production sector column sum is zero if the value of outputs equals
the cost of inputs.  A consumer column is balanced if the sum of
primary factor sales equals the value of final demands.

In this simple model there are really only two produced commodities
(X and Y), two factors of production (L and K) and one consumer
(CONS).  An extra column (W) and extra row (PW) have been introduced
to represente aggregate consumption index and the corresponding
price index.

$OFFTEXT

*       Next, we specify a general equilibrium model based on
*       this data using MPSGE syntax.

*       First, declare GAMS parameters which we will use in model
*       specification.

SCALAR  TX      Ad-valorem tax rate for X sector inputs /0/,
        LENDOW  Labor endowment multiplier              /1/;

$ONTEXT

*       An MPSGE model is specified within an $ONTEXT / $OFFTEXT
*       block, and the first keyword must define the model name.
*       The model name must conform to the usual rules for GAMS 
*       MODEL names (e.g., maximum 10 characters):

$MODEL:M1_1S

*       The declaration of variables for an MPSGE model immediately
*       follows the $MODEL statement.  There are three classes of
*       variables, $SECTORS, $COMMODITIES and $CONSUMERS.  A
*       variable definition may include a description in the trailing
*       comment (following a "!" -- Not that this is unlike the
*       ordinary GAMS syntax for variable and equation definitions,
*       in which any trailing text, up to a comma, is interpreted as
*       a description.).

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

*       Cobb-Douglas technology is characterized by unitary elasticity
*       of substitution at the top level (s:1).  Taxes are always 
*       applied on a value-added basis.  Here, the user cost of labor
*       inputs is then PL*(1+TX) and the user cost of capital inputs
*       is PK*(1+TX).  The A: field indicates that tax revenue should
*       accrue to CONS.

$PROD:X s:1
        O:PX  Q:100
        I:PL  Q:40 A:CONS T:TX
        I:PK  Q:60 A:CONS T:TX

$PROD:Y s:1
        O:PY  Q:100
        I:PL  Q:60
        I:PK  Q:40

$PROD:W s:1
        O:PW   Q:200
        I:PX   Q:100
        I:PY   Q:100

*       Here we represent final excess demand.  This function
*       represents preferences (using reference demands), and 
*       initial factor endowments:

$DEMAND:CONS
        D:PW   Q:200
        E:PL   Q:(100*LENDOW)
        E:PK   Q:100

$OFFTEXT

*       Include a compiler directive instructing MPSGE to compile
*       the functions.  This statement must be issue, otherwise the 
*       MPSGE functions are invisible to GAMS:

$SYSINCLUDE mpsgeset M1_1S

*       An equilibrium in this model determines only relative prices --
*       there is no "money illusion" and the absolute price level is
*       irrelevant.  This must be considered when reporting induced 
*       changes in relative prices.  It is convenient to select one
*       good as numeraire and fix its price as unity.  Labor is 
*       a traditional choice as numeraire, so we use it:

        PL.FX = 1;

*       N.B.  Fixing a price instructs MPSGE to omit the corresponding
*       equation -- In equilibrium, this equation will be satisfied 
*       automatically through Walras' law.  

*       It is not necessary to fix a numeraire, however if a numeraire
*       is not specified, the normalization of prices is arbitrary.
*       (When no price is exogenously fixed, the system uses one consumer
*       income as normalization, and this income level is determined by the
*       initial price vector).

*       Instruct GAMS to generate and evaluate the model.  The data
*       for this model is balanced, so this model should return
*       with "solved" status.  If it is not solved, the solution 
*       listing can be used to identify the source of the inconsistency.

* [testing repository: commented out, a check of the benchmark or a solution]
*         M1_1S.ITERLIM = 0;
* $INCLUDE M1_1S.GEN
*         SOLVE M1_1S USING MCP;
*         M1_1S.ITERLIM = 2000;

*       Solve a counterfactual: 50% tax on inputs to X production.

        TX = 0.5;       
        LENDOW = 1;

        X.L=1; Y.L=1; W.L=1; PX.L=1; PY.L=1; PK.L=1; PW.L=1;
        CONS.L = 200;
$INCLUDE M1_1S.GEN
        SOLVE M1_1S USING MCP;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

*       Solve a counterfactual: 100% increase in labor endowment (TX=0)

        TX = 0;         
        LENDOW = 2;

        X.L=1; Y.L=1; W.L=1; PX.L=1; PY.L=1; PK.L=1; PW.L=1;
        CONS.L = 200;
$INCLUDE M1_1S.GEN
        SOLVE M1_1S USING MCP;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

*       Finally, to remove some of the mystery from the model 
*       description, we provide an algebraic presentation of the
*       same equations which have been generated automatically by 
*       MPSGE.

*       We write these equations using precisely the same variables
*       which have already been delcared within the MPSGE model
*       (hence, they need not be declared a second time).

*       We need to give names to the equations, however, because the 
*       MPSGE-generate equations are not named.  

EQUATIONS
        PRF_X   Zero profit for sector X
        PRF_Y   Zero profit for sector Y
        PRF_W   Zero profit for sector W (Hicksian welfare index)

        MKT_X   Supply-demand balance for commodity X
        MKT_Y   Supply-demand balance for commodity Y
        MKT_L   Supply-demand balance for primary factor L
        MKT_K   Supply-demand balance for primary factor L
        MKT_W   Supply-demand balance for aggregate demand

        I_CONS  Income definition for CONS;

*       Zero profit conditions are produced for all of the production
*       sectors.  These are interpreted as:

*               Cost of Production Gross of Tax  =  Value of Output

PRF_X..         100 * PL**0.4 * PK**0.6 * (1+TX) =E= 100 * PX;

PRF_Y..         100 * PL**0.6 * PK**0.4 =E= 100 * PY;

PRF_W..         200 * PX**0.5 * PY**0.5 =E= 200 * PW;

*       Market clearance conditions for each of the final goods and
*       primary factors.  These are interpreted as:

*               Output plus Initial Endowment  = Intermediate + Final Demand

MKT_X..         100 * X =E= 100 * W * PX**0.5 * PY**0.5 / PX;

MKT_Y..         100 * Y =E= 100 * W * PX**0.5 * PY**0.5 / PY;

MKT_W..         200 * W =E= CONS / PW;

MKT_L..         100 * LENDOW =E= 40 * X * PL**0.4 * PK**0.6 / PL +
                                 60 * Y * PL**0.6 * PK**0.4 / PL;

MKT_K..         100 =E= 60 * X * PL**0.4 * PK**0.6 / PK +
                        40 * Y * PL**0.6 * PK**0.4 / PK;

*       Income balance states that the level of expenditure (CONS)
*       equals the value of factor income plus tax revenue:

I_CONS..        CONS =E= 100*LENDOW*PL + 100*PK + TX*100*X*PL**0.4*PK**0.6;

*       We declare this model using the mixed complementarity syntax
*       in which equation identifiers are associated with variables.

*       One advantage of this syntax is that if a variable value is
*       fixed within an MCP model, the associated equation is
*       automatically omitted from the model:

MODEL ALGEBRAIC /PRF_X.X, PRF_Y.Y, PRF_W.W, MKT_X.PX, MKT_Y.PY, MKT_L.PL, 
                 MKT_K.PK, MKT_W.PW, I_CONS.CONS /;

*       Check the benchmark (again):

        X.L=1; Y.L=1; W.L=1; PX.L=1; PY.L=1; PK.L=1; PW.L=1; CONS.L=200;

        TX = 0; 
        LENDOW=1;
* [testing repository: commented out, another formulation solved for comparison]
* SOLVE ALGEBRAIC USING MCP;

*       Solve the same counterfactuals:

        TX = 0.5;       
        LENDOW = 1;
        X.L=1; Y.L=1; W.L=1; PX.L=1; PY.L=1; PK.L=1; PW.L=1;
        CONS.L = 200;
* [testing repository: commented out, another formulation solved for comparison]
* SOLVE ALGEBRAIC USING MCP;

        TX = 0;         
        LENDOW = 2;
        X.L=1; Y.L=1; W.L=1; PX.L=1; PY.L=1; PK.L=1; PW.L=1;
        CONS.L = 200;
* [testing repository: commented out, another formulation solved for comparison]
* SOLVE ALGEBRAIC USING MCP;

