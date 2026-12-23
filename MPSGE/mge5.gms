*! title: AGE with tariffs, taxes, international trade in factors, regime switch
*! source: MCPLIB, keyzer/mge5
*! reference: Michiel A. Keyzer: AGE models of Ginsburgh and Keyzer (1997), The Structure of Applied General Equilibrium Models, in MPSGE form (comments below); Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of keyzer/mge5.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Michiel A. Keyzer: AGE models of Ginsburgh and Keyzer (1997), The Structure of Applied General Equilibrium Models, in MPSGE form (comments below).
* Unchanged apart from this header.
$ONTEXT
-----------------------------------------------------------------------------
AGE5: Tariffs, taxes, international trade in factors, regime switch
By M.A. Keyzer
-----------------------------------------------------------------------------
This is a national model under the small country assumption which combines
various features that often play a role in AGE-models: taxes and tariffs,
regime switch on trade and export quotas (see Chapter 5 of Ginsburgh &
Keyzer (1997): 'The structure of applied general equilibrium models'). The
main complication with respect to AGE4C is that due to the price wedges,
the accounting becomes more involved and error prone. Therefore, we check
the consistency of the accounts by computing the total accounting
discrepancy (the variable GAP in TABLE7).
-----------------------------------------------------------------------------
$OFFTEXT

*== Dollar control commands ==*
$TITLE AGE with tariffs, taxes, international trade in factors, regime switch
* suppress some print
$OFFSYMXREF
$OFFDOLLAR
$INLINECOM { }

*== 1. Declare and initialize sets ==*

 SET LABELS {to keep order}         / 'CONSUMPT.','CONS.SUB.', INPUT,
                                      'INP.SUB.', EXPORT, 'EXP.SUB.',
                                      AVAILABLE, SUPPLY, 'SUP.TAX', IMPORT,
                                      'IMP.TAX', IMBALANCE, PRICE, ENDOWMENT,
                                      FOOD, TEXTILE, FARMER, WORKER, EMPLOYER,
                                      HOUSEHOLD, EXPORTER, EXPORTS, IMPORTS,
                                      PRIVATE, GOVERNMENT, NATIONAL, 'GDP FC',
                                      'GDP MP', 'TRADEDEF.', SUBSIDIES,
                                      TRANSFERS, 'FOR.PROFIT', REVENUE,
                                      'UNC.INCOME'/

      IT     Consumer aggregates    / FARMER, WORKER, EMPLOYER, GOVERNMENT,
                                      PRIVATE, NATIONAL/
      I(IT)  Consumers              / FARMER, WORKER, EMPLOYER, GOVERNMENT/
      IP(I)  Private consumers      / FARMER, WORKER, EMPLOYER/
      IG(I)  Government             / GOVERNMENT /

      KT     Commodity aggregates   / FOOD, TEXTILE, LABOUR, EQUIPMENT,
                                      FUEL, MACH, TOTAL /
      K(KT)  Commodities            / FOOD, TEXTILE, LABOUR, EQUIPMENT,
                                      FUEL, MACH /

      G(K)   Goods                  / FOOD, TEXTILE /

      F(K)   Factors                / LABOUR, EQUIPMENT, FUEL, MACH /
      FT(F)  Tradeable factors      / FUEL, MACH /
      FNT(F) Nontradeable factors  / LABOUR, EQUIPMENT /
;
      ALIAS (G,GP);
      ALIAS (K,KP);

*== 2. Parameters and Tables ==*

 PARAMETERS
      A0(K,G)      input output constants
      A1(G)        input output substitution elasticities
      BETA(I,K)    budget shares
      COMMIT(I,K)  committed consumption
      OMEGA(I,F)   endowments
      OMEGTOT(F)   total endowments
      PE(FT)       export price
      PM(FT)       import price
      PNORM        price norm
      PROFW(I)     foreign profits
      PROFWE       trade surplus
      TAUC(K)      consumer tax rate
      TAUE(FT)     export tax rate
      TAUM(FT)     import tax rate
      TAUQ(G)      producer tax rate
      TAUT(I)      distribution of total taxes
      TAUV(K)      input tax rate
