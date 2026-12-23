*! title: Basic CGE Model (equations (3.18a-d))
*! source: MCPLIB, keyzer/mge3
*! reference: Michiel A. Keyzer: AGE models of Ginsburgh and Keyzer (1997), The Structure of Applied General Equilibrium Models, in MPSGE form (comments below); Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of keyzer/mge3.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Michiel A. Keyzer: AGE models of Ginsburgh and Keyzer (1997), The Structure of Applied General Equilibrium Models, in MPSGE form (comments below).
* Unchanged apart from this header.
$ONTEXT
-----------------------------------------------------------------------------
AGE3: Basic CGE-model
By M.A. Keyzer
-----------------------------------------------------------------------------
CGE-model for a competitive equilibrium in a closed economy without
government sector (see equations (3.18a-d) of Ginsburgh & Keyzer (1997):
'The structure of applied general equilibrium models').
-----------------------------------------------------------------------------
$OFFTEXT

$TITLE Basic CGE Model (equations (3.18a-d))
* suppress some print
$OFFSYMXREF
$OFFDOLLAR
$INLINECOM { }

*== 1. Declare and initialize sets ==*

 SET  IT    Consumer aggregates     / FARMERS, WORKERS, EMPLOYERS, NATIONAL /
      I(IT) Consumers               / FARMERS, WORKERS, EMPLOYERS /

      KT    Commodity aggregates    / FOOD, TEXTILE, LABOUR, EQUIPMENT, TOTAL /
      K(KT) Commodities             / FOOD, TEXTILE, LABOUR, EQUIPMENT /
      KN(K) Comm. excl. equipment   / FOOD, TEXTILE, LABOUR /

      G(K)  Goods                   / FOOD, TEXTILE /

      F(K)  Factors                 / LABOUR, EQUIPMENT /;

      ALIAS (G, GP);
      ALIAS (K, KP);

*== 2. Parameters and Tables ==*

  PARAMETERS
      A0(K,G)      input output constants
      BETA(I,K)    budget shares
      OMEGA(I,F)   endowments
      OMEGTOT(F)   total endowments
      PNORM        price norm
      SIGMA(G)     input output substitution elasticities;

 TABLE A0(K,G) Input output coefficients

                FOOD      TEXTILE
 FOOD            0.        .2
 TEXTILE        .1         .0
 LABOUR         .5         .29
 EQUIPMENT      .3         .5;

PARAMETER SIGMA(G) Input output substitution parameter

               / FOOD 2., TEXTILE .2/;

 TABLE BETA(I,K) Budget shares

                 FOOD     TEXTILE      LABOUR   EQUIPMENT
 FARMERS         .461        .239        .130        .170
 WORKERS         .532        .128        .180        .160
 EMPLOYERS       .263        .137        .080        .520;

 TABLE OMEGA(I,F) Factor endowments

               LABOUR   EQUIPMENT
 FARMERS         10.0        30.0
 WORKERS         20.0        0.0
 EMPLOYERS       10.0        20.0;

* Total endowments

  OMEGTOT(F) = SUM(I,OMEGA(I,F));

* Price norm

  PNORM = 100. ;

*	There is some confusion in the AGE3 formulation due to the 
*	structure of the cost function.  The problem is that the 
*	coefficients a0(kp,g) do not sum to unity.  For this reason,
*	in AGE3, the cost-minimizing demands at unit prices are
*	equal to abar(k,g) rather than a0(k,g):

parameter abar;  abar(k,g) = a0(k,g) * sum(kp, a0(kp,g))**(-sigma(g));

*== 3. Variables, equations and model definition ==*

$ontext

$model:mge3

$sectors:
	q(g)	! production activity level

$commodities:
	p(k)	! commodity price

$consumers:
	h(i)	! representative agent

$prod:q(g)  s:sigma(g)
	o:p(g)	q:1
	i:p(k)	q:abar(k,g)  

$report:
	v:d(k,g)	i:p(k)	prod:q(g)

$demand:h(i) s:1
	d:p(k)	q:beta(i,k)
	e:p(f)	q:omega(i,f)

$report:
	v:c(i,k)	d:p(k)	demand:h(i)

$offtext
$sysinclude mpsgeset mge3


*== 4. Computation of equilibrium ==*

$include MGE3.GEN
solve mge3 using mcp;

*	Scale equilibrium prices:

P.L(K) = P.L(K) * PNORM / SUM(F, OMEGTOT(F) * P.L(F));


