*! title: CGE with international trade and trade in factors
*! source: MCPLIB, keyzer/mge4b
*! reference: Michiel A. Keyzer: AGE models of Ginsburgh and Keyzer (1997), The Structure of Applied General Equilibrium Models, in MPSGE form (comments below); Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of keyzer/mge4b.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Michiel A. Keyzer: AGE models of Ginsburgh and Keyzer (1997), The Structure of Applied General Equilibrium Models, in MPSGE form (comments below).
* Unchanged apart from this header.
$ONTEXT
-----------------------------------------------------------------------------
notes:


-----------------------------------------------------------------------------

AGE4B: International trade in factors only
By M.A. Keyzer
-----------------------------------------------------------------------------
The specification follows the small country assumption (as in equations 5.21
or 5.22 of Ginsburgh & Keyzer (1996): 'The structure of applied general
equilibrium models') by taking the prices of the tradeable factors as given,
but we associate it with Chapter 4 of the same book, because there are no
taxes. Since for factors the export price is taken equal to the import
price, there is no regime switch when the market shifts between imports,
autarky, and exports. Hence, the formulation still fits within the (equality
constrained) CGE-framework. Note: the formulation does uses translated
instead of ordinary CES cost functions. For ordinary CES the slack on input
coefficients should be expressed in total quantity terms or in value terms.
-----------------------------------------------------------------------------
$OFFTEXT

*== Dollar control commands ==*
$TITLE CGE with international trade and trade in factors
* suppress some print
$OFFSYMXREF
$OFFDOLLAR
$INLINECOM { }

*== 1. Declare and initialize sets ==*

 SET  LABELS {to keep order}        / 'CONSUMPT.', INPUT, EXPORT, AVAILABLE,
                                      SUPPLY, IMPORT, IMBALANCE, PRICE,
                                      ENDOWMENT, FOOD, TEXTILE, FARMER,
                                      WORKER, EMPLOYER, HOUSEHOLD, EXPORTER, 
                                      EXPORTS, IMPORTS, NATIONAL/
   
      IT     Consumer aggregates    / FARMER, WORKER, EMPLOYER, EXPORTER, 
                                      NATIONAL /
      I(IT)  Consumers              / FARMER, WORKER, EMPLOYER, EXPORTER /      
      ID(I)  Dom. Consumers         / FARMER, WORKER, EMPLOYER/
      IE(I)  Exporter               / EXPORTER/ 

      KT     Commodity aggregates   / FOOD, TEXTILE, LABOUR, EQUIPMENT, 
                                      FUEL, MACH, EXPORTABLE, TOTAL / 
      K(KT)  Commodities            / FOOD, TEXTILE, LABOUR, EQUIPMENT, 
                                      FUEL, MACH, EXPORTABLE /   
      G(K)   Goods                  / FOOD, TEXTILE, EXPORTABLE / 
      F(K)   Factors                / LABOUR, EQUIPMENT, FUEL, MACH /
      FT(F)  Tradeable factors      / FUEL, MACH /
      FNT(F) Nontradeable factors   / LABOUR, EQUIPMENT / 

;

      ALIAS (G, GP);
      ALIAS (K, KP);

*== 2. Parameters and Tables ==*

 PARAMETERS
      A0(K,G)      input output constants
      A1(G)        input output substitution elasticities
      BETA(I,K)    budget shares
      OMEGA(ID,F)  endowments
      OMEGTOT(F)   total endowments
      PNORM        price norm
      PROFW(I)     foreign profits
      PW(FT)       trade price
;

 TABLE A0(K,G) Input output constants

                FOOD   TEXTILE EXPORTABLE
 FOOD           0.0       2.0        0.2
 TEXTILE        0.2       0.0        1.2
 LABOUR         2.3       3.4        1.0
 EQUIPMENT      3.0       1.0        7.1
 FUEL           1.0       3.0        1.1
 MACH           1.0       0.1        1.1
 EXPORTABLE           
;

PARAMETER A1(G) Input output substitution elasticities

              / FOOD .05, TEXTILE .2, EXPORTABLE .4/;

 TABLE BETA(I,K) Budget shares

                 FOOD   TEXTILE    LABOUR EQUIPMENT      FUEL      MACH
 FARMER          .461      .239      .130      .170      .000      .000              
 WORKER          .532      .128      .180      .160      .000      .000
 EMPLOYER        .263      .137      .080      .420      .100      .000
 EXPORTER        .000      .000      .000      .000      .200      .100
 
   +       EXPORTABLE 
 FARMER          .000
 WORKER          .000
 EMPLOYER        .000
 EXPORTER        .700
 ; 
  
 PARAMETER CHK, BETATOT(I), VAR(I);
 BETATOT(I) = SUM(K, BETA(I,K));
 VAR(I) = 1.;
 CHK = SUM(I $(BETATOT(I) NE 1.), VAR(I));
 
* perform check on budget shares
 DISPLAY $ (CHK NE 0 ) "*** ERROR: Budget shares DO NOT ADD UP TO UNITY";  

 TABLE COMMIT(I,K) Committed consumption

                 FOOD     TEXTILE  EXPORTABLE
 FARMER          0.50       0.10      0.00
 WORKER          0.30       0.10      0.00
 EMPLOYER        0.10       0.10      0.00
 EXPORTER        0.00       0.00      0.00 
 ;

 TABLE OMEGA(ID,F) Factor endowments

               LABOUR   EQUIPMENT   FUEL     MACH
 FARMER        10.00       20.00    0.00     0.00
 WORKER        30.00       11.00    0.00     0.00
 EMPLOYER      10.00       30.00   10.00    10.00
;

* Total endowments
  OMEGTOT(F) = SUM(ID,OMEGA(ID,F));

* Price normalization
  PNORM = 10000.;

 PARAMETERS PW(FT) Trade price
  /FUEL   10., MACH 30./
;

 PARAMETERS PROFW(I) Foreign profits 
 /
 FARMER          0.0
 WORKER          0.0
 EMPLOYER        0.0/
;
 PROFW('EXPORTER') = -SUM(ID, PROFW(ID));

 PARAMETER ZERO(FT) ;
 
 ZERO(FT) = 0 ;
 
*== 3. Variables, equations and model definition

$ontext

$MODEL:MGE4B

$SECTORS:
	Q(G)	! Production output
	E(FT)	! Factor exports
	M(FT)	! Factor imports

$COMMODITIES:
	P(K)	! Commodity prices

$CONSUMERS:
	H(ID)	! Domestic households

$PROD:Q(G)  s:0  d:A1(G)
	O:P(G)	Q:1
	I:P(K)	Q:A0(K,G)  
	I:P(K)	Q:(0.1*A0(K,G))  d:

$REPORT:
	V:D(K,G)	I:P(K)	PROD:Q(G)

$PROD:E(FT)
	O:P("EXPORTABLE")	Q:PW(FT)
	I:P(FT)			Q:1

$PROD:M(FT)
	O:P(FT)			Q:1
	I:P("EXPORTABLE")	Q:(PW(FT)+0.01)

$DEMAND:H(ID) s:1
	E:P(F)	Q:OMEGA(ID,F)	
	D:P(K)	Q:BETA(ID,K)

$REPORT:
	V:C(ID,K)	D:P(K)	DEMAND:H(ID)

$offtext
$SYSINCLUDE mpsgeset MGE4B


*== 4. Computation of equilibrium ==*

$INCLUDE MGE4B.GEN
SOLVE MGE4B USING MCP;

*== 5. Accounting (post-optimal calculations) and reporting ==*

* Declare sets for mapping

 SET  GT         Sectors aggregates / FOOD, TEXTILE, EXPORTER, HOUSEHOLD,
                                      NATIONAL /
      GG(GT)     Sectors            / FOOD, TEXTILE, EXPORTER/
      CORR(G,GG) Mapping of sectors to goods
                                    / FOOD.FOOD, TEXTILE.TEXTILE, 
                                      EXPORTABLE.EXPORTER /
      NM         Items              /'CONSUMPT.', ENDOWMENT /
;

 PARAMETERS

  GDP            Total GDP
  GDPS(G)        Sectoral GDP
  PABS(K)        Nominal price
  QCONS(K)       Consumer demand by commodity
  QEXP(K)        Exported quantity by commodity
  QIMP(K)        Imported quantity by commodity
  QINT(K)        Intermediate demand quantity by commodity
  QQ(K)          Domestic availability by commodity ;

  PABS(K)  = P.L(K) * PNORM / P.L("EXPORTABLE");
  QCONS(K) = SUM(ID, C.L(ID,K));
  QEXP("EXPORTABLE")  = Q.L("EXPORTABLE");
  QEXP(FT) = E.L(FT);
  QIMP(FT) = M.L(FT);
  QINT(K) = SUM(G, D.L(K,G));
  QQ(F) = OMEGTOT(F);
  QQ(G) = Q.L(G);
  GDP = SUM(F, PABS(F)*OMEGTOT(F));
  GDPS(G) = PABS(G)*QQ(G) - SUM(GP,PABS(GP)*D.L(GP,G))
                          - SUM(FT,PABS(FT)*D.L(FT,G)) ;

* Table 1: Commodity account in quantity terms

 PARAMETER TABLE1(K,*);
  TABLE1(K,'CONSUMPT.') = QCONS(K);
  TABLE1(K,'INPUT') = QINT(K);
  TABLE1(K,'EXPORT') = QEXP(K);
  TABLE1(K,'AVAILABLE') = QQ(K)+QIMP(K);
  TABLE1(K,'SUPPLY') = QQ(K);
  TABLE1(K,'IMPORT') = QIMP(K);
  TABLE1(K,'IMBALANCE') = QCONS(K)+QINT(K)+QEXP(K)- QQ(K)-QIMP(K);
  TABLE1(K,'PRICE') = PABS(K);
  DISPLAY "COMMODITY ACCOUNT IN QUANTITY TERMS",TABLE1;

* Table 2: Commodity account in value terms

 PARAMETER TABLE2(KT,*);
  TABLE2(K,'CONSUMPT.') = PABS(K)*QCONS(K);
  TABLE2(K,'INPUT') = PABS(K)*QINT(K);
  TABLE2(K,'EXPORT') = PABS(K)*QEXP(K);
  TABLE2(K,'AVAILABLE') = PABS(K)*(QQ(K)+QIMP(K));
  TABLE2(K,'SUPPLY') = PABS(K)*QQ(K);
  TABLE2(K,'IMPORT') = PABS(K)*QIMP(K);
  TABLE2('TOTAL','CONSUMPT.') = SUM(K, TABLE2(K,'CONSUMPT.'));
  TABLE2('TOTAL','INPUT') = SUM(K, TABLE2(K,'INPUT'));
  TABLE2('TOTAL','EXPORT') = SUM(K, TABLE2(K,'EXPORT'));
  TABLE2('TOTAL','AVAILABLE') = SUM(K, TABLE2(K,'AVAILABLE'));
  TABLE2('TOTAL','SUPPLY') = SUM(K, TABLE2(K,'SUPPLY'));  
  TABLE2('TOTAL','IMPORT') = SUM(K, TABLE2(K,'IMPORT'));  
  DISPLAY "COMMODITY ACCOUNT IN VALUE TERMS",TABLE2;
 
* Table 3: Consumption and revenue by class
 
 PARAMETER TABLE3(NM,IT,KT);
  TABLE3('CONSUMPT.',ID,K) = PABS(K)*C.L(ID,K);
  TABLE3('ENDOWMENT',ID,F) = PABS(F)*OMEGA(ID,F);
  TABLE3('CONSUMPT.',ID,'TOTAL') = SUM(K, TABLE3('CONSUMPT.',ID,K));
  TABLE3('ENDOWMENT',ID,'TOTAL') = SUM(K, TABLE3('ENDOWMENT',ID,K));
  TABLE3('CONSUMPT.','NATIONAL',K) = SUM(ID, TABLE3('CONSUMPT.',ID,K));
  TABLE3('ENDOWMENT','NATIONAL',K) = SUM(ID, TABLE3('ENDOWMENT',ID,K));
  TABLE3('CONSUMPT.','NATIONAL','TOTAL') 
        = SUM(ID, TABLE3('CONSUMPT.',ID,'TOTAL'));
  TABLE3('ENDOWMENT','NATIONAL','TOTAL') 
        = SUM(ID, TABLE3('ENDOWMENT',ID,'TOTAL'));
  OPTION TABLE3:3:1:2;
  DISPLAY "CONSUMPTION AND REVENUE BY CLASS",TABLE3;
 
* Table 4: Foreign account
 
 PARAMETER TABLE4(*,I,KT);   
  TABLE4('EXPORTS',IE,K) = PABS(K)*QEXP(K); 
  TABLE4('IMPORTS',IE,FT) = PABS(FT)*QIMP(FT);    
  TABLE4('EXPORTS',IE,'TOTAL') = SUM(K, TABLE4('EXPORTS',IE,K));    
  TABLE4('IMPORTS',IE,'TOTAL') = SUM(K, TABLE4('IMPORTS',IE,K));     
  DISPLAY "FOREIGN ACCOUNT",TABLE4;

* Table 5: Value added by sector

 PARAMETER TABLE5(GT);
  TABLE5(GG) = SUM(G $ CORR(G,GG), GDPS(G));
  TABLE5('HOUSEHOLD') = GDP - SUM(G,GDPS(G));
  TABLE5('NATIONAL') = GDP;
  OPTION TABLE5:3:0:1;
  DISPLAY "VALUE ADDED BY SECTOR",TABLE5;