;

 TABLE A0(K,G) Input output coefficients

                FOOD   TEXTILE
 FOOD           0.0       0.0
 TEXTILE        0.0       0.0
 LABOUR          .3       3.4
 EQUIPMENT      0.1       1.0
 FUEL           1.0       1.0
 MACH           1.0       0.1
;

 PARAMETER A1(G) Input output substitution elasticities

               / FOOD .3, TEXTILE .2/
;

 TABLE BETA(I,K) Budget shares

                 FOOD   TEXTILE    LABOUR EQUIPMENT      FUEL      MACH
 FARMER          .461      .239      .130      .170
 WORKER          .532      .128      .180      .160
 EMPLOYER        .263      .137      .080      .420      .100
 GOVERNMENT                          .200      .800
 ;

 PARAMETER BETATOT(I);
 BETATOT(I) = SUM(K, BETA(I,K));
 DISPLAY BETATOT; {check adding up to unity}

 TABLE COMMIT(I,K) Committed consumption

                 FOOD     TEXTILE     MACH
 FARMER          0.00        0.00
 WORKER          0.00        0.00
 EMPLOYER        0.00        0.00
 GOVERNMENT     10.0        10.       5.00
 ;

 TABLE OMEGA(I,F) Factor endowments

               LABOUR   EQUIPMENT     FUEL     MACH
 FARMER       110.00       10.00      0.00     0.00
 WORKER        20.00       10.00      0.00     0.00
 EMPLOYER      10.00      120.00    110.00   210.00
 GOVERNMENT               100.00    100.00   200.00
;

* Total endowments
  OMEGTOT(F) = SUM(I,OMEGA(I,F));

* Price normalization
  PNORM = 10000.;

 PARAMETERS
 PE(FT) Export price  /FUEL   50., MACH  80./
 PM(FT) Import price  /FUEL  120., MACH 100./
 ;

 PARAMETERS PROFW(I) Foreign profits
 /
 FARMER         12.0
 WORKER          3.0
 EMPLOYER       10.0
 GOVERNMENT   1110.0/
;
 PROFWE = -SUM(I, PROFW(I));

 PARAMETERS TAUT(I) Distribution of taxes
 /
 FARMER          0.1
 WORKER          0.1
 EMPLOYER        0.1
 GOVERNMENT      1.0/

 PARAMETERS TAUC(K) Consumer tax rate
 /
 FOOD           0.10
 TEXTILE        0.20
 LABOUR         0.00
 EQUIPMENT      0.00
 FUEL           0.00
 MACH           0.00/

      TAUE(FT)     Export tax rate
 /
 FUEL           0.01
 MACH           0.01/

      TAUM(FT)     Import tax rate
 /
 FUEL           0.01
 MACH           0.02/

      TAUQ(G)      Producer tax rate
 /
 FOOD           0.02
 TEXTILE        0.02/

      TAUV(K)     Input tax rate
 /
 FOOD           0.00
 TEXTILE        0.00
 LABOUR         0.00
 EQUIPMENT      0.00
 FUEL          -0.10
 MACH           0.10/
;

*== 3. Variables, equations and model definition ==*

$ONTEXT

$MODEL:MGE5

$SECTORS:
	Q(G)	! Production
	E(FT)	! Factor exports
	M(FT)	! Factor imports
	CD(I)	! Consumer demand

$COMMODITIES:
	P(K)	! Output prices
	PC(I)	! Consumption prices
	PTAX	! Index of tax revenue
	PFX	! Real exchange rate 

$CONSUMERS:
	H(I)	! Household
	GOVT	! Public sector

$PROD:Q(G)	S:A1(G)
	O:P(G)	Q:1
	I:P(K)	Q:A0(K,G)  A:GOVT T:TAUV(K) T:(TAUQ(G)*(1+TAUV(K)))