*== 5. Accounting (post-optimal calculations) and reporting ==*

* Declare sets for mapping

  SET  GG         Sectors  / FOOD, TEXTILE, HOUSEHOLD, NATIONAL /

  CORR(GG,G) Map sector to goods
                           / FOOD.FOOD, TEXTILE.TEXTILE /

  NM         Items         /'CONSUMPT.', ENDOWMENT/
;
* Declare parameters (post-optimal variables)

 PARAMETERS
  GDP            TOTAL GDP
  GDPS(G)        SECTORAL GDP
  QCONS(K)       CONSUMER DEMAND BY COMMODITY
  QINT(K)        INTERMEDIATE DEMAND BY COMMODITY
  QQ(K)          PRODUCTION QUANTITY BY COMMODITY
;

*	These reporting assignments are  different from AGE3:

  QCONS(K) = SUM(I, C.L(I,K));
  QINT(K) = SUM(G, D.L(K,G));
  QQ(F) = OMEGTOT(F);
  QQ(G) = Q.L(G);
  GDP = SUM(K, P.L(K)*(QQ(K)-QINT(K)));
  GDPS(G) = P.L(G)*Q.L(G) - SUM(GP,P.L(GP)*D.L(GP,G));

* Prepare tables

* Table 1: Commodity account in quantity terms and equilibrium price

 PARAMETER TABLE1(K,*);
  TABLE1(K,'CONSUMPT.') = QCONS(K);
  TABLE1(K,'INPUT') = QINT(K);
  TABLE1(K,'SUPPLY') = QQ(K);
  TABLE1(K,'IMBALANCE') = QCONS(K)+QINT(K)-QQ(K);
  TABLE1(K,'PRICE') = P.L(K);
  DISPLAY "COMMODITY ACCOUNT IN QUANTITY TERMS",TABLE1;

* Table 2: Commodity account in value terms

 PARAMETER TABLE2(KT,*);
  TABLE2(K,'CONSUMPT.') = P.L(K)*QCONS(K);
  TABLE2(K,'INPUT') = P.L(K)*QINT(K);
  TABLE2(K,'SUPPLY') = P.L(K)*QQ(K);
  TABLE2('TOTAL','CONSUMPT.') = SUM(K, TABLE2(K,'CONSUMPT.'));
  TABLE2('TOTAL','INPUT') = SUM(K, TABLE2(K,'INPUT'));
  TABLE2('TOTAL','SUPPLY') = SUM(K, TABLE2(K,'SUPPLY'));
  DISPLAY "COMMODITY ACCOUNT IN VALUE TERMS",TABLE2;

* Table 3: Consumption and revenue by class

 PARAMETER TABLE3(NM,IT,KT);
  TABLE3('CONSUMPT.',I,K) = P.L(K)*C.L(I,K);
  TABLE3('ENDOWMENT',I,F) = P.L(F)*OMEGA(I,F);
  TABLE3('CONSUMPT.',I,'TOTAL') = SUM(K, TABLE3('CONSUMPT.',I,K));
  TABLE3('ENDOWMENT',I,'TOTAL') = SUM(K, TABLE3('ENDOWMENT',I,K));
  TABLE3('CONSUMPT.','NATIONAL',K) = SUM(I, TABLE3('CONSUMPT.',I,K));
  TABLE3('ENDOWMENT','NATIONAL',K) = SUM(I, TABLE3('ENDOWMENT',I,K));
  TABLE3('CONSUMPT.','NATIONAL','TOTAL')
        = SUM(I, TABLE3('CONSUMPT.',I,'TOTAL'));
  TABLE3('ENDOWMENT','NATIONAL','TOTAL')
        = SUM(I, TABLE3('ENDOWMENT',I,'TOTAL'));

* option with three decimals 1 index as row (NM), 2 as columns (IT,KT)

  OPTION TABLE3:3:1:2;
  DISPLAY "CONSUMPTION AND REVENUE BY CLASS",TABLE3;

* Table 4: Value added by sector

 PARAMETER TABLE4(GG);
  TABLE4(GG) = SUM(G $ CORR(GG,G), GDPS(G));
  TABLE4('HOUSEHOLD') = GDP - SUM(G,GDPS(G));
  TABLE4('NATIONAL') = GDP;
  OPTION TABLE4:3:0:1;
  DISPLAY "VALUE ADDED BY SECTOR",TABLE4;
