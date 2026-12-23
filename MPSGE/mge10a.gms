*! title: Marginal cost pricing
*! source: MCPLIB, keyzer/mge10a
*! reference: Michiel A. Keyzer: AGE models of Ginsburgh and Keyzer (1997), The Structure of Applied General Equilibrium Models, in MPSGE form (comments below); Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: MCP
*! tags: fixed-vars
* Testing repository version of keyzer/mge10a.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Michiel A. Keyzer: AGE models of Ginsburgh and Keyzer (1997), The Structure of Applied General Equilibrium Models, in MPSGE form (comments below).
* Solver limits and option files are commented out.
$ONTEXT
-----------------------------------------------------------------------------
AGE10A: Marginal cost pricing
By M.A. Keyzer
-----------------------------------------------------------------------------
Increasing returns are introduced in the model AGE3, with marginal cost
pricing for a good produced via a single output cost function that is
concave with respect to output (see Section 10.5, Ginsburgh & Keyzer
(1997): 'The structure of applied general equilibrium models').
-----------------------------------------------------------------------------
$OFFTEXT

*== Dollar control commands ==*
$TITLE Marginal cost pricing
* suppress some print
$OFFSYMXREF
$OFFDOLLAR
$INLINECOM { }

*== 1. Declare and initialize sets ==*

 SET LABELS {to keep order}         / 'CONSUMPT.', INPUT, AVAILABLE, SUPPLY
                                      IMBALANCE, PRICE,'EQU.PRICE', ENDOWMENT
                                      FOOD, TEXTILE, LABOUR, EQUIPMENT
                                      FARMERS, WORKERS, EMPLOYERS, HOUSEHOLD
                                      NATIONAL, TOTAL, MARKUPS, REVENUE/

 SET  IT    Consumer aggregates     / FARMERS, WORKERS, EMPLOYERS, NATIONAL /
      I(IT) Consumers               / FARMERS, WORKERS, EMPLOYERS /

      KT    Commodity aggregates    / FOOD, TEXTILE, LABOUR, EQUIPMENT, TOTAL /
      K(KT) Commodities             / FOOD, TEXTILE, LABOUR, EQUIPMENT /
      K2(K) Comm. excl. labour      / FOOD, TEXTILE, EQUIPMENT /
      KD(K) Substitutables          / LABOUR, EQUIPMENT /

      G(K)  Goods                   / FOOD, TEXTILE /

      F(K)  Factors                 / LABOUR, EQUIPMENT /
;
      ALIAS (G, GP);
      ALIAS (G, GS);

*== 2. Parameters and Tables ==*

  PARAMETERS
      A(K,G)       input output coefficients
      A1(G)        input output substitution elasticities
      BETA1(I,K)   budget constants
      BETA2(I)     budget elasticities
      MARKSH(I,G)  share in markup income
      MARKT(G)     sum of marksh
      OMEGA(I,F)   endowments
      OMEGTOT(F)   total endowments
      SCALE(G)     return to scale
;

 TABLE A(K,G) Input output coefficients

                FOOD      TEXTILE
 FOOD           0.          0
 TEXTILE        0          .0
 LABOUR         .1          .29
 EQUIPMENT      .3          .5
 ;

 TABLE BETA1(I,K) Budget CES constants

                 FOOD     TEXTILE      LABOUR   EQUIPMENT
 FARMERS         1.         2.           1.      1.
 WORKERS         1.         3.           1.      1.
 EMPLOYERS       1          .1           1.      1.
 ;

 BETA1(I,'LABOUR') = 1.;

 PARAMETER BETA2(I) consumer CES elasticities

 / FARMERS  -5.0, WORKERS  -5.0, EMPLOYERS  -1.0 /
 ;

 TABLE MARKSH(I,G) Share in markup income

               FOOD      TEXTILE
 FARMERS          0.           0.
 WORKERS          0.           0.
 EMPLOYERS        1.           1.
;

 TABLE OMEGA(I,F) Factor endowments

               LABOUR   EQUIPMENT
 FARMERS        100.0       10.0
 WORKERS        120.0        0.0
 EMPLOYERS        0.0      120.0
;
* Total endowments
  OMEGTOT(F) = SUM(I,OMEGA(I,F));

 PARAMETER SCALE(G) returns to scale

 / FOOD  1.2, TEXTILE .9 /
 ;