$REPORT:
	V:D(K,G)	I:P(K)	PROD:Q(G)

$PROD:E(FT)
	O:PFX	Q:PE(FT)	A:GOVT T:TAUE(FT)
	I:P(FT)	Q:1

$PROD:M(FT)
	O:P(FT)	Q:1
	I:PFX	Q:PM(FT)	A:GOVT T:TAUM(FT)

$PROD:CD(I)  s:1
	O:PC(I)	Q:1
	I:P(K)	Q:BETA(I,K)	A:GOVT  T:TAUC(K)

$REPORT:
	V:C(I,K)    I:P(K)	PROD:CD(I)

$DEMAND:H(I) 
	E:P(F)	Q:OMEGA(I,F)
	E:P(K)	Q:(-COMMIT(I,K)*(1+TAUC(K)))
	E:PTAX	Q:TAUT(I)
	D:PC(I)

$DEMAND:GOVT
	E:P(K)	Q:(SUM(I, COMMIT(I,K)*TAUC(K)))
	D:PTAX

$OFFTEXT
$SYSINCLUDE mpsgeset MGE5

*== 4. computation of equilibrium ==*

*	Scale prices so that PFX remains larger than zero:

PM(FT) = PM(FT)/100;
PE(FT) = PE(FT)/100;

GOVT.FX = 100;

$INCLUDE MGE5.GEN
SOLVE MGE5 USING MCP;

*== 5. Accounting (post-optimal calculations) and reporting ==*

* Declare sets for mapping

 SET   CI(I,IT)

       GK(KT)                       / FOOD, TEXTILE, TOTAL /
       CK(K,KT)
       GT    Sectors                / FOOD, TEXTILE, HOUSEHOLD, NATIONAL /
       CG(G,GT)                     /FOOD.FOOD, TEXTILE.TEXTILE/

       NMT   Items                  /'CONSUMPT.', ENDOWMENT, TRANSFERS,
                                     'FOR.PROFIT', REVENUE, 'UNC.INCOME' /
       NM(NMT)                      /'CONSUMPT.', ENDOWMENT /
 ;

* Define correspondences

 CI(I,I) = YES;
 CI(I,'PRIVATE') = YES;
 CI('GOVERNMENT','PRIVATE') = NO;
 CI('GOVERNMENT','GOVERNMENT') = YES;
 CI(I,'NATIONAL') = YES;

 CK(K, 'TOTAL') = YES;
 CK(K,K) = YES;
 CG(G,'NATIONAL')= YES;

 PARAMETERS

  GDP            Total GDP
  GDPS(G)        Sectoral GDP

  PCLEAR(K)      Absolute level clearing price
  PCONS(K)       Consumer price
  PEXP(FT)       Border price exports
  PIMP(FT)       Border price exports
  PINT(K)        Input price
  PPROD(K)       Producer price

  QCONS(K)       Consumer demand by commodity
  QEXP(K)        Exported quantity by commodity
  QIMP(K)        Imported quantity by commodity
  QINT(K)        Intermediate demand quantity by commodity
  QQ(K)          Domestic availability by commodity

  SCONS(K)       Subsidy consumer price
  SEXP(FT)       Subsidy border price exports
  SIMP(FT)       Subsidy border price imports
  SINT(K)        Subsidy input price
  SPROD(G)       Subsidy producer price

  TCONS(K)       Tax consumer price
  TEXP(FT)       Tax border price exports
  TIMP(FT)       Tax border price imports
  TINT(K)        Tax input price
  TPROD(G)       Tax producer price

  TRANSFER(I)    Transfers;


