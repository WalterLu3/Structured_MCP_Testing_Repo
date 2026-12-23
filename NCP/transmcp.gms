*! title: Transportation Model as Equilibrium Problem
*! source: GAMS Model Library, transmcp (SEQ=126)
$title Transportation Model as Equilibrium Problem (TRANSMCP,SEQ=126)
* Testing repository version of TRANSMCP from the GAMS Model Library (SEQ=126, GAMS 54.3).
* The library file solves four equilibria in sequence, each from the previous
* solution; here each is an instance. Instances 2 and 4 first solve the fixed demand
* model of instance 1 to calibrate pbar, as the library does.
* Instances, selected with --run (default 1):
*   run=1  fixed demand (fixedqty)
*   run=2  flexible demand calibrated to instance 1, replicating it (equilqty)
*   run=3  fixed demand with the seattle-chicago cost halved (fixedqty)
*   run=4  flexible demand calibrated to instance 1, with that cost halved (equilqty)
$if not set run $set run 1

$onText
Dantzig's original transportation model (TRNSPORT) is
reformulated as a linear complementarity problem. We first
solve the model with fixed demand and supply quantities, and
then we incorporate price-responsiveness on both sides of the
market.


Dantzig, G B, Chapter 3.3. In Linear Programming and Extensions.
Princeton University Press, Princeton, New Jersey, 1963.

Keywords: linear complementarity problem, transportation problem, equilibrium
          model, scheduling
$offText

Set
   i 'canning plants' / seattle,  san-diego /
   j 'markets'        / new-york, chicago, topeka /;

Parameter
   a(i)    'capacity of plant i in cases'
           / seattle    350
             san-diego  600 /

   b(j)    'demand at market j in cases'
           / new-york   325
             chicago    300
             topeka     275 /
   esub(j) 'price elasticity of demand (at prices equal to unity)'
           / new-york   1.5
             chicago    1.2
             topeka     2.0 /;

Table d(i,j) 'distance in thousands of miles'
              new-york  chicago  topeka
   seattle         2.5      1.7     1.8
   san-diego       2.5      1.8     1.4;

Scalar f 'freight in dollars per case per thousand miles' / 90 /;

Parameter c(i,j) 'transport cost in thousands of dollars per case';
c(i,j) = f*d(i,j)/1000;

Parameter pbar(j) 'reference price at demand node j';

Positive Variable
   w(i)        'shadow price at supply node i'
   p(j)        'shadow price at demand node j'
   x(i,j)      'shipment quantities in cases';

Equation
   supply(i)   'supply limit at plant i'
   fxdemand(j) 'fixed demand at market j'
   prdemand(j) 'price-responsive demand at market j'
   profit(i,j) 'zero profit conditions';

profit(i,j)..  w(i) + c(i,j)  =g= p(j);

supply(i)..    a(i) =g= sum(j, x(i,j));

fxdemand(j)..  sum(i, x(i,j)) =g= b(j);

prdemand(j)..  sum(i, x(i,j)) =g= b(j)*(pbar(j)/p(j))**esub(j);

* declare models including specification of equation-variable association:
Model
   fixedqty / profit.x, supply.w, fxdemand.p /
   equilqty / profit.x, supply.w, prdemand.p /;

* initial estimate:
p.l(j) = 1;
w.l(i) = 1;

Parameter report(*,*,*) 'summary report';

$ifThen %run% == 1
solve fixedqty using mcp;
report(i,j,"fixed")       = x.l(i,j);
report("price",j,"fixed") = p.l(j);
report(i,"price","fixed") = w.l(i);

$elseIf %run% == 3
* compute a counter-factual equilibrium using fixed demand func:
c("seattle","chicago") = 0.5*c("seattle","chicago");

solve fixedqty using mcp;
report(i,j,"fixed CF")       = x.l(i,j);
report("price",j,"fixed CF") = p.l(j);
report(i,"price","fixed CF") = w.l(i);

$elseIfE (%run%=2)or(%run%=4)
* Part of the model: solve the fixed demand equilibrium
* and calibrate the demand functions to it:
solve fixedqty using mcp;
pbar(j) = p.l(j);

$ifThen %run% == 2
* replicate the fixed demand equilibrium using flexible demand func:
solve equilqty using mcp;
report(i,j,"flex")       = x.l(i,j);
report("price",j,"flex") = p.l(j);
report(i,"price","flex") = w.l(i);
$else
* compute a counter-factual equilibrium using flexible demand func:
c("seattle","chicago") = 0.5*c("seattle","chicago");

solve equilqty using mcp;
report(i,j,"flex CF")       = x.l(i,j);
report("price",j,"flex CF") = p.l(j);
report(i,"price","flex CF") = w.l(i);
$endIf

$else
$abort --run must be one of 1, 2, 3, 4
$endIf

display report;
execute_unload 'mcpReport.gdx', report;