*== 3. Variables, equations and model definition ==*

$ontext

$model:mge10a

$sectors:
	q(g)		! Production of goods (level of output)
	y(g)		! Index of production inputs (cost)

$commodities:
	p(k)		! Output price gross of markup
	py(g)		! Marginal cost of production

$consumers:
	h(i)		! Income level

$auxiliary:
	s(g)		! Subsidy for marginal cost pricing
	qadjust(g)	! Quantity adjustment

$prod:q(g) s
	o:p(g)	q:1		
+		a:h("farmers")    n:s(g)  m:(-marksh("farmers",g))
+		a:h("workers")    n:s(g)  m:(-marksh("workers",g))
+		a:h("employers")  n:s(g)  m:(-marksh("employers",g))
	i:py(g)	q:1

$prod:y(g) s:0
	o:py(g)	q:1
	i:p(k)	q:a(k,g)  

$demand:h(i)  s:(-beta2(i))
	e:py(g)		q:marksh(i,g)	r:qadjust(g)
	e:p(f)		q:omega(i,f)
	d:p(k)		q:beta1(i,k)

$report:
	v:x(i,k)	d:p(k)	demand:h(i)


*	y = q**scale

*	p (1 + s) = py  (where py is marginal cost)

*	q = y**(1/scale)

*	dq/dy = (1/scale) * y**(1/scale-1)

*	p = py * dq/dy 

*	==> p dy/dq =	py

*	==> (1 + s) = dy/dq = scale(g) * q(g)**(scale(g)-1)

$constraint:s(g)
	1 + s(g) =e= (1/scale(g)) * q(g)**(1-scale(g));

$constraint:qadjust(g)
	qadjust(g) =e= y(g)**(1/scale(g)) - y(g);

$offtext
$sysinclude mpsgeset mge10a

qadjust.lo(g) = -inf;
s.lo(g) = -inf;
p.fx('labour') = 1;

*== 4. Computation of equilibrium ==*

$include MGE10A.GEN
solve mge10a using mcp;


$ontext

display q.l, p.l, y.l;

$include AGE10A.SOL

q.l(g) = solution("q",g);
p.l(k) = solution("p",k);
y.l(g) = q.l(g)**scale(g);
display q.l, p.l, y.l;

s.l(g) = (1/scale(g)) * q.l(g)**(1-scale(g)) - 1;
qadjust.l(g) = y.l(g)**(1/scale(g)) - y.l(g);

* [testing repository: commented out, a solver limit]
* mge10a.iterlim = 0;
$include MGE10A.GEN
solve mge10a using mcp;

$offtext

parameter	  XCAL1,   BALGOOD,  BALFAC,  INC,  PRIGOOD;

   XCAL1(I,K2)  = X.L(I,K2) - BETA1(I,K2)*(P.L(K2)/P.L('LABOUR'))**BETA2(I)*X.L(I,'LABOUR');

   BALGOOD(G)   =  SUM(I, X.L(I,G)) + SUM(GP, A(G,GP)*Q.L(GP)**SCALE(GP)) - Q.L(G);

   BALFAC(F)	=  SUM(I, X.L(I,F)) + SUM(GP, A(F,GP)*Q.L(GP)**SCALE(GP))
                   - OMEGTOT(F);

   VARIABLE CST;
   CST.L(G)	= SUM(K, P.L(K)*A(K,G))*Q.L(G)**(SCALE(G)-1);

*.SUM(K, P.L(K)*A(K,G))*Q.L(G)**SCALE(G) / (SCALE(G)+1);

   INC(I)	=  SUM(K, P.L(K)*X.L(I,K)) 
			- SUM(F, P.L(F)*OMEGA(I,F))
                        - SUM(G, (P.L(G) - CST.L(G)) * Q.L(G)*MARKSH(I,G));

   PRIGOOD(G)  =  P.L(G)-SCALE(G)*Q.L(G)**(SCALE(G)-1)*SUM(K, P.L(K)*A(K,G));
			    

DISPLAY  XCAL1,   BALGOOD,  BALFAC,  INC,  PRIGOOD;

*== 5. Accounting (post-optimal calculations) and reporting ==*