* Prices

  PCLEAR(K)  = P.L(K)/PFX.L;

  PCONS(K) = PCLEAR(K)*(1+TAUC(K));
  SCONS(K) = MAX(PCLEAR(K) - PCONS(K), 0);
  TCONS(K) = MAX(PCONS(K) - PCLEAR(K), 0);

  PEXP(FT) = PCLEAR(FT);
  SEXP(FT) = MAX(PEXP(FT) - PE(FT), 0);
  TEXP(FT) = MAX(PE(FT) - PEXP(FT), 0);

  PIMP(FT) = PCLEAR(FT);
  SIMP(FT) = MAX(PM(FT) - PIMP(FT), 0);
  TIMP(FT) = MAX(PIMP(FT) - PM(FT), 0);

  PINT(K) = PCLEAR(K)*(1+TAUV(K));
  SINT(K) = MAX(PCLEAR(K)-PINT(K), 0);
  TINT(K) = MAX(PINT(K) - PCLEAR(K), 0);

  PPROD(G) = PCLEAR(G)/(1+TAUQ(G));
  SPROD(G) = MAX(PPROD(G) - PCLEAR(G), 0);
  TPROD(G) = MAX(PCLEAR(G) - PPROD(G), 0);

* Quantities

  QCONS(K) = SUM(I, C.L(I,K) + COMMIT(I,K));
  QEXP(FT) = E.L(FT);
  QIMP(FT) = M.L(FT);
  QINT(K) = SUM(G, D.L(K,G));
  QQ(F) = OMEGTOT(F);
  QQ(G) = Q.L(G);

* GDP

  GDP = SUM(F, PCLEAR(F)*OMEGTOT(F));
  GDPS(G) = PPROD(G)*QQ(G) - SUM(GP,PINT(GP)*D.L(GP,G))
                          - SUM(FT,PINT(FT)*D.L(FT,G));

  TRANSFER(I) = TAUT(I)*(PTAX.L/PFX.L);

* prepare tables

* Table 1: Commodity account in quantity terms

 PARAMETER TABLE1(K,*);
  TABLE1(K,'CONSUMPT.') = QCONS(K);
  TABLE1(K,'INPUT') = QINT(K);
  TABLE1(K,'EXPORT') = QEXP(K);
  TABLE1(K,'AVAILABLE') = QQ(K)+QIMP(K);
  TABLE1(K,'SUPPLY') = QQ(K);
  TABLE1(K,'IMPORT') = QIMP(K);
  TABLE1(K,'IMBALANCE') = QCONS(K)+QINT(K)+QEXP(K)- QQ(K)-QIMP(K);
  TABLE1(K,'PRICE') = PCLEAR(K);
  DISPLAY "COMMODITY ACCOUNT IN QUANTITY TERMS",TABLE1;

* Table 2: Commodity account in value terms

 PARAMETER TABLE2(KT,*);
  TABLE2(KT,'CONSUMPT.') = SUM(K $CK(K,KT), PCONS(K)*QCONS(K));
  TABLE2(KT,'CONS.SUB.') =  SUM(K $CK(K,KT), (SCONS(K)-TCONS(K))*QCONS(K));
  TABLE2(KT,'INPUT') = SUM(K $CK(K,KT), PINT(K)*QINT(K));
  TABLE2(KT,'INP.SUB.') = SUM(K $CK(K,KT), (SINT(K)-TINT(K))*QINT(K));
  TABLE2(KT,'EXPORT') = SUM(FT $CK(FT,KT), PE(FT)*QEXP(FT));
  TABLE2(KT,'EXP.SUB.') = SUM(FT $CK(FT,KT), (SEXP(FT)-TEXP(FT))*QEXP(FT));
  TABLE2(KT,'AVAILABLE') = SUM(K $CK(K,KT), PCLEAR(K)*(QQ(K)+QIMP(K)));
  TABLE2(KT,'SUPPLY') = SUM(K $CK(K,KT), PPROD(K)*QQ(K));
  TABLE2(KT,'SUP.TAX') = SUM(G $CK(G,KT), (TPROD(G)-SPROD(G))*QQ(G));
  TABLE2(KT,'IMPORT') = SUM(FT $CK(FT,KT), PM(FT)*QIMP(FT));
  TABLE2(KT,'IMP.TAX') = SUM(FT $CK(FT,KT), (TIMP(FT)-SIMP(FT))*QIMP(FT));
  DISPLAY "COMMODITY ACCOUNT IN VALUE TERMS",TABLE2;

