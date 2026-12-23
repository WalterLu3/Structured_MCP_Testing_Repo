*! title: Increasing Returns and average Cost Pricing
*! source: GAMS Model Library, harmge (SEQ=148)
*! math-type: MCP
*! tags: fixed-vars
$title Increasing Returns and average Cost Pricing (HARMGE,SEQ=148)
* Testing repository version of HARMGE from the GAMS Model Library (SEQ=148, GAMS 54.3).
* The library file solves six cases in sequence, each from the previous
* solution and each changing the settings of the previous one. Here each case
* is an instance with its settings, solved from the initial point.
* Instances, selected with --run (default 1):
*   run=1  marginal cost pricing (MCP = 1, A = 0)
*   run=2  average cost pricing (MCP = 0, A = 0)
*   run=3  average cost pricing, markup A = 0.2
*   run=4  average cost pricing, A = 0.5
*   run=5  average cost pricing, A = 1.0
*   run=6  average cost pricing, A = 5.0
$if not set run $set run 1

$onText
MPSGE input file with an example from Kazuya Kamiya:
"Computation of Equilibria with Increasing Returns to Scale"
Discussion Paper Number 73, Faculty of Economics,
Osaka University, Tokyo, Japan.


Kamiya, K, Computation of Equilibria with Increasing Returns to Scale.
Tech. rep., Faculty of Economics, Osaka University, ?.

Keywords: mixed complementarity problem, general equilibrium model, computation
          of equilibria, increasing returns, simplicial algorithm
$offText

Set
   G 'goods'   / X, Y /
   F 'factors' / C, L /;

Scalar
   A   'markup parameter'               / 0 /
   MCP 'flag for marginal cost pricing' / 1 /;

Table ALPHA(*,G) 'production technology'
         X        Y
   L   0.4  0.46154
   C   0.4  0.53846
   K   0.2         ;

Parameter
   NU(G)    'scale elasticity for IRTS sectors' / Y 0.3 /
   BETA(G)  'preference parameters'             / X  1, Y  1 /
   ENDOW(*) 'goods and factor endowments'       / X 20, Y 20, C 20, L 20 /
   K(G)     'specific capital stocks'           / X  1  /;

$onText
$MODEL:KAMIYA

$SECTORS:
   U                  ! UTILITY INDEX
   Z(G)               ! PRODUCTION OUTPUT

$COMMODITIES:
   PU                 ! CONSUMPTION PRICE INDEX
   P(G)               ! OUTPUT PRICES
   W(F)               ! FACTOR PRICES
   R(G)$ALPHA("K",G)  ! SPECIFIC FACTORS IN NON-IRTS SECTORS

$CONSUMERS:
   H                  ! REPRESENTATIVE AGENT

$AUXILIARY:
   Q(G)$NU(G)         ! QUANTITY ADJUSTMENT FOR IRTS SECTOR.
   T(G)$NU(G)         ! PRICING ADJUSTMENT FOR IRTS SECTOR.

* Utility index (Cobb-Douglas)
$PROD:U s:1.0
  O:PU
  I:P(G)         Q:BETA(G)

* Increasing returns sector with endogenous pricing:
$PROD:Z(G) s:1.0
  O:P(G)         Q:1              A:H  N:T(G)$NU(G)
  I:W(F)         Q:ALPHA(F,G)
  I:R(G)         Q:ALPHA("K",G)

* FINAL DEMAND:
$DEMAND:H
  D:PU
  E:P(G)         Q:ENDOW(G)
  E:W(F)         Q:ENDOW(F)
  E:R(G)         Q:K(G)
  E:P(G)$NU(G)   Q:1.0       R:Q(G)

* Quantity adjustment:
$CONSTRAINT:Q(G)$NU(G)
   Q(G) =e= Z(G)**(1 + NU(G)) - Z(G);

* PRICING EQUATION:
$CONSTRAINT:T(G)$NU(G)
   T(G) =e= 1 - ((1 + NU(G)$MCP)/(1 + A))*Z(G)**NU(G);
$offText

$sysInclude mpsgeset KAMIYA

* SPECIFY THAT T(G) AND Q(G) ARE FREE:
Q.lo(G)$NU(G) = -inf;
T.lo(G)$NU(G) = -inf;

Scalar PNORM 'price index for normalization';

Parameter PRICES(*,*) 'equilibrium prices for various pricig rules';

* The library file solves the six cases in sequence, each changing the
* settings of the previous one; here the settings of the selected case:
abort$(%run% < 1 or %run% > 6) '--run must be between 1 and 6';
$ifThen not %run% == 1
MCP = 0;
$endIf
$if %run% == 3 A = 0.2;
$if %run% == 4 A = 0.5;
$if %run% == 5 A = 1.0;
$if %run% == 6 A = 5.0;

$include KAMIYA.GEN
solve KAMIYA using mcp;
PNORM = sum(G, P.l(G)) + sum(F, W.l(F));
PRICES(G,"run%run%") = P.l(G)/PNORM;
PRICES(F,"run%run%") = W.l(F)/PNORM;

* DISPLAY THE RESULTS:
display PRICES;