* Declare sets for mapping

 SET  GT                   / FOOD, TEXTILE, HOUSEHOLD, NATIONAL /
      CI(I,IT)
      CG(G,GT)
      CK(K,KT)

      NMT     items        /'CONSUMPT.', ENDOWMENT, MARKUPS, REVENUE/
      NM(NMT)              /'CONSUMPT.', ENDOWMENT /
 ;
* define correspondences for mapping

 CI(I,I) = YES;
 CI(I,'NATIONAL') = YES;

 CK(K,K) = YES;
 CK(K, 'TOTAL') = YES;

 CG(G,GT) = YES$(ORD(G) EQ ORD(GT));
 CG(G,'NATIONAL')= YES;

* Declare parameters (post-optimal variables)

 PARAMETERS
  GDP            Total GDP
  GDPS(G)        Sectoral GDP
  QCONS(K)       Consumer demand by commodity
  QINT(K)        Intermediate demand by commodity
  QQ(K)          Production quantity by commodity
;

  QCONS(K) = SUM(I, X.L(I,K));
  QINT(K) = SUM(G, A(K,G)*Q.L(G)**SCALE(G));
  QQ(F) = OMEGTOT(F);
  QQ(G) = Q.L(G);
  GDP = SUM(K, P.L(K)*(QQ(K)-QINT(K)));
  GDPS(G) = P.L(G)*Q.L(G) - SUM(GP,P.L(GP)*A(GP,G))*Q.L(G)**SCALE(G);
  H.L(I) = SUM(K, P.L(K)*X.L(I,K));

* Prepare tables

* Table 1: Commodity account in quantity terms and equilibrium price

PARAMETER TABLE1(K,*);
  TABLE1(K,'CONSUMPT.') = QCONS(K);
  TABLE1(K,'INPUT')	= QINT(K);
  TABLE1(K,'SUPPLY')	= QQ(K);
  TABLE1(K,'IMBALANCE') = QCONS(K)+QINT(K)-QQ(K);
  TABLE1(K,'PRICE')	= P.L(K);
  DISPLAY "COMMODITY ACCOUNT IN QUANTITY TERMS",TABLE1;

* Table 2: Commodity account in value terms

 PARAMETER TABLE2(KT,*);
  TABLE2(KT,'CONSUMPT.') = SUM(K $CK(K,KT), P.L(K)*QCONS(K));
  TABLE2(KT,'INPUT') = SUM(K $CK(K,KT), P.L(K)*QINT(K));
  TABLE2(KT,'SUPPLY') = SUM(K $CK(K,KT), P.L(K)*QQ(K));
  DISPLAY "COMMODITY ACCOUNT IN VALUE TERMS",TABLE2;

* Table 3: Consumption and revenue by class

 PARAMETER TABLE3(NM,IT,KT);
  TABLE3('CONSUMPT.',IT,KT) = SUM(I $CI(I,IT), SUM(K $CK(K,KT),
                              P.L(K)*X.L(I,K)));
  TABLE3('ENDOWMENT',IT,KT) = SUM(I $CI(I,IT), SUM(F $CK(F,KT),
                              P.L(F)*OMEGA(I,F)));
  OPTION TABLE3:3:1:2;
  DISPLAY "CONSUMPTION AND REVENUE BY CLASS",TABLE3;

* Table 4: Total account by class

 CST.L(G) = SUM(K, P.L(K)*A(K,G))*Q.L(G)**(SCALE(G)-1);

 PARAMETER TABLE4(NMT,IT);
  TABLE4(NM,IT) = TABLE3(NM,IT,'TOTAL');
  TABLE4('MARKUPS',IT) = SUM(I $CI(I,IT),
                         SUM(G, (P.L(G)-CST.L(G))*Q.L(G)*MARKSH(I,G)));
  TABLE4('REVENUE',IT) = TABLE4('ENDOWMENT',IT) + TABLE4('MARKUPS',IT);
  OPTION TABLE4:3:1:1;
  DISPLAY "TOTAL ACCOUNT BY CLASS",TABLE4;

* Table 5: Value added by sector

 PARAMETER TABLE5(GT);
  TABLE5(GT) = SUM(G $ CG(G,GT), GDPS(G));
  TABLE5('HOUSEHOLD') = GDP - SUM(G,GDPS(G));
  TABLE5('NATIONAL') = GDP;
  OPTION TABLE5:3:0:1;
  DISPLAY "VALUE ADDED BY SECTOR",TABLE5;