* Table 3: Consumption and revenue by class

 PARAMETER TABLE3(NM,IT,KT);
  TABLE3('CONSUMPT.',IT,K) = SUM(I $CI(I,IT), PCONS(K)*C.L(I,K));
  TABLE3('ENDOWMENT',IT,F) = SUM(I $CI(I,IT), PCLEAR(F)*OMEGA(I,F));
  TABLE3('CONSUMPT.',IT,'TOTAL') = SUM(K, TABLE3('CONSUMPT.',IT,K));
  TABLE3('ENDOWMENT',IT,'TOTAL') = SUM(K, TABLE3('ENDOWMENT',IT,K));
  OPTION TABLE3:3:1:2;
  DISPLAY "CONSUMPTION AND REVENUE BY CLASS",TABLE3;

* Table 4: Total account by class

 PARAMETER TABLE4(NMT,IT);
  TABLE4(NM,IT) = TABLE3(NM,IT,'TOTAL');
  TABLE4('TRANSFERS',IT) = SUM(I $CI(I,IT), TRANSFER(I));
  TABLE4('FOR.PROFIT',IT) = SUM(I $CI(I,IT), PROFW(I));
  TABLE4('REVENUE',IT) = TABLE4('ENDOWMENT',IT) + TABLE4('TRANSFERS',IT)
                         + TABLE4('FOR.PROFIT',IT);
  TABLE4('UNC.INCOME',IT) = SUM(I $CI(I,IT), H.L(I));
  OPTION TABLE4:3:1:1;
  DISPLAY "TOTAL ACCOUNT BY CLASS",TABLE4;

* Table 5: Foreign account

 PARAMETER TABLE5(*,KT);
  TABLE5('EXPORTS',FT) = PE(FT)*QEXP(FT);
  TABLE5('IMPORTS',FT) = PM(FT)*QIMP(FT);
  TABLE5('EXPORTS','TOTAL') = SUM(FT, TABLE5('EXPORTS',FT));
  TABLE5('IMPORTS','TOTAL') = SUM(FT, TABLE5('IMPORTS',FT));
  DISPLAY "FOREIGN ACCOUNT",TABLE5;

* Table 6: Value added at factor cost

 PARAMETER TABLE6(GT);
  TABLE6(GT) = SUM(G $ CG(G,GT), GDPS(G));
  TABLE6('HOUSEHOLD') = GDP - SUM(G, GDPS(G));
  TABLE6('NATIONAL') = GDP;
  OPTION TABLE6:3:0:1;
  DISPLAY "VALUE ADDED AT FACTOR COST",TABLE6;

* Table 7: Macro economic indicators

 PARAMETER TABLE7(*), TRADEF, TAXIND, TTRANS;

  TAXIND = - TABLE2('TOTAL','CONS.SUB.') - TABLE2('TOTAL','INP.SUB.')
           - TABLE2('TOTAL','EXP.SUB.') + TABLE2('TOTAL','SUP.TAX')
           + TABLE2('TOTAL','IMP.TAX');
  TRADEF = TABLE5('IMPORTS','TOTAL') - TABLE5('EXPORTS','TOTAL');
  TTRANS = TABLE4('TRANSFERS','NATIONAL');
  TABLE7('GDP FC') = GDP;
  TABLE7('GDP MP') = GDP + TAXIND;
  TABLE7('TRADEDEF.') = TRADEF;
  TABLE7('SUBSIDIES') = -TAXIND;
  TABLE7('TRANSFERS') = TTRANS;
  TABLE7('** GAP **') = TTRANS - TAXIND;
  OPTION TABLE7:3:0:1;
  DISPLAY "AGGREGATES",TABLE7;
