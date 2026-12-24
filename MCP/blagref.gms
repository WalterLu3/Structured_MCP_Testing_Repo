*! title: General Equilibrium Model for the world economy
*! source: MCPLIB, blagref/Blagrefb1
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of blagref/Blagrefb1.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: a world general equilibrium model with a Markowitz investment module (comments below).
* A recursive world model: each year an MCP (id3, module 1) and a Markowitz investment NLP
* (id3m2, module 2) are solved; when the MCP solve fails, the file solves it a second time.
* The MCP solves are the instances: the first solve, then one per year (with its second
* attempt),
* the file running as in MCPLIB up to the selected one, earlier solves (MCP and NLP) included.
* The NLP solves are part of the model and are not instances.
* The MCPLIB file goes on to year 24; the instances are the first solve and years 2 to 10.
* Commented out: the checks (aborts) on the solves, solver limits, selections and option
* files.
* Its include files are folded in: base98-17x3bis.gms, storini.txt, resladef.gms, resinit.gms,
* scalinglag.gms, resact.gms.
* Instances, selected with --run (default 1):
*   run=1  first solve (starting solution)
*   run=2  year 2
*   run=3  year 3
*   run=4  year 4
*   run=5  year 5
*   run=6  year 6
*   run=7  year 7
*   run=8  year 8
*   run=9  year 9
*   run=10  year 10
$if not set run $set run 1
$ifE (%run%<1)or(%run%>10) $abort --run must be between 1 and 10
scalar instance_ 'solves done (testing repository: --run selects the instance)' /0/;
$Title  General Equilibrium Model for the world economy
$ offsymlist
$ OFFSYMXREF


option limcol=0;
option limrow=30;
option decimals=8;


$onempty


$Ontext
This is the ID3 model of the world economy by CIRAD.

Although most of the programming recipes are derived from  computable general
equilibrium models, the present model is not 'general equilibrium', and could
be best described as a general disequilibrium model. In effect, the main
originality here is that production is determined ex ante from expected prices,
while actual prices, balancing supply and demand, are determined expost, at a
different time. In addition, because expected prices are subject to errors,
price risk is embbeded into the producers decision rules.

A second originality is with capital goods. Each piece of capital is production
specific, i.e. the capital made for producing wheat cannot be used to produce
oilseeds. This implies the necessity of a rule for allocating savings between
pieces of new capital: If I have 1 $ saved, shall I invest it as wheat or
oilseeds capital? Here, this decision is taken on the basis of a Markowitz
portfolio auxilary model, taking account of mean and variance of expected
returns from investment;

The model is thus a recursive system. For each year t two programming models
are solved:

ID3m1 (module 1) is the main model, determining production for
next year and equilibrium prices for this year.

ID3m2 (module 2) is the auxiliary Markowitz model of   investment.

$Offtext

Sets
     k sectoral assets
                       /
wheat
o-cereal
oilseeds
sugar
o-culture
lvstock
o-animals
milk
forest
ressource
foodind1
foodind2
foodind3
foodind4
wood
manufac
service
cash
                    /

     i(k)      sectors
                       /
wheat
o-cereal
oilseeds
sugar
o-culture
lvstock
o-animals
milk
forest
ressource
foodind1
foodind2
foodind3
foodind4
wood
manufac
service /


     ii(i)    agricultural  sectors
                                            /
wheat
o-cereal
oilseeds
sugar
o-culture
lvstock
o-animals
milk
forest
                         /

   asec(i)    agricultural sectors
                        /
wheat
o-cereal
oilseeds
sugar
o-culture
lvstock
o-animals
milk
forest
                         /
       psec(i)        processing  industry
*Notice :
*        foodind1 = meat processing industry
*        foodind2 = milk processing industry
*        foodind3 = sugar processing industry
*        foodind4 = other food industry
                         /

foodind1
foodind2
foodind3
foodind4
wood
manufac
                          /
         osec(i)      other
                       /
                         ressource    Fossil fuels electricity gas water
                         service      services
                        /


       AS              aggregate production sectors/
                         AGR
* all agricultural production activity
                         proces
* non food processing industry
                         indalim
* all food processing industry
                         bois
* wood related activity
                         man
* manpower for manufactures
                         ENR
* energy related activity
                         SERV
* service related activity
                         TOT
* all producing activity
                         /




 f      factor categories
                       /labunsk
* unskilled labour
                         labskil
* skilled labour
                         capital
                         land
                         nat-ress
* natural resources
                       /

Share(f,as)      /
* some factors - especialy unskilled labour - are mobile between subsets of
* sectors; Share(f,as) defines these subsets
labunsk.agr
labunsk.indalim
labunsk.bois
labunsk.man
labunsk.enr
labunsk.serv
Land.agr
nat-ress.agr
nat-ress.enr
/

     pf_en(f)  factor with endogeneous price
                       /
                         labunsk
                         labskil
                         capital
                         land
                         nat-ress
*

                                                /

     pf_ex(f)  factor with exogeneous price
                        /


 /

pf_lag(f)  factor with delayed return                       /
                         capital

                            /


pf_lag2(f)  factor with delayed return                       /

                            /
     rrtot      GTAP regions with TREG  /
* TREG means 'all regions'
UE
USA
RDM
TREG
/

     r(rrtot)     GTAP regions without TREG  /
UE
USA
RDM
/


    pgarant(i,r) guaranteed prices comodity  without production quotas  /
wheat.UE
lvstock.UE
o-cereal.UE
*wheat.usa
*lvstock.usa
/

iq(i,r)  guaranteed prices commodity with production quotas  /

milk.UE
sugar.UE
/
  pinterv(i,r) commodity subject to minimum price guarantee
/
wheat.usa
lvstock.usa
milk.USA
sugar.USA
o-cereal.USA
oilseeds.USA

/
 h      households
                     /
                      rich
                      poor
                     /

     t period
                     /t0*t99/


pfnonlag(f)     factors without delayed return
nonpgarant(i,r) commodity without price guarantee
nonpinterv(i,r) commodity without minimum guaranteed price
;

     Alias (i,j)
     Alias (j,jj)
     Alias (r, rr)
     Alias (r, rr2)
     Alias (h,hh)
     Alias(rrtot,rrtot2)
 ;
pfnonlag(f)=not pf_lag(f)          ;
nonpgarant(i,r) = not pgarant(i,r);
nonpinterv(i,r)= not pinterv(i,r);
* defines pfnonlag, etc.. as complement of pf_lag , etc...


* =========================    parameters for module 1
  Parameters
* =========================    production function  parameters
 ad(i,r)       Production function shift parameter
 ap(i,f,r)     CES added value function shift parameter
 app(i,r)      CES production function shift parameter
 Apr(f,i,r)    Ratio of production share parameter
 ava(i,r)      Value added coefficient
 delta (i,r)   Armington function share parameter
 deltao(i,r,rr) Armington function share parameter by country of origin
 deltap(i,r)   CES production function share parameter (Inputs - added-value)
 io(i,j,r)     Input-output coefficients

* ==================================== Armington functions parameters
* there are two stages of Armington functions:
*     - 1/ a composite good, which aggregates domestic and foreign commodities
*     - 2/ a foreign commodity aggregate, made of commodities from various
*          origins
* rhoc is related with first stage, while rhoco is with second stage
 rhoc(i,r)     Armington function exponent
 rhoco(i,r)    Armington function exponent  by country of origin
 rhop(i,r)     CES added value function exponent
 rhoprod(i,r)  CES production function exponent
 A(i,r,rr)     Ratio of Armington share parameter
 ac(i,r)       Armington function shift parameter
 aco(i,r)      Armington function shift parameter by country of origin

* ====================================  Consumption function parameters
 consmin(h,i,r) Minimum consumption of good i (LES)
 conspar(h,i,r) Parameter of LES consumption function
 endow (f,h,r)  Factor endowment by household
 gles(i,r)      Government consumption shares
 mps(h,r)       Saving propensity
 rev(h,r)       Households incomes

*   =================================== Prices and price related parameters
 pexp(i,r)     Expected price
 pind(r)       Price index
 perminc(h,r)  Permanent income
 pinp(i,r)     Input prices
 pitvn(i,r)    Intervention price for minimum guaranteed price commodity
 pr(i,r)       Producer's risk premium


*  =====================================taxes  and flat rates
  st(r)         Ratio stock of capital over capital services flow by sector
  tc (i,r)      Consumption tax rates
  tcg(i,r)      Government consumption tax rates
  te(i,r,rr)    Export duty rates region r from region rr
  tf (f,r)      Factor tax
  tinv(i,r)     Taxes on investment
  tm(i,r,rr)    Tax on import by origin
  to(i,r)       Output tax rates
  ti(i,j,r)     Input tax rates
  alph(r)       Transport margin distribution
  Tmarg(i,r,rr) Transportation cost index for commodity i from rr to r

*  ========================================= others
 xfactor (f,i,r)   Factor availability
 epsi(i,r)       Small quantity

* ==========================================  initial data
* All names terminated by "0" are related to year zero
 cint0(i,j,r) Quantity of commodity i used by activity j in country r year 0
 deltao0(i,r,rr)       value of deltao parameter (not in use)
 duty0(r)              duty   revenue year 0
 factor0(f,i,r)        Q. of fact. f used yr 0 in r for prod. i (no quotas)
 factor0_Q(f,i,r)      Q. of fact. f used yr 0 in r for prod. i (quotas)
 govdem0(i,r)          Government consumption of commodity i  in region r yr 0
 govsav0(r)            Government saving   in region r yr 0
 gr0(r)                Government revenue  in region r yr 0
 hhdem0(h,i,r)         Household h  consumption of commodity i region r  yr0
 hhsav0(h,r)           Household h saving  in region r  year 0
 inves0(r)             initial investment  year 0
 inte0(i,r)            Aggregate input demand by prod. i in r yr 0 (No Quot.)
 inte0_Q(i,r)          Aggregate input demand by prod . i in r yr 0 ( quotas)
 lambda0(f,i,r)        Shadow price for factor f allocated to commodity i yr 0
 lambda_Q0(i,r)        Shadow price for quota for commodity i year 0
 m0(i,r,rr)            Region r imports of commodity i  from region rr yr 0
 p0(i,r)               Demand price for composite goods i in region r yr 0
 pd0(i,r)              Domestic good price  of commodity i in region r yr 0
 pfactor0(f,i,r)       Av. return from factor f allocated to prod. i in r yr 0
 pint0(i,r)            Intermediate input price of commodity i region r yr 0
 pm0(i,r)              Domestic price of imports  for commodity i in r  yr 0
 pmo0(i,r,rr)          Dom. price of commodity i imported in  r from  rr yr 0
 pva0(i,r)             value added price of commodity i in region r year 0
 qd(i)                 Dummy variable for computing ad(i)
 Rpfactor0(f,i,r)      Observed return of fact. f allocated to prod. i in r yr 0
 saving0(r)            Total saving in region r year 0
 tariff0(r)            Tariff  for region r year 0
 tradbal0(r)           External trade  balance of region r year 0
 va0(i,r)              Value added of com. i in region r year 0 (no quotas)
 va0_Q(i,r)            Value added of com. i (quota) region r  year 0
 varprof0(i,r)         Variance of capital allocated to commodity i in region r
 x0(i,r)               Volume of composite good i supply  in region r  year 0
 xd0(i,r)              Vol. of dom. output for com. i (not quota)  in  r  yr 0
 xd0_Q(i,r)            Vol. of dom. output for com. i (quota)  in  r  yr 0
 xm0(i,r)              volume of imports of commodity i in region r year 0
 xxd0(i,r)             Vol. of domestic sales of commodity i in r  year 0
 Y0(h,r)               Households h income  in region r  year 0
;
* =============================================parameters for module 2   :

parameters
assetm_1(k,r)       Level of asset k  bought last period from module 1 region r
avers(r)            Relative risk aversion of investors  in region r
avprod(i,r)         Relative risk aversion for firms producing i in region r
depr(i,r)           Depreciation rate for capital producing i in region r                             (unity)
exprof(k,r)         Expected profit in sector k region r as a result of module 1
hhsavm_1(h,r)       Household saving    (calculated in module 1)
imat(i,r)           Capital composition matrix
kio(i)              Shares of investment by sector
ms(r)               Money supply in region r
profit(k,r)         Profit rate for sector k in region r
proft_10(k,r)       Profit rate for sector k in region r year 0
tradbalm_1(r)       Trade balance  (calculated in module 1)
varer(r,rr)         Variance of exchange rate between r and rr currencies
varp(i,r)           Expected price variance for commodity i in region r
varprof(k,r)        Expected profit variance for sector k region r
w(i,r)              Average wealth of firm producing i in region r
avprod(i,r)         Risk aversion for firm producing i ine region r
forsave(r)          Foreign saving accruing to country r coming from rr
Inves(r)            Total investment in country r

;

* ======================================Other basic parameters :

parameter Popgrowth(h,r)  Population growth ;
popgrowth(h,'UE') = 0.2/100;
popgrowth(h,'USA') = 0.8/100;
popgrowth(h,'RDM') = 1.4/100;
* of course, these rates are hypothetic
parameter Labgrowth(r)    Labour force rate of growth ;
Labgrowth('UE') = 0.4/100 ;
Labgrowth('USA') = 1.5/100 ;
Labgrowth('RDM') = 1.6/100 ;

* ===============================================greenhouse effect
* ( for futur developments )
Parameter em(i,r)  quantity of green house gas emission per output unit ;
em(i,r) = 0;
Parameter Em_Quota(r) emission quota for r country;
EM_quota(r) = 2;


* ==================================Parameters for keeping record of results :
* In general they are  indexed by t, and are determined within a loop over t.
* in this case, names begin by "T"
* Those not t indexed are only for programming convenience, and redefined each
* year


parameter
QRDM(t,i)        Overall  quantity of commodity i world level
PRDM(t,i)        Price of commodity i world level
PRDMdefl(t,i)    Deflated price of commodity i world level
StockRDM(t,i)    Public storage world level
quotRDM(t,i)     Production of commodity i under  quotas RDM
QEU(t,i)         Production of commodity i in Europe  each year
PEU(t,i)         Price of commodity i in Europe
PEUdefl(t,i)     Deflated price of commodity i in Europe
StockEU(t,i)     Public storage in Europe
quotEU(t,i)      European under quota production
QUSA(t,i)        US production for commodity i year t
PUSA(t,i)        US price for commodity i year t
PUSAdefl(t,i)    Deflated US price for commodity i year t
StockUSA(t,i)    Public US storage for commodity i year t
quotUSA(t,i)     US under quota production
depgov(r)        Government expenses  region r
Rduty(r)         Government receipts from duties region r
Rtariff(r)       Government receipts from tariffs region r
incrK(i,r)       Increase in i specific capital region r
valcap(r)        Value of capital region r
Tvarp(i,r,t)     Variance of prices by commodity and year
rkdepr(i,r)      (deflated) value of capital depreciation current year
Trkdepr(i,r,t)   (deflated) value of capital dep. by commodity region and year
Tpind(r,t)       General price index by region and  year
rk(i,r)          (deflated) rate of return for capital commodity i region r
Tincrk(i,r,t)    percent growth of capital with respect to previous year
incrk0 (i,r)     percent growth with respect to year 0 current year
Tincrk0(i,r,t)   percent growth with respect to year 0 for each year
* associated with module 1
Ttradbal(r,t)    external trade balance for region r each year
THHsav(h,r,t)    Households savings
Tpd(i,r,t)       domestic price storage vector
Tpfactor(f,i,r,t) Specific commodity i region r factor f price each year
Txdt_1(i,r,t)    Production commodity i region r  previous year each year
Tlambda (f,i,r,t) Shadow price of com. i specific factor f in  r each year
Tp(i,r,t)        Composite good price   in region r this year each year
Tpt_1(i,r,t)     Composite good price   in region r last year each year
Tpmo(i,r,rr,t)   Price in $ of good i  in region RR and imported by r each year
Tx(i,r,t)        Domestic output sector i (without quotas) region r each year
Txd(i,r,t)       Domestic output by sector all sectors   each year
Txd_Q(i,r,t)     Domestic output by sector  under quotas region r each year
Timp(i,r,rr,t)   Imports of com. i in  r by country of origin rr each year
Tint(i,r,t)      Value of com. i  input aggregate for region r  each year
Tpint(i,r,t)     Cost of com. i  input aggregate for region r each year
Tfactor(f,i,r,t) Com. i specific factor f availability each year in r (no quot.)
Tfactor_Q(f,i,r,t)  Com. i specific factor f availability each year in r (quot.)
Thhdem(h,i,r,t)  Yearly final demand of com. i for cons. by household h in r
Ty(h,r,t)        Private gdp accruing to household h in region r each year
elasprix(i,i,r,t) Own-price elasticity of private demand
elascross(i,j,r,t) Cross- price elasticity of private demand
Texprof(k,r,t)   Expectations on investment rate of return
Tsavt_1(h,r,t)   Precautionary savings used for next period consumption
Tsava(h,r,t)     Saving available for precaution
TU(h,r,t)        Utility level reached by household h  region r each year
TVA1(r,t)        Value added in agriculture  region r each year
TVA2(r,t)        Value added in industry region r each year
TVA3(r,t)        Value in services region r each year
Tvarprof(k,r,t)  Expected variance of investment rate of return each year
Texp(i,r,t)      Exports  of commodity i from region r each year
Tgr(r,t)         Region r government income  each year
Tduty(r,t)       Region r duty receipts each year
Ttarif(r,t)      Region r tariff receipts each year
Kdepr(i,r)       Region r capital depreciation each year
Tinterv          Intervention level each year
Ty1(h,r,t)       Household h income from labunsk
Ty2(h,r,t)       Household h income from labskil
Ty3(h,r,t)       Household h income from land each year
Ty4(h,r,t)       Household h income from nat-ress region r  each year
Ty5(h,r,t)       Household h expected income from capital
Ty6(h,r,t)       Household h income from capital before intervention
Ty7(h,r,t)       Household h income from capital after  goverment intervention
totdepr(r)       Current year total value of capital depreciation for region r
invcost(r)       Current year total value of investment cost for region r
valinves(r)      Current year value of investment for region r (cur. prices)
invshare(i,r)    Cur. year share of investment accruing to com. i  capital
deprshare(i,r)   Cur. year share of com. i  capital in  capital depreciation

* module 2

Tasset(k,r,t)    asset k for region r time t
TB(h,r,t)        borrowing (not used presently. Future use envisaged )
Ter(r,t)         Rate of exchange (not used presently. Future use envisaged )
Tforloan(h,r,rr,t)  Foreign investment (Future use envisaged)
Tir(r,t)         Rate of interest (Future use envisaged )
           ;
* ================================== model definition  parameters
* calculated at the end of each period  :
parameters

 ert_1(r)             Exchange rates  previous year
* this parameter for future developments . Presently set to 1 everywhere
 invt_1 (i,r)         Investment demand for each sector from previous year
 pect_1(i,r)          Expected price (certainty equivalent)for next period  commodity i region r

 proft_1(i,r)         Last yr profit rate   commodity i region r
 pt_1(i,r)            Expected price (certainty equivalent) commodity i region r
 savt_1(h,r)          Saving not invested household h region r previous year
 sava(h,r)            Precautional savings household h region r current year
 xdt_1 (i,r)          Production previous year
 xdt_Qt_1             Production under quotas  previous year
 yft_1(f,h,r)         Income from capital rental rate previous year
 ygovt_1(r)           Government income from previous year taxes
 Rintcons(i,r,t)      (deflated) value of interm. inputs aggregate  each year
 Rfactcost(i,r,t)     (deflated) cost in production factor each year
 Rprodval(i,r,t)      (deflated)   value of production each year
 Rpfactor(pf_lag,i,r,t) (deflated) value of com i in r factor price each year
 Rreturn(i,r,t)       (deflated) return from  com. i  capital each yr in r
;





* parameters  and initial data for module 1

Table zz(*,i) miscellaneous parameters and initial data  (module1)
          wheat  o-cereal  oilseeds  sugar  o-culture lvstock  o-animals  milk  forest  ressource

pfactor0   1       1         1        1         1        1       1         1      1         1
pd0        1       1         1        1         1        1       1         1      1         1
p0         1       1         1        1         1        1       1         1      1         1
rhoc       2.2     2.2       2.2      2.2       2.2      2.8     2.8       2.2    2.8       2.8
rhoco      4.4     4.4      4.4       4.4       4.4      5.6     5.6       4.4    5.6       5.6
rhop       0.24    0.24     0.24      0.24      0.24     0.24    0.22      0.24   0.2       0.74
rhoprod    0.8     0.8      0.8       0.8       0.8      1.2     1.2       0.8    0.5       0.5

+          foodind1    foodind2   foodind3   Foodind4  wood  manufac    service

pfactor0      1           1           1         1        1      1          1
pd0           1           1           1         1        1      1          1
p0            1           1           1         1        1      1          1
rhoc          2.2         2.2         2.2       2.5      2.80   2.7        1.9
rhoco         4.4         4.4         4.4       4.9      5.60   6.0        3.8
rhop          1.12        1.12        1.12      1.12     1.26   1.29       1.38
rhoprod       0.5         0.5         0.5       0.5      0.5    0.5        0.5
          ;


Table stcapal(r,i)
          wheat       oilseeds    sugar       lvstock      milk       forest       ressource     foodind1      foodind2     foodind3
UE      28645.373    17925.030   9507.962    48765.058    74848.006  102112.444    474147.044     71670.307    81505.570    24475.969
USA     17500.607    31810.770   4856.692    27426.431    10801.065   31962.247    498699.767     18233.558    27591.461     1593.542
RDM    102880.929   112993.031  67692.767   132255.098   162808.289  327288.671    2702448.829   148254.063   131301.541    70234.371
+
         foodind4         wood        manufac     service        o-cereal      o-culture     o-animals
UE     459450.384     89567.736    2996592.653   7442273.180    29577.311      150999.890    105578.081
USA    344733.053    102210.913    2004629.706  13908880.797    65700.410      103132.748     17432.233
RDM   1204201.366    265528.158    9347581.402  24138398.584   289480.165      750137.812    381473.924
;

* ========================================= include data files
* --- begin base98-17x3bis.gms (folded in from the MCPLIB file)


$onlisting
Parameter OUT(I,J,RRTOT) /
$offlisting
wheat       .wheat       .rdm         70414.4050792000
wheat       .wheat       .UE          21752.3578418157
wheat       .wheat       .USA         9989.3591102219
wheat       .wheat       .TREG        883.3418285150
wheat       .oilseeds    .rdm         0.0000000000
wheat       .oilseeds    .UE          0.0000000000
wheat       .oilseeds    .USA         0.0000000000
wheat       .oilseeds    .TREG        0.0000000000
wheat       .sugar       .rdm         0.0000000000
wheat       .sugar       .UE          0.0000000000
wheat       .sugar       .USA         0.0000000000
wheat       .sugar       .TREG        0.0000000000
wheat       .lvstock     .rdm         0.0000000000
wheat       .lvstock     .UE          0.0000000000
wheat       .lvstock     .USA         0.0000000000
wheat       .lvstock     .TREG        0.0000000000
wheat       .milk        .rdm         0.0000000000
wheat       .milk        .UE          0.0000000000
wheat       .milk        .USA         0.0000000000
wheat       .milk        .TREG        0.0000000000
wheat       .forest      .rdm         0.0000000000
wheat       .forest      .UE          0.0000000000
wheat       .forest      .USA         0.0000000000
wheat       .forest      .TREG        0.0000000000
wheat       .ressource   .rdm         0.0000000000
wheat       .ressource   .UE          0.0000000000
wheat       .ressource   .USA         0.0000000000
wheat       .ressource   .TREG        0.0000000000
wheat       .foodind1    .rdm         0.0000000000
wheat       .foodind1    .UE          0.0000000000
wheat       .foodind1    .USA         0.0000000000
wheat       .foodind1    .TREG        0.0000000000
wheat       .foodind2    .rdm         0.0000000000
wheat       .foodind2    .UE          0.0000000000
wheat       .foodind2    .USA         0.0000000000
wheat       .foodind2    .TREG        0.0000000000
wheat       .foodind3    .rdm         0.0000000000
wheat       .foodind3    .UE          0.0000000000
wheat       .foodind3    .USA         0.0000000000
wheat       .foodind3    .TREG        0.0000000000
wheat       .foodind4    .rdm         0.0000000000
wheat       .foodind4    .UE          0.0000000000
wheat       .foodind4    .USA         0.0000000000
wheat       .foodind4    .TREG        0.0000000000
wheat       .wood        .rdm         0.0000000000
wheat       .wood        .UE          0.0000000000
wheat       .wood        .USA         0.0000000000
wheat       .wood        .TREG        0.0000000000
wheat       .manufac     .rdm         0.0000000000
wheat       .manufac     .UE          0.0000000000
wheat       .manufac     .USA         0.0000000000
wheat       .manufac     .TREG        0.0000000000
wheat       .service     .rdm         0.0000000000
wheat       .service     .UE          0.0000000000
wheat       .service     .USA         0.0000000000
wheat       .service     .TREG        0.0000000000
wheat       .o-cereal    .rdm         0.0000000000
wheat       .o-cereal    .UE          0.0000000000
wheat       .o-cereal    .USA         0.0000000000
wheat       .o-cereal    .TREG        0.0000000000
wheat       .o-culture   .rdm         0.0000000000
wheat       .o-culture   .UE          0.0000000000
wheat       .o-culture   .USA         0.0000000000
wheat       .o-culture   .TREG        0.0000000000
wheat       .o-animals   .rdm         0.0000000000
wheat       .o-animals   .UE          0.0000000000
wheat       .o-animals   .USA         0.0000000000
wheat       .o-animals   .TREG        0.0000000000
oilseeds    .wheat       .rdm         0.0000000000
oilseeds    .wheat       .UE          0.0000000000
oilseeds    .wheat       .USA         0.0000000000
oilseeds    .wheat       .TREG        0.0000000000
oilseeds    .oilseeds    .rdm         62147.6111594000
oilseeds    .oilseeds    .UE          11510.7789326955
oilseeds    .oilseeds    .USA         19929.3067700886
oilseeds    .oilseeds    .TREG        1398.7735513900
oilseeds    .sugar       .rdm         0.0000000000
oilseeds    .sugar       .UE          0.0000000000
oilseeds    .sugar       .USA         0.0000000000
oilseeds    .sugar       .TREG        0.0000000000
oilseeds    .lvstock     .rdm         0.0000000000
oilseeds    .lvstock     .UE          0.0000000000
oilseeds    .lvstock     .USA         0.0000000000
oilseeds    .lvstock     .TREG        0.0000000000
oilseeds    .milk        .rdm         0.0000000000
oilseeds    .milk        .UE          0.0000000000
oilseeds    .milk        .USA         0.0000000000
oilseeds    .milk        .TREG        0.0000000000
oilseeds    .forest      .rdm         0.0000000000
oilseeds    .forest      .UE          0.0000000000
oilseeds    .forest      .USA         0.0000000000
oilseeds    .forest      .TREG        0.0000000000
oilseeds    .ressource   .rdm         0.0000000000
oilseeds    .ressource   .UE          0.0000000000
oilseeds    .ressource   .USA         0.0000000000
oilseeds    .ressource   .TREG        0.0000000000
oilseeds    .foodind1    .rdm         0.0000000000
oilseeds    .foodind1    .UE          0.0000000000
oilseeds    .foodind1    .USA         0.0000000000
oilseeds    .foodind1    .TREG        0.0000000000
oilseeds    .foodind2    .rdm         0.0000000000
oilseeds    .foodind2    .UE          0.0000000000
oilseeds    .foodind2    .USA         0.0000000000
oilseeds    .foodind2    .TREG        0.0000000000
oilseeds    .foodind3    .rdm         0.0000000000
oilseeds    .foodind3    .UE          0.0000000000
oilseeds    .foodind3    .USA         0.0000000000
oilseeds    .foodind3    .TREG        0.0000000000
oilseeds    .foodind4    .rdm         0.0000000000
oilseeds    .foodind4    .UE          0.0000000000
oilseeds    .foodind4    .USA         0.0000000000
oilseeds    .foodind4    .TREG        0.0000000000
oilseeds    .wood        .rdm         0.0000000000
oilseeds    .wood        .UE          0.0000000000
oilseeds    .wood        .USA         0.0000000000
oilseeds    .wood        .TREG        0.0000000000
oilseeds    .manufac     .rdm         0.0000000000
oilseeds    .manufac     .UE          0.0000000000
oilseeds    .manufac     .USA         0.0000000000
oilseeds    .manufac     .TREG        0.0000000000
oilseeds    .service     .rdm         0.0000000000
oilseeds    .service     .UE          0.0000000000
oilseeds    .service     .USA         0.0000000000
oilseeds    .service     .TREG        0.0000000000
oilseeds    .o-cereal    .rdm         0.0000000000
oilseeds    .o-cereal    .UE          0.0000000000
oilseeds    .o-cereal    .USA         0.0000000000
oilseeds    .o-cereal    .TREG        0.0000000000
oilseeds    .o-culture   .rdm         0.0000000000
oilseeds    .o-culture   .UE          0.0000000000
oilseeds    .o-culture   .USA         0.0000000000
oilseeds    .o-culture   .TREG        0.0000000000
oilseeds    .o-animals   .rdm         0.0000000000
oilseeds    .o-animals   .UE          0.0000000000
oilseeds    .o-animals   .USA         0.0000000000
oilseeds    .o-animals   .TREG        0.0000000000
sugar       .wheat       .rdm         0.0000000000
sugar       .wheat       .UE          0.0000000000
sugar       .wheat       .USA         0.0000000000
sugar       .wheat       .TREG        0.0000000000
sugar       .oilseeds    .rdm         0.0000000000
sugar       .oilseeds    .UE          0.0000000000
sugar       .oilseeds    .USA         0.0000000000
sugar       .oilseeds    .TREG        0.0000000000
sugar       .sugar       .rdm         38308.3792994700
sugar       .sugar       .UE          7320.4839837700
sugar       .sugar       .USA         2486.2176259022
sugar       .sugar       .TREG        2.4797724560
sugar       .lvstock     .rdm         0.0000000000
sugar       .lvstock     .UE          0.0000000000
sugar       .lvstock     .USA         0.0000000000
sugar       .lvstock     .TREG        0.0000000000
sugar       .milk        .rdm         0.0000000000
sugar       .milk        .UE          0.0000000000
sugar       .milk        .USA         0.0000000000
sugar       .milk        .TREG        0.0000000000
sugar       .forest      .rdm         0.0000000000
sugar       .forest      .UE          0.0000000000
sugar       .forest      .USA         0.0000000000
sugar       .forest      .TREG        0.0000000000
sugar       .ressource   .rdm         0.0000000000
sugar       .ressource   .UE          0.0000000000
sugar       .ressource   .USA         0.0000000000
sugar       .ressource   .TREG        0.0000000000
sugar       .foodind1    .rdm         0.0000000000
sugar       .foodind1    .UE          0.0000000000
sugar       .foodind1    .USA         0.0000000000
sugar       .foodind1    .TREG        0.0000000000
sugar       .foodind2    .rdm         0.0000000000
sugar       .foodind2    .UE          0.0000000000
sugar       .foodind2    .USA         0.0000000000
sugar       .foodind2    .TREG        0.0000000000
sugar       .foodind3    .rdm         0.0000000000
sugar       .foodind3    .UE          0.0000000000
sugar       .foodind3    .USA         0.0000000000
sugar       .foodind3    .TREG        0.0000000000
sugar       .foodind4    .rdm         0.0000000000
sugar       .foodind4    .UE          0.0000000000
sugar       .foodind4    .USA         0.0000000000
sugar       .foodind4    .TREG        0.0000000000
sugar       .wood        .rdm         0.0000000000
sugar       .wood        .UE          0.0000000000
sugar       .wood        .USA         0.0000000000
sugar       .wood        .TREG        0.0000000000
sugar       .manufac     .rdm         0.0000000000
sugar       .manufac     .UE          0.0000000000
sugar       .manufac     .USA         0.0000000000
sugar       .manufac     .TREG        0.0000000000
sugar       .service     .rdm         0.0000000000
sugar       .service     .UE          0.0000000000
sugar       .service     .USA         0.0000000000
sugar       .service     .TREG        0.0000000000
sugar       .o-cereal    .rdm         0.0000000000
sugar       .o-cereal    .UE          0.0000000000
sugar       .o-cereal    .USA         0.0000000000
sugar       .o-cereal    .TREG        0.0000000000
sugar       .o-culture   .rdm         0.0000000000
sugar       .o-culture   .UE          0.0000000000
sugar       .o-culture   .USA         0.0000000000
sugar       .o-culture   .TREG        0.0000000000
sugar       .o-animals   .rdm         0.0000000000
sugar       .o-animals   .UE          0.0000000000
sugar       .o-animals   .USA         0.0000000000
sugar       .o-animals   .TREG        0.0000000000
lvstock     .wheat       .rdm         0.0000000000
lvstock     .wheat       .UE          0.0000000000
lvstock     .wheat       .USA         0.0000000000
lvstock     .wheat       .TREG        0.0000000000
lvstock     .oilseeds    .rdm         0.0000000000
lvstock     .oilseeds    .UE          0.0000000000
lvstock     .oilseeds    .USA         0.0000000000
lvstock     .oilseeds    .TREG        0.0000000000
lvstock     .sugar       .rdm         0.0000000000
lvstock     .sugar       .UE          0.0000000000
lvstock     .sugar       .USA         0.0000000000
lvstock     .sugar       .TREG        0.0000000000
lvstock     .lvstock     .rdm         92836.4896111000
lvstock     .lvstock     .UE          52261.5289323095
lvstock     .lvstock     .USA         59970.4467837390
lvstock     .lvstock     .TREG        195.6905680000
lvstock     .milk        .rdm         0.0000000000
lvstock     .milk        .UE          0.0000000000
lvstock     .milk        .USA         0.0000000000
lvstock     .milk        .TREG        0.0000000000
lvstock     .forest      .rdm         0.0000000000
lvstock     .forest      .UE          0.0000000000
lvstock     .forest      .USA         0.0000000000
lvstock     .forest      .TREG        0.0000000000
lvstock     .ressource   .rdm         0.0000000000
lvstock     .ressource   .UE          0.0000000000
lvstock     .ressource   .USA         0.0000000000
lvstock     .ressource   .TREG        0.0000000000
lvstock     .foodind1    .rdm         0.0000000000
lvstock     .foodind1    .UE          0.0000000000
lvstock     .foodind1    .USA         0.0000000000
lvstock     .foodind1    .TREG        0.0000000000
lvstock     .foodind2    .rdm         0.0000000000
lvstock     .foodind2    .UE          0.0000000000
lvstock     .foodind2    .USA         0.0000000000
lvstock     .foodind2    .TREG        0.0000000000
lvstock     .foodind3    .rdm         0.0000000000
lvstock     .foodind3    .UE          0.0000000000
lvstock     .foodind3    .USA         0.0000000000
lvstock     .foodind3    .TREG        0.0000000000
lvstock     .foodind4    .rdm         0.0000000000
lvstock     .foodind4    .UE          0.0000000000
lvstock     .foodind4    .USA         0.0000000000
lvstock     .foodind4    .TREG        0.0000000000
lvstock     .wood        .rdm         0.0000000000
lvstock     .wood        .UE          0.0000000000
lvstock     .wood        .USA         0.0000000000
lvstock     .wood        .TREG        0.0000000000
lvstock     .manufac     .rdm         0.0000000000
lvstock     .manufac     .UE          0.0000000000
lvstock     .manufac     .USA         0.0000000000
lvstock     .manufac     .TREG        0.0000000000
lvstock     .service     .rdm         0.0000000000
lvstock     .service     .UE          0.0000000000
lvstock     .service     .USA         0.0000000000
lvstock     .service     .TREG        0.0000000000
lvstock     .o-cereal    .rdm         0.0000000000
lvstock     .o-cereal    .UE          0.0000000000
lvstock     .o-cereal    .USA         0.0000000000
lvstock     .o-cereal    .TREG        0.0000000000
lvstock     .o-culture   .rdm         0.0000000000
lvstock     .o-culture   .UE          0.0000000000
lvstock     .o-culture   .USA         0.0000000000
lvstock     .o-culture   .TREG        0.0000000000
lvstock     .o-animals   .rdm         0.0000000000
lvstock     .o-animals   .UE          0.0000000000
lvstock     .o-animals   .USA         0.0000000000
lvstock     .o-animals   .TREG        0.0000000000
milk        .wheat       .rdm         0.0000000000
milk        .wheat       .UE          0.0000000000
milk        .wheat       .USA         0.0000000000
milk        .wheat       .TREG        0.0000000000
milk        .oilseeds    .rdm         0.0000000000
milk        .oilseeds    .UE          0.0000000000
milk        .oilseeds    .USA         0.0000000000
milk        .oilseeds    .TREG        0.0000000000
milk        .sugar       .rdm         0.0000000000
milk        .sugar       .UE          0.0000000000
milk        .sugar       .USA         0.0000000000
milk        .sugar       .TREG        0.0000000000
milk        .lvstock     .rdm         0.0000000000
milk        .lvstock     .UE          0.0000000000
milk        .lvstock     .USA         0.0000000000
milk        .lvstock     .TREG        0.0000000000
milk        .milk        .rdm         115662.2933521000
milk        .milk        .UE          62697.7252397014
milk        .milk        .USA         23197.3354312826
milk        .milk        .TREG        0.0000000000
milk        .forest      .rdm         0.0000000000
milk        .forest      .UE          0.0000000000
milk        .forest      .USA         0.0000000000
milk        .forest      .TREG        0.0000000000
milk        .ressource   .rdm         0.0000000000
milk        .ressource   .UE          0.0000000000
milk        .ressource   .USA         0.0000000000
milk        .ressource   .TREG        0.0000000000
milk        .foodind1    .rdm         0.0000000000
milk        .foodind1    .UE          0.0000000000
milk        .foodind1    .USA         0.0000000000
milk        .foodind1    .TREG        0.0000000000
milk        .foodind2    .rdm         0.0000000000
milk        .foodind2    .UE          0.0000000000
milk        .foodind2    .USA         0.0000000000
milk        .foodind2    .TREG        0.0000000000
milk        .foodind3    .rdm         0.0000000000
milk        .foodind3    .UE          0.0000000000
milk        .foodind3    .USA         0.0000000000
milk        .foodind3    .TREG        0.0000000000
milk        .foodind4    .rdm         0.0000000000
milk        .foodind4    .UE          0.0000000000
milk        .foodind4    .USA         0.0000000000
milk        .foodind4    .TREG        0.0000000000
milk        .wood        .rdm         0.0000000000
milk        .wood        .UE          0.0000000000
milk        .wood        .USA         0.0000000000
milk        .wood        .TREG        0.0000000000
milk        .manufac     .rdm         0.0000000000
milk        .manufac     .UE          0.0000000000
milk        .manufac     .USA         0.0000000000
milk        .manufac     .TREG        0.0000000000
milk        .service     .rdm         0.0000000000
milk        .service     .UE          0.0000000000
milk        .service     .USA         0.0000000000
milk        .service     .TREG        0.0000000000
milk        .o-cereal    .rdm         0.0000000000
milk        .o-cereal    .UE          0.0000000000
milk        .o-cereal    .USA         0.0000000000
milk        .o-cereal    .TREG        0.0000000000
milk        .o-culture   .rdm         0.0000000000
milk        .o-culture   .UE          0.0000000000
milk        .o-culture   .USA         0.0000000000
milk        .o-culture   .TREG        0.0000000000
milk        .o-animals   .rdm         0.0000000000
milk        .o-animals   .UE          0.0000000000
milk        .o-animals   .USA         0.0000000000
milk        .o-animals   .TREG        0.0000000000
forest      .wheat       .rdm         0.0000000000
forest      .wheat       .UE          0.0000000000
forest      .wheat       .USA         0.0000000000
forest      .wheat       .TREG        0.0000000000
forest      .oilseeds    .rdm         0.0000000000
forest      .oilseeds    .UE          0.0000000000
forest      .oilseeds    .USA         0.0000000000
forest      .oilseeds    .TREG        0.0000000000
forest      .sugar       .rdm         0.0000000000
forest      .sugar       .UE          0.0000000000
forest      .sugar       .USA         0.0000000000
forest      .sugar       .TREG        0.0000000000
forest      .lvstock     .rdm         0.0000000000
forest      .lvstock     .UE          0.0000000000
forest      .lvstock     .USA         0.0000000000
forest      .lvstock     .TREG        0.0000000000
forest      .milk        .rdm         0.0000000000
forest      .milk        .UE          0.0000000000
forest      .milk        .USA         0.0000000000
forest      .milk        .TREG        0.0000000000
forest      .forest      .rdm         96482.1208590000
forest      .forest      .UE          18451.4723702110
forest      .forest      .USA         13852.1381863829
forest      .forest      .TREG        1409.2230465000
forest      .ressource   .rdm         0.0000000000
forest      .ressource   .UE          0.0000000000
forest      .ressource   .USA         0.0000000000
forest      .ressource   .TREG        0.0000000000
forest      .foodind1    .rdm         0.0000000000
forest      .foodind1    .UE          0.0000000000
forest      .foodind1    .USA         0.0000000000
forest      .foodind1    .TREG        0.0000000000
forest      .foodind2    .rdm         0.0000000000
forest      .foodind2    .UE          0.0000000000
forest      .foodind2    .USA         0.0000000000
forest      .foodind2    .TREG        0.0000000000
forest      .foodind3    .rdm         0.0000000000
forest      .foodind3    .UE          0.0000000000
forest      .foodind3    .USA         0.0000000000
forest      .foodind3    .TREG        0.0000000000
forest      .foodind4    .rdm         0.0000000000
forest      .foodind4    .UE          0.0000000000
forest      .foodind4    .USA         0.0000000000
forest      .foodind4    .TREG        0.0000000000
forest      .wood        .rdm         0.0000000000
forest      .wood        .UE          0.0000000000
forest      .wood        .USA         0.0000000000
forest      .wood        .TREG        0.0000000000
forest      .manufac     .rdm         0.0000000000
forest      .manufac     .UE          0.0000000000
forest      .manufac     .USA         0.0000000000
forest      .manufac     .TREG        0.0000000000
forest      .service     .rdm         0.0000000000
forest      .service     .UE          0.0000000000
forest      .service     .USA         0.0000000000
forest      .service     .TREG        0.0000000000
forest      .o-cereal    .rdm         0.0000000000
forest      .o-cereal    .UE          0.0000000000
forest      .o-cereal    .USA         0.0000000000
forest      .o-cereal    .TREG        0.0000000000
forest      .o-culture   .rdm         0.0000000000
forest      .o-culture   .UE          0.0000000000
forest      .o-culture   .USA         0.0000000000
forest      .o-culture   .TREG        0.0000000000
forest      .o-animals   .rdm         0.0000000000
forest      .o-animals   .UE          0.0000000000
forest      .o-animals   .USA         0.0000000000
forest      .o-animals   .TREG        0.0000000000
ressource   .wheat       .rdm         0.0000000000
ressource   .wheat       .UE          0.0000000000
ressource   .wheat       .USA         0.0000000000
ressource   .wheat       .TREG        0.0000000000
ressource   .oilseeds    .rdm         0.0000000000
ressource   .oilseeds    .UE          0.0000000000
ressource   .oilseeds    .USA         0.0000000000
ressource   .oilseeds    .TREG        0.0000000000
ressource   .sugar       .rdm         0.0000000000
ressource   .sugar       .UE          0.0000000000
ressource   .sugar       .USA         0.0000000000
ressource   .sugar       .TREG        0.0000000000
ressource   .lvstock     .rdm         0.0000000000
ressource   .lvstock     .UE          0.0000000000
ressource   .lvstock     .USA         0.0000000000
ressource   .lvstock     .TREG        0.0000000000
ressource   .milk        .rdm         0.0000000000
ressource   .milk        .UE          0.0000000000
ressource   .milk        .USA         0.0000000000
ressource   .milk        .TREG        0.0000000000
ressource   .forest      .rdm         0.0000000000
ressource   .forest      .UE          0.0000000000
ressource   .forest      .USA         0.0000000000
ressource   .forest      .TREG        0.0000000000
ressource   .ressource   .rdm         1321379.1791430000
ressource   .ressource   .UE          291949.3067020000
ressource   .ressource   .USA         463366.8873172001
ressource   .ressource   .TREG        27791.8853800000
ressource   .foodind1    .rdm         0.0000000000
ressource   .foodind1    .UE          0.0000000000
ressource   .foodind1    .USA         0.0000000000
ressource   .foodind1    .TREG        0.0000000000
ressource   .foodind2    .rdm         0.0000000000
ressource   .foodind2    .UE          0.0000000000
ressource   .foodind2    .USA         0.0000000000
ressource   .foodind2    .TREG        0.0000000000
ressource   .foodind3    .rdm         0.0000000000
ressource   .foodind3    .UE          0.0000000000
ressource   .foodind3    .USA         0.0000000000
ressource   .foodind3    .TREG        0.0000000000
ressource   .foodind4    .rdm         0.0000000000
ressource   .foodind4    .UE          0.0000000000
ressource   .foodind4    .USA         0.0000000000
ressource   .foodind4    .TREG        0.0000000000
ressource   .wood        .rdm         0.0000000000
ressource   .wood        .UE          0.0000000000
ressource   .wood        .USA         0.0000000000
ressource   .wood        .TREG        0.0000000000
ressource   .manufac     .rdm         0.0000000000
ressource   .manufac     .UE          0.0000000000
ressource   .manufac     .USA         0.0000000000
ressource   .manufac     .TREG        0.0000000000
ressource   .service     .rdm         0.0000000000
ressource   .service     .UE          0.0000000000
ressource   .service     .USA         0.0000000000
ressource   .service     .TREG        0.0000000000
ressource   .o-cereal    .rdm         0.0000000000
ressource   .o-cereal    .UE          0.0000000000
ressource   .o-cereal    .USA         0.0000000000
ressource   .o-cereal    .TREG        0.0000000000
ressource   .o-culture   .rdm         0.0000000000
ressource   .o-culture   .UE          0.0000000000
ressource   .o-culture   .USA         0.0000000000
ressource   .o-culture   .TREG        0.0000000000
ressource   .o-animals   .rdm         0.0000000000
ressource   .o-animals   .UE          0.0000000000
ressource   .o-animals   .USA         0.0000000000
ressource   .o-animals   .TREG        0.0000000000
foodind1    .wheat       .rdm         0.0000000000
foodind1    .wheat       .UE          0.0000000000
foodind1    .wheat       .USA         0.0000000000
foodind1    .wheat       .TREG        0.0000000000
foodind1    .oilseeds    .rdm         0.0000000000
foodind1    .oilseeds    .UE          0.0000000000
foodind1    .oilseeds    .USA         0.0000000000
foodind1    .oilseeds    .TREG        0.0000000000
foodind1    .sugar       .rdm         0.0000000000
foodind1    .sugar       .UE          0.0000000000
foodind1    .sugar       .USA         0.0000000000
foodind1    .sugar       .TREG        0.0000000000
foodind1    .lvstock     .rdm         0.0000000000
foodind1    .lvstock     .UE          0.0000000000
foodind1    .lvstock     .USA         0.0000000000
foodind1    .lvstock     .TREG        0.0000000000
foodind1    .milk        .rdm         0.0000000000
foodind1    .milk        .UE          0.0000000000
foodind1    .milk        .USA         0.0000000000
foodind1    .milk        .TREG        0.0000000000
foodind1    .forest      .rdm         0.0000000000
foodind1    .forest      .UE          0.0000000000
foodind1    .forest      .USA         0.0000000000
foodind1    .forest      .TREG        0.0000000000
foodind1    .ressource   .rdm         0.0000000000
foodind1    .ressource   .UE          0.0000000000
foodind1    .ressource   .USA         0.0000000000
foodind1    .ressource   .TREG        0.0000000000
foodind1    .foodind1    .rdm         228538.9221468000
foodind1    .foodind1    .UE          176460.1846893004
foodind1    .foodind1    .USA         116027.6313228918
foodind1    .foodind1    .TREG        2410.0005550000
foodind1    .foodind2    .rdm         0.0000000000
foodind1    .foodind2    .UE          0.0000000000
foodind1    .foodind2    .USA         0.0000000000
foodind1    .foodind2    .TREG        0.0000000000
foodind1    .foodind3    .rdm         0.0000000000
foodind1    .foodind3    .UE          0.0000000000
foodind1    .foodind3    .USA         0.0000000000
foodind1    .foodind3    .TREG        0.0000000000
foodind1    .foodind4    .rdm         0.0000000000
foodind1    .foodind4    .UE          0.0000000000
foodind1    .foodind4    .USA         0.0000000000
foodind1    .foodind4    .TREG        0.0000000000
foodind1    .wood        .rdm         0.0000000000
foodind1    .wood        .UE          0.0000000000
foodind1    .wood        .USA         0.0000000000
foodind1    .wood        .TREG        0.0000000000
foodind1    .manufac     .rdm         0.0000000000
foodind1    .manufac     .UE          0.0000000000
foodind1    .manufac     .USA         0.0000000000
foodind1    .manufac     .TREG        0.0000000000
foodind1    .service     .rdm         0.0000000000
foodind1    .service     .UE          0.0000000000
foodind1    .service     .USA         0.0000000000
foodind1    .service     .TREG        0.0000000000
foodind1    .o-cereal    .rdm         0.0000000000
foodind1    .o-cereal    .UE          0.0000000000
foodind1    .o-cereal    .USA         0.0000000000
foodind1    .o-cereal    .TREG        0.0000000000
foodind1    .o-culture   .rdm         0.0000000000
foodind1    .o-culture   .UE          0.0000000000
foodind1    .o-culture   .USA         0.0000000000
foodind1    .o-culture   .TREG        0.0000000000
foodind1    .o-animals   .rdm         0.0000000000
foodind1    .o-animals   .UE          0.0000000000
foodind1    .o-animals   .USA         0.0000000000
foodind1    .o-animals   .TREG        0.0000000000
foodind2    .wheat       .rdm         0.0000000000
foodind2    .wheat       .UE          0.0000000000
foodind2    .wheat       .USA         0.0000000000
foodind2    .wheat       .TREG        0.0000000000
foodind2    .oilseeds    .rdm         0.0000000000
foodind2    .oilseeds    .UE          0.0000000000
foodind2    .oilseeds    .USA         0.0000000000
foodind2    .oilseeds    .TREG        0.0000000000
foodind2    .sugar       .rdm         0.0000000000
foodind2    .sugar       .UE          0.0000000000
foodind2    .sugar       .USA         0.0000000000
foodind2    .sugar       .TREG        0.0000000000
foodind2    .lvstock     .rdm         0.0000000000
foodind2    .lvstock     .UE          0.0000000000
foodind2    .lvstock     .USA         0.0000000000
foodind2    .lvstock     .TREG        0.0000000000
foodind2    .milk        .rdm         0.0000000000
foodind2    .milk        .UE          0.0000000000
foodind2    .milk        .USA         0.0000000000
foodind2    .milk        .TREG        0.0000000000
foodind2    .forest      .rdm         0.0000000000
foodind2    .forest      .UE          0.0000000000
foodind2    .forest      .USA         0.0000000000
foodind2    .forest      .TREG        0.0000000000
foodind2    .ressource   .rdm         0.0000000000
foodind2    .ressource   .UE          0.0000000000
foodind2    .ressource   .USA         0.0000000000
foodind2    .ressource   .TREG        0.0000000000
foodind2    .foodind1    .rdm         0.0000000000
foodind2    .foodind1    .UE          0.0000000000
foodind2    .foodind1    .USA         0.0000000000
foodind2    .foodind1    .TREG        0.0000000000
foodind2    .foodind2    .rdm         113138.1262643300
foodind2    .foodind2    .UE          115245.2213424549
foodind2    .foodind2    .USA         58923.5601766247
foodind2    .foodind2    .TREG        1865.4701198000
foodind2    .foodind3    .rdm         0.0000000000
foodind2    .foodind3    .UE          0.0000000000
foodind2    .foodind3    .USA         0.0000000000
foodind2    .foodind3    .TREG        0.0000000000
foodind2    .foodind4    .rdm         0.0000000000
foodind2    .foodind4    .UE          0.0000000000
foodind2    .foodind4    .USA         0.0000000000
foodind2    .foodind4    .TREG        0.0000000000
foodind2    .wood        .rdm         0.0000000000
foodind2    .wood        .UE          0.0000000000
foodind2    .wood        .USA         0.0000000000
foodind2    .wood        .TREG        0.0000000000
foodind2    .manufac     .rdm         0.0000000000
foodind2    .manufac     .UE          0.0000000000
foodind2    .manufac     .USA         0.0000000000
foodind2    .manufac     .TREG        0.0000000000
foodind2    .service     .rdm         0.0000000000
foodind2    .service     .UE          0.0000000000
foodind2    .service     .USA         0.0000000000
foodind2    .service     .TREG        0.0000000000
foodind2    .o-cereal    .rdm         0.0000000000
foodind2    .o-cereal    .UE          0.0000000000
foodind2    .o-cereal    .USA         0.0000000000
foodind2    .o-cereal    .TREG        0.0000000000
foodind2    .o-culture   .rdm         0.0000000000
foodind2    .o-culture   .UE          0.0000000000
foodind2    .o-culture   .USA         0.0000000000
foodind2    .o-culture   .TREG        0.0000000000
foodind2    .o-animals   .rdm         0.0000000000
foodind2    .o-animals   .UE          0.0000000000
foodind2    .o-animals   .USA         0.0000000000
foodind2    .o-animals   .TREG        0.0000000000
foodind3    .wheat       .rdm         0.0000000000
foodind3    .wheat       .UE          0.0000000000
foodind3    .wheat       .USA         0.0000000000
foodind3    .wheat       .TREG        0.0000000000
foodind3    .oilseeds    .rdm         0.0000000000
foodind3    .oilseeds    .UE          0.0000000000
foodind3    .oilseeds    .USA         0.0000000000
foodind3    .oilseeds    .TREG        0.0000000000
foodind3    .sugar       .rdm         0.0000000000
foodind3    .sugar       .UE          0.0000000000
foodind3    .sugar       .USA         0.0000000000
foodind3    .sugar       .TREG        0.0000000000
foodind3    .lvstock     .rdm         0.0000000000
foodind3    .lvstock     .UE          0.0000000000
foodind3    .lvstock     .USA         0.0000000000
foodind3    .lvstock     .TREG        0.0000000000
foodind3    .milk        .rdm         0.0000000000
foodind3    .milk        .UE          0.0000000000
foodind3    .milk        .USA         0.0000000000
foodind3    .milk        .TREG        0.0000000000
foodind3    .forest      .rdm         0.0000000000
foodind3    .forest      .UE          0.0000000000
foodind3    .forest      .USA         0.0000000000
foodind3    .forest      .TREG        0.0000000000
foodind3    .ressource   .rdm         0.0000000000
foodind3    .ressource   .UE          0.0000000000
foodind3    .ressource   .USA         0.0000000000
foodind3    .ressource   .TREG        0.0000000000
foodind3    .foodind1    .rdm         0.0000000000
foodind3    .foodind1    .UE          0.0000000000
foodind3    .foodind1    .USA         0.0000000000
foodind3    .foodind1    .TREG        0.0000000000
foodind3    .foodind2    .rdm         0.0000000000
foodind3    .foodind2    .UE          0.0000000000
foodind3    .foodind2    .USA         0.0000000000
foodind3    .foodind2    .TREG        0.0000000000
foodind3    .foodind3    .rdm         68568.5857578700
foodind3    .foodind3    .UE          22333.2114831771
foodind3    .foodind3    .USA         7749.9156458106
foodind3    .foodind3    .TREG        915.2591909200
foodind3    .foodind4    .rdm         0.0000000000
foodind3    .foodind4    .UE          0.0000000000
foodind3    .foodind4    .USA         0.0000000000
foodind3    .foodind4    .TREG        0.0000000000
foodind3    .wood        .rdm         0.0000000000
foodind3    .wood        .UE          0.0000000000
foodind3    .wood        .USA         0.0000000000
foodind3    .wood        .TREG        0.0000000000
foodind3    .manufac     .rdm         0.0000000000
foodind3    .manufac     .UE          0.0000000000
foodind3    .manufac     .USA         0.0000000000
foodind3    .manufac     .TREG        0.0000000000
foodind3    .service     .rdm         0.0000000000
foodind3    .service     .UE          0.0000000000
foodind3    .service     .USA         0.0000000000
foodind3    .service     .TREG        0.0000000000
foodind3    .o-cereal    .rdm         0.0000000000
foodind3    .o-cereal    .UE          0.0000000000
foodind3    .o-cereal    .USA         0.0000000000
foodind3    .o-cereal    .TREG        0.0000000000
foodind3    .o-culture   .rdm         0.0000000000
foodind3    .o-culture   .UE          0.0000000000
foodind3    .o-culture   .USA         0.0000000000
foodind3    .o-culture   .TREG        0.0000000000
foodind3    .o-animals   .rdm         0.0000000000
foodind3    .o-animals   .UE          0.0000000000
foodind3    .o-animals   .USA         0.0000000000
foodind3    .o-animals   .TREG        0.0000000000
foodind4    .wheat       .rdm         0.0000000000
foodind4    .wheat       .UE          0.0000000000
foodind4    .wheat       .USA         0.0000000000
foodind4    .wheat       .TREG        0.0000000000
foodind4    .oilseeds    .rdm         0.0000000000
foodind4    .oilseeds    .UE          0.0000000000
foodind4    .oilseeds    .USA         0.0000000000
foodind4    .oilseeds    .TREG        0.0000000000
foodind4    .sugar       .rdm         0.0000000000
foodind4    .sugar       .UE          0.0000000000
foodind4    .sugar       .USA         0.0000000000
foodind4    .sugar       .TREG        0.0000000000
foodind4    .lvstock     .rdm         0.0000000000
foodind4    .lvstock     .UE          0.0000000000
foodind4    .lvstock     .USA         0.0000000000
foodind4    .lvstock     .TREG        0.0000000000
foodind4    .milk        .rdm         0.0000000000
foodind4    .milk        .UE          0.0000000000
foodind4    .milk        .USA         0.0000000000
foodind4    .milk        .TREG        0.0000000000
foodind4    .forest      .rdm         0.0000000000
foodind4    .forest      .UE          0.0000000000
foodind4    .forest      .USA         0.0000000000
foodind4    .forest      .TREG        0.0000000000
foodind4    .ressource   .rdm         0.0000000000
foodind4    .ressource   .UE          0.0000000000
foodind4    .ressource   .USA         0.0000000000
foodind4    .ressource   .TREG        0.0000000000
foodind4    .foodind1    .rdm         0.0000000000
foodind4    .foodind1    .UE          0.0000000000
foodind4    .foodind1    .USA         0.0000000000
foodind4    .foodind1    .TREG        0.0000000000
foodind4    .foodind2    .rdm         0.0000000000
foodind4    .foodind2    .UE          0.0000000000
foodind4    .foodind2    .USA         0.0000000000
foodind4    .foodind2    .TREG        0.0000000000
foodind4    .foodind3    .rdm         0.0000000000
foodind4    .foodind3    .UE          0.0000000000
foodind4    .foodind3    .USA         0.0000000000
foodind4    .foodind3    .TREG        0.0000000000
foodind4    .foodind4    .rdm         1153458.7519210000
foodind4    .foodind4    .UE          484288.7800710000
foodind4    .foodind4    .USA         373490.3724723868
foodind4    .foodind4    .TREG        11678.4371800000
foodind4    .wood        .rdm         0.0000000000
foodind4    .wood        .UE          0.0000000000
foodind4    .wood        .USA         0.0000000000
foodind4    .wood        .TREG        0.0000000000
foodind4    .manufac     .rdm         0.0000000000
foodind4    .manufac     .UE          0.0000000000
foodind4    .manufac     .USA         0.0000000000
foodind4    .manufac     .TREG        0.0000000000
foodind4    .service     .rdm         0.0000000000
foodind4    .service     .UE          0.0000000000
foodind4    .service     .USA         0.0000000000
foodind4    .service     .TREG        0.0000000000
foodind4    .o-cereal    .rdm         0.0000000000
foodind4    .o-cereal    .UE          0.0000000000
foodind4    .o-cereal    .USA         0.0000000000
foodind4    .o-cereal    .TREG        0.0000000000
foodind4    .o-culture   .rdm         0.0000000000
foodind4    .o-culture   .UE          0.0000000000
foodind4    .o-culture   .USA         0.0000000000
foodind4    .o-culture   .TREG        0.0000000000
foodind4    .o-animals   .rdm         0.0000000000
foodind4    .o-animals   .UE          0.0000000000
foodind4    .o-animals   .USA         0.0000000000
foodind4    .o-animals   .TREG        0.0000000000
wood        .wheat       .rdm         0.0000000000
wood        .wheat       .UE          0.0000000000
wood        .wheat       .USA         0.0000000000
wood        .wheat       .TREG        0.0000000000
wood        .oilseeds    .rdm         0.0000000000
wood        .oilseeds    .UE          0.0000000000
wood        .oilseeds    .USA         0.0000000000
wood        .oilseeds    .TREG        0.0000000000
wood        .sugar       .rdm         0.0000000000
wood        .sugar       .UE          0.0000000000
wood        .sugar       .USA         0.0000000000
wood        .sugar       .TREG        0.0000000000
wood        .lvstock     .rdm         0.0000000000
wood        .lvstock     .UE          0.0000000000
wood        .lvstock     .USA         0.0000000000
wood        .lvstock     .TREG        0.0000000000
wood        .milk        .rdm         0.0000000000
wood        .milk        .UE          0.0000000000
wood        .milk        .USA         0.0000000000
wood        .milk        .TREG        0.0000000000
wood        .forest      .rdm         0.0000000000
wood        .forest      .UE          0.0000000000
wood        .forest      .USA         0.0000000000
wood        .forest      .TREG        0.0000000000
wood        .ressource   .rdm         0.0000000000
wood        .ressource   .UE          0.0000000000
wood        .ressource   .USA         0.0000000000
wood        .ressource   .TREG        0.0000000000
wood        .foodind1    .rdm         0.0000000000
wood        .foodind1    .UE          0.0000000000
wood        .foodind1    .USA         0.0000000000
wood        .foodind1    .TREG        0.0000000000
wood        .foodind2    .rdm         0.0000000000
wood        .foodind2    .UE          0.0000000000
wood        .foodind2    .USA         0.0000000000
wood        .foodind2    .TREG        0.0000000000
wood        .foodind3    .rdm         0.0000000000
wood        .foodind3    .UE          0.0000000000
wood        .foodind3    .USA         0.0000000000
wood        .foodind3    .TREG        0.0000000000
wood        .foodind4    .rdm         0.0000000000
wood        .foodind4    .UE          0.0000000000
wood        .foodind4    .USA         0.0000000000
wood        .foodind4    .TREG        0.0000000000
wood        .wood        .rdm         245142.2815106000
wood        .wood        .UE          142384.1803929700
wood        .wood        .USA         176997.8246749641
wood        .wood        .TREG        7571.8080700000
wood        .manufac     .rdm         0.0000000000
wood        .manufac     .UE          0.0000000000
wood        .manufac     .USA         0.0000000000
wood        .manufac     .TREG        0.0000000000
wood        .service     .rdm         0.0000000000
wood        .service     .UE          0.0000000000
wood        .service     .USA         0.0000000000
wood        .service     .TREG        0.0000000000
wood        .o-cereal    .rdm         0.0000000000
wood        .o-cereal    .UE          0.0000000000
wood        .o-cereal    .USA         0.0000000000
wood        .o-cereal    .TREG        0.0000000000
wood        .o-culture   .rdm         0.0000000000
wood        .o-culture   .UE          0.0000000000
wood        .o-culture   .USA         0.0000000000
wood        .o-culture   .TREG        0.0000000000
wood        .o-animals   .rdm         0.0000000000
wood        .o-animals   .UE          0.0000000000
wood        .o-animals   .USA         0.0000000000
wood        .o-animals   .TREG        0.0000000000
manufac     .wheat       .rdm         0.0000000000
manufac     .wheat       .UE          0.0000000000
manufac     .wheat       .USA         0.0000000000
manufac     .wheat       .TREG        0.0000000000
manufac     .oilseeds    .rdm         0.0000000000
manufac     .oilseeds    .UE          0.0000000000
manufac     .oilseeds    .USA         0.0000000000
manufac     .oilseeds    .TREG        0.0000000000
manufac     .sugar       .rdm         0.0000000000
manufac     .sugar       .UE          0.0000000000
manufac     .sugar       .USA         0.0000000000
manufac     .sugar       .TREG        0.0000000000
manufac     .lvstock     .rdm         0.0000000000
manufac     .lvstock     .UE          0.0000000000
manufac     .lvstock     .USA         0.0000000000
manufac     .lvstock     .TREG        0.0000000000
manufac     .milk        .rdm         0.0000000000
manufac     .milk        .UE          0.0000000000
manufac     .milk        .USA         0.0000000000
manufac     .milk        .TREG        0.0000000000
manufac     .forest      .rdm         0.0000000000
manufac     .forest      .UE          0.0000000000
manufac     .forest      .USA         0.0000000000
manufac     .forest      .TREG        0.0000000000
manufac     .ressource   .rdm         0.0000000000
manufac     .ressource   .UE          0.0000000000
manufac     .ressource   .USA         0.0000000000
manufac     .ressource   .TREG        0.0000000000
manufac     .foodind1    .rdm         0.0000000000
manufac     .foodind1    .UE          0.0000000000
manufac     .foodind1    .USA         0.0000000000
manufac     .foodind1    .TREG        0.0000000000
manufac     .foodind2    .rdm         0.0000000000
manufac     .foodind2    .UE          0.0000000000
manufac     .foodind2    .USA         0.0000000000
manufac     .foodind2    .TREG        0.0000000000
manufac     .foodind3    .rdm         0.0000000000
manufac     .foodind3    .UE          0.0000000000
manufac     .foodind3    .USA         0.0000000000
manufac     .foodind3    .TREG        0.0000000000
manufac     .foodind4    .rdm         0.0000000000
manufac     .foodind4    .UE          0.0000000000
manufac     .foodind4    .USA         0.0000000000
manufac     .foodind4    .TREG        0.0000000000
manufac     .wood        .rdm         0.0000000000
manufac     .wood        .UE          0.0000000000
manufac     .wood        .USA         0.0000000000
manufac     .wood        .TREG        0.0000000000
manufac     .manufac     .rdm         9770685.0380100010
manufac     .manufac     .UE          5073935.4198810000
manufac     .manufac     .USA         4277862.1415205210
manufac     .manufac     .TREG        142506.4750000000
manufac     .service     .rdm         0.0000000000
manufac     .service     .UE          0.0000000000
manufac     .service     .USA         0.0000000000
manufac     .service     .TREG        0.0000000000
manufac     .o-cereal    .rdm         0.0000000000
manufac     .o-cereal    .UE          0.0000000000
manufac     .o-cereal    .USA         0.0000000000
manufac     .o-cereal    .TREG        0.0000000000
manufac     .o-culture   .rdm         0.0000000000
manufac     .o-culture   .UE          0.0000000000
manufac     .o-culture   .USA         0.0000000000
manufac     .o-culture   .TREG        0.0000000000
manufac     .o-animals   .rdm         0.0000000000
manufac     .o-animals   .UE          0.0000000000
manufac     .o-animals   .USA         0.0000000000
manufac     .o-animals   .TREG        0.0000000000
service     .wheat       .rdm         0.0000000000
service     .wheat       .UE          0.0000000000
service     .wheat       .USA         0.0000000000
service     .wheat       .TREG        0.0000000000
service     .oilseeds    .rdm         0.0000000000
service     .oilseeds    .UE          0.0000000000
service     .oilseeds    .USA         0.0000000000
service     .oilseeds    .TREG        0.0000000000
service     .sugar       .rdm         0.0000000000
service     .sugar       .UE          0.0000000000
service     .sugar       .USA         0.0000000000
service     .sugar       .TREG        0.0000000000
service     .lvstock     .rdm         0.0000000000
service     .lvstock     .UE          0.0000000000
service     .lvstock     .USA         0.0000000000
service     .lvstock     .TREG        0.0000000000
service     .milk        .rdm         0.0000000000
service     .milk        .UE          0.0000000000
service     .milk        .USA         0.0000000000
service     .milk        .TREG        0.0000000000
service     .forest      .rdm         0.0000000000
service     .forest      .UE          0.0000000000
service     .forest      .USA         0.0000000000
service     .forest      .TREG        0.0000000000
service     .ressource   .rdm         0.0000000000
service     .ressource   .UE          0.0000000000
service     .ressource   .USA         0.0000000000
service     .ressource   .TREG        0.0000000000
service     .foodind1    .rdm         0.0000000000
service     .foodind1    .UE          0.0000000000
service     .foodind1    .USA         0.0000000000
service     .foodind1    .TREG        0.0000000000
service     .foodind2    .rdm         0.0000000000
service     .foodind2    .UE          0.0000000000
service     .foodind2    .USA         0.0000000000
service     .foodind2    .TREG        0.0000000000
service     .foodind3    .rdm         0.0000000000
service     .foodind3    .UE          0.0000000000
service     .foodind3    .USA         0.0000000000
service     .foodind3    .TREG        0.0000000000
service     .foodind4    .rdm         0.0000000000
service     .foodind4    .UE          0.0000000000
service     .foodind4    .USA         0.0000000000
service     .foodind4    .TREG        0.0000000000
service     .wood        .rdm         0.0000000000
service     .wood        .UE          0.0000000000
service     .wood        .USA         0.0000000000
service     .wood        .TREG        0.0000000000
service     .manufac     .rdm         0.0000000000
service     .manufac     .UE          0.0000000000
service     .manufac     .USA         0.0000000000
service     .manufac     .TREG        0.0000000000
service     .service     .rdm         10542298.7971807100
service     .service     .UE          7853550.4204764590
service     .service     .USA         8610105.0540943080
service     .service     .TREG        0.0000000000
service     .o-cereal    .rdm         0.0000000000
service     .o-cereal    .UE          0.0000000000
service     .o-cereal    .USA         0.0000000000
service     .o-cereal    .TREG        0.0000000000
service     .o-culture   .rdm         0.0000000000
service     .o-culture   .UE          0.0000000000
service     .o-culture   .USA         0.0000000000
service     .o-culture   .TREG        0.0000000000
service     .o-animals   .rdm         0.0000000000
service     .o-animals   .UE          0.0000000000
service     .o-animals   .USA         0.0000000000
service     .o-animals   .TREG        0.0000000000
o-cereal    .wheat       .rdm         0.0000000000
o-cereal    .wheat       .UE          0.0000000000
o-cereal    .wheat       .USA         0.0000000000
o-cereal    .wheat       .TREG        0.0000000000
o-cereal    .oilseeds    .rdm         0.0000000000
o-cereal    .oilseeds    .UE          0.0000000000
o-cereal    .oilseeds    .USA         0.0000000000
o-cereal    .oilseeds    .TREG        0.0000000000
o-cereal    .sugar       .rdm         0.0000000000
o-cereal    .sugar       .UE          0.0000000000
o-cereal    .sugar       .USA         0.0000000000
o-cereal    .sugar       .TREG        0.0000000000
o-cereal    .lvstock     .rdm         0.0000000000
o-cereal    .lvstock     .UE          0.0000000000
o-cereal    .lvstock     .USA         0.0000000000
o-cereal    .lvstock     .TREG        0.0000000000
o-cereal    .milk        .rdm         0.0000000000
o-cereal    .milk        .UE          0.0000000000
o-cereal    .milk        .USA         0.0000000000
o-cereal    .milk        .TREG        0.0000000000
o-cereal    .forest      .rdm         0.0000000000
o-cereal    .forest      .UE          0.0000000000
o-cereal    .forest      .USA         0.0000000000
o-cereal    .forest      .TREG        0.0000000000
o-cereal    .ressource   .rdm         0.0000000000
o-cereal    .ressource   .UE          0.0000000000
o-cereal    .ressource   .USA         0.0000000000
o-cereal    .ressource   .TREG        0.0000000000
o-cereal    .foodind1    .rdm         0.0000000000
o-cereal    .foodind1    .UE          0.0000000000
o-cereal    .foodind1    .USA         0.0000000000
o-cereal    .foodind1    .TREG        0.0000000000
o-cereal    .foodind2    .rdm         0.0000000000
o-cereal    .foodind2    .UE          0.0000000000
o-cereal    .foodind2    .USA         0.0000000000
o-cereal    .foodind2    .TREG        0.0000000000
o-cereal    .foodind3    .rdm         0.0000000000
o-cereal    .foodind3    .UE          0.0000000000
o-cereal    .foodind3    .USA         0.0000000000
o-cereal    .foodind3    .TREG        0.0000000000
o-cereal    .foodind4    .rdm         0.0000000000
o-cereal    .foodind4    .UE          0.0000000000
o-cereal    .foodind4    .USA         0.0000000000
o-cereal    .foodind4    .TREG        0.0000000000
o-cereal    .wood        .rdm         0.0000000000
o-cereal    .wood        .UE          0.0000000000
o-cereal    .wood        .USA         0.0000000000
o-cereal    .wood        .TREG        0.0000000000
o-cereal    .manufac     .rdm         0.0000000000
o-cereal    .manufac     .UE          0.0000000000
o-cereal    .manufac     .USA         0.0000000000
o-cereal    .manufac     .TREG        0.0000000000
o-cereal    .service     .rdm         0.0000000000
o-cereal    .service     .UE          0.0000000000
o-cereal    .service     .USA         0.0000000000
o-cereal    .service     .TREG        0.0000000000
o-cereal    .o-cereal    .rdm         225013.5542472000
o-cereal    .o-cereal    .UE          21459.1505811065
o-cereal    .o-cereal    .USA         43829.3858076474
o-cereal    .o-cereal    .TREG        2173.6780302000
o-cereal    .o-culture   .rdm         0.0000000000
o-cereal    .o-culture   .UE          0.0000000000
o-cereal    .o-culture   .USA         0.0000000000
o-cereal    .o-culture   .TREG        0.0000000000
o-cereal    .o-animals   .rdm         0.0000000000
o-cereal    .o-animals   .UE          0.0000000000
o-cereal    .o-animals   .USA         0.0000000000
o-cereal    .o-animals   .TREG        0.0000000000
o-culture   .wheat       .rdm         0.0000000000
o-culture   .wheat       .UE          0.0000000000
o-culture   .wheat       .USA         0.0000000000
o-culture   .wheat       .TREG        0.0000000000
o-culture   .oilseeds    .rdm         0.0000000000
o-culture   .oilseeds    .UE          0.0000000000
o-culture   .oilseeds    .USA         0.0000000000
o-culture   .oilseeds    .TREG        0.0000000000
o-culture   .sugar       .rdm         0.0000000000
o-culture   .sugar       .UE          0.0000000000
o-culture   .sugar       .USA         0.0000000000
o-culture   .sugar       .TREG        0.0000000000
o-culture   .lvstock     .rdm         0.0000000000
o-culture   .lvstock     .UE          0.0000000000
o-culture   .lvstock     .USA         0.0000000000
o-culture   .lvstock     .TREG        0.0000000000
o-culture   .milk        .rdm         0.0000000000
o-culture   .milk        .UE          0.0000000000
o-culture   .milk        .USA         0.0000000000
o-culture   .milk        .TREG        0.0000000000
o-culture   .forest      .rdm         0.0000000000
o-culture   .forest      .UE          0.0000000000
o-culture   .forest      .USA         0.0000000000
o-culture   .forest      .TREG        0.0000000000
o-culture   .ressource   .rdm         0.0000000000
o-culture   .ressource   .UE          0.0000000000
o-culture   .ressource   .USA         0.0000000000
o-culture   .ressource   .TREG        0.0000000000
o-culture   .foodind1    .rdm         0.0000000000
o-culture   .foodind1    .UE          0.0000000000
o-culture   .foodind1    .USA         0.0000000000
o-culture   .foodind1    .TREG        0.0000000000
o-culture   .foodind2    .rdm         0.0000000000
o-culture   .foodind2    .UE          0.0000000000
o-culture   .foodind2    .USA         0.0000000000
o-culture   .foodind2    .TREG        0.0000000000
o-culture   .foodind3    .rdm         0.0000000000
o-culture   .foodind3    .UE          0.0000000000
o-culture   .foodind3    .USA         0.0000000000
o-culture   .foodind3    .TREG        0.0000000000
o-culture   .foodind4    .rdm         0.0000000000
o-culture   .foodind4    .UE          0.0000000000
o-culture   .foodind4    .USA         0.0000000000
o-culture   .foodind4    .TREG        0.0000000000
o-culture   .wood        .rdm         0.0000000000
o-culture   .wood        .UE          0.0000000000
o-culture   .wood        .USA         0.0000000000
o-culture   .wood        .TREG        0.0000000000
o-culture   .manufac     .rdm         0.0000000000
o-culture   .manufac     .UE          0.0000000000
o-culture   .manufac     .USA         0.0000000000
o-culture   .manufac     .TREG        0.0000000000
o-culture   .service     .rdm         0.0000000000
o-culture   .service     .UE          0.0000000000
o-culture   .service     .USA         0.0000000000
o-culture   .service     .TREG        0.0000000000
o-culture   .o-cereal    .rdm         0.0000000000
o-culture   .o-cereal    .UE          0.0000000000
o-culture   .o-cereal    .USA         0.0000000000
o-culture   .o-cereal    .TREG        0.0000000000
o-culture   .o-culture   .rdm         501823.3990390000
o-culture   .o-culture   .UE          101766.3188979883
o-culture   .o-culture   .USA         63756.0570281453
o-culture   .o-culture   .TREG        8903.9643680000
o-culture   .o-animals   .rdm         0.0000000000
o-culture   .o-animals   .UE          0.0000000000
o-culture   .o-animals   .USA         0.0000000000
o-culture   .o-animals   .TREG        0.0000000000
o-animals   .wheat       .rdm         0.0000000000
o-animals   .wheat       .UE          0.0000000000
o-animals   .wheat       .USA         0.0000000000
o-animals   .wheat       .TREG        0.0000000000
o-animals   .oilseeds    .rdm         0.0000000000
o-animals   .oilseeds    .UE          0.0000000000
o-animals   .oilseeds    .USA         0.0000000000
o-animals   .oilseeds    .TREG        0.0000000000
o-animals   .sugar       .rdm         0.0000000000
o-animals   .sugar       .UE          0.0000000000
o-animals   .sugar       .USA         0.0000000000
o-animals   .sugar       .TREG        0.0000000000
o-animals   .lvstock     .rdm         0.0000000000
o-animals   .lvstock     .UE          0.0000000000
o-animals   .lvstock     .USA         0.0000000000
o-animals   .lvstock     .TREG        0.0000000000
o-animals   .milk        .rdm         0.0000000000
o-animals   .milk        .UE          0.0000000000
o-animals   .milk        .USA         0.0000000000
o-animals   .milk        .TREG        0.0000000000
o-animals   .forest      .rdm         0.0000000000
o-animals   .forest      .UE          0.0000000000
o-animals   .forest      .USA         0.0000000000
o-animals   .forest      .TREG        0.0000000000
o-animals   .ressource   .rdm         0.0000000000
o-animals   .ressource   .UE          0.0000000000
o-animals   .ressource   .USA         0.0000000000
o-animals   .ressource   .TREG        0.0000000000
o-animals   .foodind1    .rdm         0.0000000000
o-animals   .foodind1    .UE          0.0000000000
o-animals   .foodind1    .USA         0.0000000000
o-animals   .foodind1    .TREG        0.0000000000
o-animals   .foodind2    .rdm         0.0000000000
o-animals   .foodind2    .UE          0.0000000000
o-animals   .foodind2    .USA         0.0000000000
o-animals   .foodind2    .TREG        0.0000000000
o-animals   .foodind3    .rdm         0.0000000000
o-animals   .foodind3    .UE          0.0000000000
o-animals   .foodind3    .USA         0.0000000000
o-animals   .foodind3    .TREG        0.0000000000
o-animals   .foodind4    .rdm         0.0000000000
o-animals   .foodind4    .UE          0.0000000000
o-animals   .foodind4    .USA         0.0000000000
o-animals   .foodind4    .TREG        0.0000000000
o-animals   .wood        .rdm         0.0000000000
o-animals   .wood        .UE          0.0000000000
o-animals   .wood        .USA         0.0000000000
o-animals   .wood        .TREG        0.0000000000
o-animals   .manufac     .rdm         0.0000000000
o-animals   .manufac     .UE          0.0000000000
o-animals   .manufac     .USA         0.0000000000
o-animals   .manufac     .TREG        0.0000000000
o-animals   .service     .rdm         0.0000000000
o-animals   .service     .UE          0.0000000000
o-animals   .service     .USA         0.0000000000
o-animals   .service     .TREG        0.0000000000
o-animals   .o-cereal    .rdm         0.0000000000
o-animals   .o-cereal    .UE          0.0000000000
o-animals   .o-cereal    .USA         0.0000000000
o-animals   .o-cereal    .TREG        0.0000000000
o-animals   .o-culture   .rdm         0.0000000000
o-animals   .o-culture   .UE          0.0000000000
o-animals   .o-culture   .USA         0.0000000000
o-animals   .o-culture   .TREG        0.0000000000
o-animals   .o-animals   .rdm         301237.5283362001
o-animals   .o-animals   .UE          103873.4922796700
o-animals   .o-animals   .USA         27889.6503369831
o-animals   .o-animals   .TREG        1665.6313160000
/;

$onlisting
Parameter INP(J,I,RRTOT) /
$offlisting
wheat       .wheat       .rdm         8994.7434660000
wheat       .wheat       .UE          1456.6484400000
wheat       .wheat       .USA         402.4270857000
wheat       .wheat       .TREG        0.0000000000
wheat       .oilseeds    .rdm         287.8652925500
wheat       .oilseeds    .UE          40.2826321520
wheat       .oilseeds    .USA         0.0849675420
wheat       .oilseeds    .TREG        0.0000000000
wheat       .sugar       .rdm         197.4152364000
wheat       .sugar       .UE          36.0049451377
wheat       .sugar       .USA         0.0115885088
wheat       .sugar       .TREG        0.0000000000
wheat       .lvstock     .rdm         927.2257117000
wheat       .lvstock     .UE          1144.3758364900
wheat       .lvstock     .USA         173.6038403000
wheat       .lvstock     .TREG        0.0000000000
wheat       .milk        .rdm         1464.7681513000
wheat       .milk        .UE          1255.9462629000
wheat       .milk        .USA         45.1973755400
wheat       .milk        .TREG        0.0000000000
wheat       .forest      .rdm         85.0391522000
wheat       .forest      .UE          0.0039024374
wheat       .forest      .USA         2.5020879790
wheat       .forest      .TREG        0.0000000000
wheat       .ressource   .rdm         264.3335264000
wheat       .ressource   .UE          4.0297680863
wheat       .ressource   .USA         0.0346615165
wheat       .ressource   .TREG        0.0000000000
wheat       .foodind1    .rdm         716.4875800000
wheat       .foodind1    .UE          25.6199912820
wheat       .foodind1    .USA         9.7271444190
wheat       .foodind1    .TREG        0.0000000000
wheat       .foodind2    .rdm         542.3227690000
wheat       .foodind2    .UE          12.7523292361
wheat       .foodind2    .USA         8.5155051390
wheat       .foodind2    .TREG        0.0000000000
wheat       .foodind3    .rdm         1290.5705560000
wheat       .foodind3    .UE          1.6806811380
wheat       .foodind3    .USA         0.4616487701
wheat       .foodind3    .TREG        0.0000000000
wheat       .foodind4    .rdm         31057.5342000000
wheat       .foodind4    .UE          12356.1130400000
wheat       .foodind4    .USA         4988.4283800000
wheat       .foodind4    .TREG        0.0000000000
wheat       .wood        .rdm         104.3353882000
wheat       .wood        .UE          2.0758080280
wheat       .wood        .USA         0.1571356075
wheat       .wood        .TREG        0.0000000000
wheat       .manufac     .rdm         798.8487240000
wheat       .manufac     .UE          182.6950303000
wheat       .manufac     .USA         270.3708481000
wheat       .manufac     .TREG        0.0000000000
wheat       .service     .rdm         1459.4889240000
wheat       .service     .UE          622.1117779000
wheat       .service     .USA         14.4658051300
wheat       .service     .TREG        0.0000000000
wheat       .o-cereal    .rdm         344.4157349000
wheat       .o-cereal    .UE          93.0453181400
wheat       .o-cereal    .USA         0.1518125437
wheat       .o-cereal    .TREG        0.0000000000
wheat       .o-culture   .rdm         1340.6831081000
wheat       .o-culture   .UE          43.0794940200
wheat       .o-culture   .USA         2.6201123770
wheat       .o-culture   .TREG        0.0000000000
wheat       .o-animals   .rdm         3232.4093190000
wheat       .o-animals   .UE          4084.9937566400
wheat       .o-animals   .USA         174.1579928000
wheat       .o-animals   .TREG        0.0000000000
oilseeds    .wheat       .rdm         64.9816427000
oilseeds    .wheat       .UE          5.2791840626
oilseeds    .wheat       .USA         0.0092434915
oilseeds    .wheat       .TREG        0.0000000000
oilseeds    .oilseeds    .rdm         3434.9448280000
oilseeds    .oilseeds    .UE          912.6418537800
oilseeds    .oilseeds    .USA         1694.2789030000
oilseeds    .oilseeds    .TREG        0.0000000000
oilseeds    .sugar       .rdm         160.2425581500
oilseeds    .sugar       .UE          0.1341394707
oilseeds    .sugar       .USA         0.0225323863
oilseeds    .sugar       .TREG        0.0000000000
oilseeds    .lvstock     .rdm         1222.7366020000
oilseeds    .lvstock     .UE          199.4983344000
oilseeds    .lvstock     .USA         11.5799134280
oilseeds    .lvstock     .TREG        0.0000000000
oilseeds    .milk        .rdm         2217.3911738000
oilseeds    .milk        .UE          302.6802387000
oilseeds    .milk        .USA         0.5979579318
oilseeds    .milk        .TREG        0.0000000000
oilseeds    .forest      .rdm         36.6927109000
oilseeds    .forest      .UE          0.0110533363
oilseeds    .forest      .USA         0.0253658393
oilseeds    .forest      .TREG        0.0000000000
oilseeds    .ressource   .rdm         100.4066115000
oilseeds    .ressource   .UE          0.6567667120
oilseeds    .ressource   .USA         0.0225888691
oilseeds    .ressource   .TREG        0.0000000000
oilseeds    .foodind1    .rdm         273.1792143000
oilseeds    .foodind1    .UE          62.4984278238
oilseeds    .foodind1    .USA         4.2661892190
oilseeds    .foodind1    .TREG        0.0000000000
oilseeds    .foodind2    .rdm         338.7503188000
oilseeds    .foodind2    .UE          32.6386663750
oilseeds    .foodind2    .USA         27.8064506400
oilseeds    .foodind2    .TREG        0.0000000000
oilseeds    .foodind3    .rdm         1485.2564794000
oilseeds    .foodind3    .UE          3.1008654800
oilseeds    .foodind3    .USA         0.5492523569
oilseeds    .foodind3    .TREG        0.0000000000
oilseeds    .foodind4    .rdm         30246.5117000000
oilseeds    .foodind4    .UE          10997.5529800000
oilseeds    .foodind4    .USA         10777.5695360000
oilseeds    .foodind4    .TREG        0.0000000000
oilseeds    .wood        .rdm         220.9373662000
oilseeds    .wood        .UE          7.5915155400
oilseeds    .wood        .USA         0.0068318162
oilseeds    .wood        .TREG        0.0000000000
oilseeds    .manufac     .rdm         4092.7407250000
oilseeds    .manufac     .UE          453.3742210000
oilseeds    .manufac     .USA         15.7396143580
oilseeds    .manufac     .TREG        0.0000000000
oilseeds    .service     .rdm         1507.4454230000
oilseeds    .service     .UE          1552.1042190000
oilseeds    .service     .USA         28.8626700800
oilseeds    .service     .TREG        0.0000000000
oilseeds    .o-cereal    .rdm         272.9128185000
oilseeds    .o-cereal    .UE          6.6499885280
oilseeds    .o-cereal    .USA         0.2801222227
oilseeds    .o-cereal    .TREG        0.0000000000
oilseeds    .o-culture   .rdm         790.7217963000
oilseeds    .o-culture   .UE          33.6966266000
oilseeds    .o-culture   .USA         0.2002571598
oilseeds    .o-culture   .TREG        0.0000000000
oilseeds    .o-animals   .rdm         4860.7253940000
oilseeds    .o-animals   .UE          431.5291009000
oilseeds    .o-animals   .USA         1.7699312715
oilseeds    .o-animals   .TREG        0.0000000000
sugar       .wheat       .rdm         27.5623157351
sugar       .wheat       .UE          0.0152179193
sugar       .wheat       .USA         0.0070246884
sugar       .wheat       .TREG        0.0000000000
sugar       .oilseeds    .rdm         155.9104079214
sugar       .oilseeds    .UE          0.1619344503
sugar       .oilseeds    .USA         0.2476459810
sugar       .oilseeds    .TREG        0.0000000000
sugar       .sugar       .rdm         1313.4397776100
sugar       .sugar       .UE          10.6563075630
sugar       .sugar       .USA         65.2507942350
sugar       .sugar       .TREG        0.0000000000
sugar       .lvstock     .rdm         964.6867296175
sugar       .lvstock     .UE          16.2714020257
sugar       .lvstock     .USA         0.3712318472
sugar       .lvstock     .TREG        0.0000000000
sugar       .milk        .rdm         1590.8837999270
sugar       .milk        .UE          27.7226227370
sugar       .milk        .USA         0.4404264091
sugar       .milk        .TREG        0.0000000000
sugar       .forest      .rdm         16.5337459850
sugar       .forest      .UE          0.0044347942
sugar       .forest      .USA         0.0028556322
sugar       .forest      .TREG        0.0000000000
sugar       .ressource   .rdm         8.7726029520
sugar       .ressource   .UE          0.6853368497
sugar       .ressource   .USA         0.0143255415
sugar       .ressource   .TREG        0.0000000000
sugar       .foodind1    .rdm         129.6990029870
sugar       .foodind1    .UE          0.7498771584
sugar       .foodind1    .USA         0.0286405320
sugar       .foodind1    .TREG        0.0000000000
sugar       .foodind2    .rdm         213.2405281108
sugar       .foodind2    .UE          0.6222205760
sugar       .foodind2    .USA         0.5295238462
sugar       .foodind2    .TREG        0.0000000000
sugar       .foodind3    .rdm         16836.2639421000
sugar       .foodind3    .UE          5434.4034541400
sugar       .foodind3    .USA         2400.9866131700
sugar       .foodind3    .TREG        0.0000000000
sugar       .foodind4    .rdm         2758.1533297200
sugar       .foodind4    .UE          499.2891896500
sugar       .foodind4    .USA         4.5005931460
sugar       .foodind4    .TREG        0.0000000000
sugar       .wood        .rdm         95.2538065331
sugar       .wood        .UE          4.0248509240
sugar       .wood        .USA         0.0047002964
sugar       .wood        .TREG        0.0000000000
sugar       .manufac     .rdm         2314.1887157200
sugar       .manufac     .UE          148.4732982000
sugar       .manufac     .USA         1.3176977930
sugar       .manufac     .TREG        0.0000000000
sugar       .service     .rdm         768.6071455100
sugar       .service     .UE          813.5911645300
sugar       .service     .USA         2.9066131439
sugar       .service     .TREG        0.0000000000
sugar       .o-cereal    .rdm         181.3425987680
sugar       .o-cereal    .UE          0.3603560030
sugar       .o-cereal    .USA         0.4046089360
sugar       .o-cereal    .TREG        0.0000000000
sugar       .o-culture   .rdm         395.9915439660
sugar       .o-culture   .UE          3.4771581870
sugar       .o-culture   .USA         0.2349554670
sugar       .o-culture   .TREG        0.0000000000
sugar       .o-animals   .rdm         1190.7559281060
sugar       .o-animals   .UE          19.8894870390
sugar       .o-animals   .USA         0.2217058142
sugar       .o-animals   .TREG        0.0000000000
lvstock     .wheat       .rdm         511.7370323900
lvstock     .wheat       .UE          231.1625763100
lvstock     .wheat       .USA         0.0681874269
lvstock     .wheat       .TREG        0.0000000000
lvstock     .oilseeds    .rdm         343.0684881300
lvstock     .oilseeds    .UE          94.2712281700
lvstock     .oilseeds    .USA         0.1522398325
lvstock     .oilseeds    .TREG        0.0000000000
lvstock     .sugar       .rdm         205.0473448200
lvstock     .sugar       .UE          49.9634964840
lvstock     .sugar       .USA         0.0203618032
lvstock     .sugar       .TREG        0.0000000000
lvstock     .lvstock     .rdm         4556.8441170000
lvstock     .lvstock     .UE          2905.9539820000
lvstock     .lvstock     .USA         14328.8595710000
lvstock     .lvstock     .TREG        0.0000000000
lvstock     .milk        .rdm         601.7600231000
lvstock     .milk        .UE          793.5890500000
lvstock     .milk        .USA         0.2983302578
lvstock     .milk        .TREG        0.0000000000
lvstock     .forest      .rdm         56.7139985300
lvstock     .forest      .UE          0.0240494571
lvstock     .forest      .USA         0.0114434019
lvstock     .forest      .TREG        0.0000000000
lvstock     .ressource   .rdm         62.2451515000
lvstock     .ressource   .UE          0.0787702613
lvstock     .ressource   .USA         4.6766003620
lvstock     .ressource   .TREG        0.0000000000
lvstock     .foodind1    .rdm         42694.9340400000
lvstock     .foodind1    .UE          40003.8955000000
lvstock     .foodind1    .USA         45687.7964400000
lvstock     .foodind1    .TREG        0.0000000000
lvstock     .foodind2    .rdm         563.2388137000
lvstock     .foodind2    .UE          25.4141378100
lvstock     .foodind2    .USA         3.3469905436
lvstock     .foodind2    .TREG        0.0000000000
lvstock     .foodind3    .rdm         660.0187166000
lvstock     .foodind3    .UE          5.4737844500
lvstock     .foodind3    .USA         0.0430812987
lvstock     .foodind3    .TREG        0.0000000000
lvstock     .foodind4    .rdm         3693.3073070000
lvstock     .foodind4    .UE          424.9895630000
lvstock     .foodind4    .USA         142.5204634300
lvstock     .foodind4    .TREG        0.0000000000
lvstock     .wood        .rdm         65.8710746300
lvstock     .wood        .UE          1.1616620420
lvstock     .wood        .USA         0.0695341503
lvstock     .wood        .TREG        0.0000000000
lvstock     .manufac     .rdm         3900.3834830000
lvstock     .manufac     .UE          269.0098015000
lvstock     .manufac     .USA         205.5095414300
lvstock     .manufac     .TREG        0.0000000000
lvstock     .service     .rdm         2247.2605330000
lvstock     .service     .UE          1414.6191394000
lvstock     .service     .USA         425.3912930700
lvstock     .service     .TREG        0.0000000000
lvstock     .o-cereal    .rdm         2535.5880204000
lvstock     .o-cereal    .UE          124.8789442300
lvstock     .o-cereal    .USA         0.2945945664
lvstock     .o-cereal    .TREG        0.0000000000
lvstock     .o-culture   .rdm         2037.6963008000
lvstock     .o-culture   .UE          224.4269515000
lvstock     .o-culture   .USA         0.2309852334
lvstock     .o-culture   .TREG        0.0000000000
lvstock     .o-animals   .rdm         3001.9144824000
lvstock     .o-animals   .UE          842.2370535000
lvstock     .o-animals   .USA         0.2426140604
lvstock     .o-animals   .TREG        0.0000000000
milk        .wheat       .rdm         757.1342359479
milk        .wheat       .UE          24.0502364120
milk        .wheat       .USA         0.2288354760
milk        .wheat       .TREG        0.0000000000
milk        .oilseeds    .rdm         740.3855523962
milk        .oilseeds    .UE          5.7664706890
milk        .oilseeds    .USA         0.4628161692
milk        .oilseeds    .TREG        0.0000000000
milk        .sugar       .rdm         461.0909140285
milk        .sugar       .UE          6.3574828087
milk        .sugar       .USA         0.0624144168
milk        .sugar       .TREG        0.0000000000
milk        .lvstock     .rdm         1462.8638386500
milk        .lvstock     .UE          5431.4769889170
milk        .lvstock     .USA         224.9467866010
milk        .lvstock     .TREG        0.0000000000
milk        .milk        .rdm         3776.1597522900
milk        .milk        .UE          2435.5078913000
milk        .milk        .USA         1.8013275820
milk        .milk        .TREG        0.0000000000
milk        .forest      .rdm         123.1334385304
milk        .forest      .UE          0.0128049394
milk        .forest      .USA         0.0082289102
milk        .forest      .TREG        0.0000000000
milk        .ressource   .rdm         45.3065890100
milk        .ressource   .UE          0.1081546805
milk        .ressource   .USA         0.0338699631
milk        .ressource   .TREG        0.0000000000
milk        .foodind1    .rdm         11521.6601436800
milk        .foodind1    .UE          12.4054678600
milk        .foodind1    .USA         19.6783780798
milk        .foodind1    .TREG        0.0000000000
milk        .foodind2    .rdm         36180.3201473000
milk        .foodind2    .UE          44137.5788163000
milk        .foodind2    .USA         21748.0249766700
milk        .foodind2    .TREG        0.0000000000
milk        .foodind3    .rdm         1160.6979091650
milk        .foodind3    .UE          0.4073707687
milk        .foodind3    .USA         0.3873870600
milk        .foodind3    .TREG        0.0000000000
milk        .foodind4    .rdm         4676.7497579100
milk        .foodind4    .UE          1171.4876335100
milk        .foodind4    .USA         1064.5083148700
milk        .foodind4    .TREG        0.0000000000
milk        .wood        .rdm         120.4640070755
milk        .wood        .UE          0.2285665619
milk        .wood        .USA         0.0118950009
milk        .wood        .TREG        0.0000000000
milk        .manufac     .rdm         2487.5747633200
milk        .manufac     .UE          77.1954422360
milk        .manufac     .USA         48.4118650630
milk        .manufac     .TREG        0.0000000000
milk        .service     .rdm         4267.2869065000
milk        .service     .UE          907.8642655200
milk        .service     .USA         21.6836753000
milk        .service     .TREG        0.0000000000
milk        .o-cereal    .rdm         1905.1265914980
milk        .o-cereal    .UE          12.6610243525
milk        .o-cereal    .USA         0.8028931799
milk        .o-cereal    .TREG        0.0000000000
milk        .o-culture   .rdm         2432.3881514730
milk        .o-culture   .UE          76.3387604050
milk        .o-culture   .USA         0.4668806826
milk        .o-culture   .TREG        0.0000000000
milk        .o-animals   .rdm         964.7778751460
milk        .o-animals   .UE          1724.8764212760
milk        .o-animals   .USA         0.1618786529
milk        .o-animals   .TREG        0.0000000000
forest      .wheat       .rdm         64.8303701600
forest      .wheat       .UE          0.5510214460
forest      .wheat       .USA         0.0038075748
forest      .wheat       .TREG        0.0000000000
forest      .oilseeds    .rdm         69.7576573000
forest      .oilseeds    .UE          0.3129338217
forest      .oilseeds    .USA         0.0337104291
forest      .oilseeds    .TREG        0.0000000000
forest      .sugar       .rdm         42.7976723900
forest      .sugar       .UE          0.2081641053
forest      .sugar       .USA         0.0015146262
forest      .sugar       .TREG        0.0000000000
forest      .lvstock     .rdm         134.5232197700
forest      .lvstock     .UE          1.6828286600
forest      .lvstock     .USA         0.6699004706
forest      .lvstock     .TREG        0.0000000000
forest      .milk        .rdm         132.8619870700
forest      .milk        .UE          1.4334150970
forest      .milk        .USA         0.1039631504
forest      .milk        .TREG        0.0000000000
forest      .forest      .rdm         7482.3369060000
forest      .forest      .UE          485.7017286000
forest      .forest      .USA         387.9110577000
forest      .forest      .TREG        0.0000000000
forest      .ressource   .rdm         969.9883497000
forest      .ressource   .UE          74.5915603310
forest      .ressource   .USA         0.8008835467
forest      .ressource   .TREG        0.0000000000
forest      .foodind1    .rdm         192.4829494200
forest      .foodind1    .UE          294.3131507100
forest      .foodind1    .USA         0.0528317899
forest      .foodind1    .TREG        0.0000000000
forest      .foodind2    .rdm         68.8918971600
forest      .foodind2    .UE          330.3680260000
forest      .foodind2    .USA         0.0884857780
forest      .foodind2    .TREG        0.0000000000
forest      .foodind3    .rdm         324.2906958500
forest      .foodind3    .UE          25.7288635000
forest      .foodind3    .USA         0.0333500883
forest      .foodind3    .TREG        0.0000000000
forest      .foodind4    .rdm         1899.0125560000
forest      .foodind4    .UE          508.2934270000
forest      .foodind4    .USA         41.0682597400
forest      .foodind4    .TREG        0.0000000000
forest      .wood        .rdm         32536.0644300000
forest      .wood        .UE          6581.3480270000
forest      .wood        .USA         7803.9880070000
forest      .wood        .TREG        0.0000000000
forest      .manufac     .rdm         19818.6606500000
forest      .manufac     .UE          7612.0278300000
forest      .manufac     .USA         1338.4117501000
forest      .manufac     .TREG        0.0000000000
forest      .service     .rdm         1923.3435560000
forest      .service     .UE          1098.1173700000
forest      .service     .USA         41.7424127700
forest      .service     .TREG        0.0000000000
forest      .o-cereal    .rdm         259.4259615900
forest      .o-cereal    .UE          1.5092255522
forest      .o-cereal    .USA         0.6015629580
forest      .o-cereal    .TREG        0.0000000000
forest      .o-culture   .rdm         1205.5020945000
forest      .o-culture   .UE          2.7278915230
forest      .o-culture   .USA         0.5511628913
forest      .o-culture   .TREG        0.0000000000
forest      .o-animals   .rdm         304.7370678000
forest      .o-animals   .UE          27.0694237000
forest      .o-animals   .USA         0.0465111281
forest      .o-animals   .TREG        0.0000000000
ressource   .wheat       .rdm         2948.7560613000
ressource   .wheat       .UE          364.8010810000
ressource   .wheat       .USA         866.5314345600
ressource   .wheat       .TREG        0.0000000000
ressource   .oilseeds    .rdm         971.2875962000
ressource   .oilseeds    .UE          172.8113488300
ressource   .oilseeds    .USA         1792.4345500100
ressource   .oilseeds    .TREG        0.0000000000
ressource   .sugar       .rdm         642.6450222300
ressource   .sugar       .UE          109.3567752800
ressource   .sugar       .USA         193.0457045400
ressource   .sugar       .TREG        0.0000000000
ressource   .lvstock     .rdm         1136.8061063000
ressource   .lvstock     .UE          663.1416057000
ressource   .lvstock     .USA         2475.7309265000
ressource   .lvstock     .TREG        0.0000000000
ressource   .milk        .rdm         2730.9264260000
ressource   .milk        .UE          804.6726306000
ressource   .milk        .USA         2245.4107360000
ressource   .milk        .TREG        0.0000000000
ressource   .forest      .rdm         844.4693370000
ressource   .forest      .UE          125.0280699900
ressource   .forest      .USA         360.3070517100
ressource   .forest      .TREG        0.0000000000
ressource   .ressource   .rdm         252019.7074000000
ressource   .ressource   .UE          58027.0703000000
ressource   .ressource   .USA         89341.5576300000
ressource   .ressource   .TREG        0.0000000000
ressource   .foodind1    .rdm         1787.9214520000
ressource   .foodind1    .UE          1683.5388390000
ressource   .foodind1    .USA         1232.7042757200
ressource   .foodind1    .TREG        0.0000000000
ressource   .foodind2    .rdm         1376.3038408000
ressource   .foodind2    .UE          1257.6026482000
ressource   .foodind2    .USA         649.7869912200
ressource   .foodind2    .TREG        0.0000000000
ressource   .foodind3    .rdm         1267.5681116000
ressource   .foodind3    .UE          244.4331288000
ressource   .foodind3    .USA         172.6683290140
ressource   .foodind3    .TREG        0.0000000000
ressource   .foodind4    .rdm         14811.8168770000
ressource   .foodind4    .UE          6087.4727190000
ressource   .foodind4    .USA         4431.5403362000
ressource   .foodind4    .TREG        0.0000000000
ressource   .wood        .rdm         11624.6608950000
ressource   .wood        .UE          1983.4865160000
ressource   .wood        .USA         2357.4285163000
ressource   .wood        .TREG        0.0000000000
ressource   .manufac     .rdm         598922.5470000000
ressource   .manufac     .UE          176276.6015000000
ressource   .manufac     .USA         218299.4143000000
ressource   .manufac     .TREG        0.0000000000
ressource   .service     .rdm         130064.7650100000
ressource   .service     .UE          57784.7094400000
ressource   .service     .USA         97031.3172500000
ressource   .service     .TREG        0.0000000000
ressource   .o-cereal    .rdm         3593.8188199000
ressource   .o-cereal    .UE          433.6498377000
ressource   .o-cereal    .USA         3455.8188519000
ressource   .o-cereal    .TREG        0.0000000000
ressource   .o-culture   .rdm         7558.9591350000
ressource   .o-culture   .UE          2463.6301290000
ressource   .o-culture   .USA         4146.1182350000
ressource   .o-culture   .TREG        0.0000000000
ressource   .o-animals   .rdm         2595.7792240000
ressource   .o-animals   .UE          1351.1363350000
ressource   .o-animals   .USA         2148.0614542000
ressource   .o-animals   .TREG        0.0000000000
foodind1    .wheat       .rdm         16.7486112600
foodind1    .wheat       .UE          0.0016430527
foodind1    .wheat       .USA         0.0042056572
foodind1    .wheat       .TREG        0.0000000000
foodind1    .oilseeds    .rdm         6.0211746090
foodind1    .oilseeds    .UE          0.0003424692
foodind1    .oilseeds    .USA         0.0020858854
foodind1    .oilseeds    .TREG        0.0000000000
foodind1    .sugar       .rdm         5.8381109270
foodind1    .sugar       .UE          0.0003014455
foodind1    .sugar       .USA         0.0003490963
foodind1    .sugar       .TREG        0.0000000000
foodind1    .lvstock     .rdm         455.7544126000
foodind1    .lvstock     .UE          11.4096605450
foodind1    .lvstock     .USA         69.4847094800
foodind1    .lvstock     .TREG        0.0000000000
foodind1    .milk        .rdm         38.0066232800
foodind1    .milk        .UE          19.8380598800
foodind1    .milk        .USA         1.1096603585
foodind1    .milk        .TREG        0.0000000000
foodind1    .forest      .rdm         57.1652908400
foodind1    .forest      .UE          0.2864016116
foodind1    .forest      .USA         233.8229827900
foodind1    .forest      .TREG        0.0000000000
foodind1    .ressource   .rdm         218.2749365000
foodind1    .ressource   .UE          60.9495288072
foodind1    .ressource   .USA         45.4435888300
foodind1    .ressource   .TREG        0.0000000000
foodind1    .foodind1    .rdm         25429.1191300000
foodind1    .foodind1    .UE          15851.6306300000
foodind1    .foodind1    .USA         18238.4153040000
foodind1    .foodind1    .TREG        0.0000000000
foodind1    .foodind2    .rdm         252.0586934000
foodind1    .foodind2    .UE          75.1665516000
foodind1    .foodind2    .USA         19.8258653880
foodind1    .foodind2    .TREG        0.0000000000
foodind1    .foodind3    .rdm         57.4495015100
foodind1    .foodind3    .UE          37.0322916600
foodind1    .foodind3    .USA         0.2483116404
foodind1    .foodind3    .TREG        0.0000000000
foodind1    .foodind4    .rdm         8004.7646500000
foodind1    .foodind4    .UE          5647.0509000000
foodind1    .foodind4    .USA         3171.2047849000
foodind1    .foodind4    .TREG        0.0000000000
foodind1    .wood        .rdm         123.2137796000
foodind1    .wood        .UE          449.2628784000
foodind1    .wood        .USA         1.3225774038
foodind1    .wood        .TREG        0.0000000000
foodind1    .manufac     .rdm         14274.5063300000
foodind1    .manufac     .UE          5415.9052700000
foodind1    .manufac     .USA         1795.7886168000
foodind1    .manufac     .TREG        0.0000000000
foodind1    .service     .rdm         31285.6826500000
foodind1    .service     .UE          19809.9182400000
foodind1    .service     .USA         19794.8075920000
foodind1    .service     .TREG        0.0000000000
foodind1    .o-cereal    .rdm         19.7151346200
foodind1    .o-cereal    .UE          0.0021107221
foodind1    .o-cereal    .USA         0.0126337001
foodind1    .o-cereal    .TREG        0.0000000000
foodind1    .o-culture   .rdm         135.1239014000
foodind1    .o-culture   .UE          3.1592029655
foodind1    .o-culture   .USA         4.8710826020
foodind1    .o-culture   .TREG        0.0000000000
foodind1    .o-animals   .rdm         953.7689435000
foodind1    .o-animals   .UE          128.6952169000
foodind1    .o-animals   .USA         337.9965773000
foodind1    .o-animals   .TREG        0.0000000000
foodind2    .wheat       .rdm         15.0403943000
foodind2    .wheat       .UE          0.0006316458
foodind2    .wheat       .USA         0.0002778789
foodind2    .wheat       .TREG        0.0000000000
foodind2    .oilseeds    .rdm         6.2631158840
foodind2    .oilseeds    .UE          0.0002798222
foodind2    .oilseeds    .USA         0.0004292625
foodind2    .oilseeds    .TREG        0.0000000000
foodind2    .sugar       .rdm         3.1602537229
foodind2    .sugar       .UE          0.0002001093
foodind2    .sugar       .USA         0.0000606098
foodind2    .sugar       .TREG        0.0000000000
foodind2    .lvstock     .rdm         291.7602505000
foodind2    .lvstock     .UE          734.7065890000
foodind2    .lvstock     .USA         3.8712488990
foodind2    .lvstock     .TREG        0.0000000000
foodind2    .milk        .rdm         139.1155339000
foodind2    .milk        .UE          148.4639908000
foodind2    .milk        .USA         0.0548092303
foodind2    .milk        .TREG        0.0000000000
foodind2    .forest      .rdm         25.5713022770
foodind2    .forest      .UE          11.1560040503
foodind2    .forest      .USA         0.2504062819
foodind2    .forest      .TREG        0.0000000000
foodind2    .ressource   .rdm         1069.0902729000
foodind2    .ressource   .UE          43.5706086641
foodind2    .ressource   .USA         19.4184395810
foodind2    .ressource   .TREG        0.0000000000
foodind2    .foodind1    .rdm         476.8338320000
foodind2    .foodind1    .UE          501.5371550000
foodind2    .foodind1    .USA         6.9538007820
foodind2    .foodind1    .TREG        0.0000000000
foodind2    .foodind2    .rdm         13237.4719200000
foodind2    .foodind2    .UE          9406.9736300000
foodind2    .foodind2    .USA         8984.3135950000
foodind2    .foodind2    .TREG        0.0000000000
foodind2    .foodind3    .rdm         76.6015063000
foodind2    .foodind3    .UE          91.0767431000
foodind2    .foodind3    .USA         0.1679260410
foodind2    .foodind3    .TREG        0.0000000000
foodind2    .foodind4    .rdm         8039.7524400000
foodind2    .foodind4    .UE          7907.7678200000
foodind2    .foodind4    .USA         2369.9841997000
foodind2    .foodind4    .TREG        0.0000000000
foodind2    .wood        .rdm         11.5828733400
foodind2    .wood        .UE          14.9923243900
foodind2    .wood        .USA         0.0289958729
foodind2    .wood        .TREG        0.0000000000
foodind2    .manufac     .rdm         2181.8295920000
foodind2    .manufac     .UE          687.4297025000
foodind2    .manufac     .USA         82.2884306800
foodind2    .manufac     .TREG        0.0000000000
foodind2    .service     .rdm         10105.5638500000
foodind2    .service     .UE          11111.4687500000
foodind2    .service     .USA         13935.6611240000
foodind2    .service     .TREG        0.0000000000
foodind2    .o-cereal    .rdm         12.6346571500
foodind2    .o-cereal    .UE          0.0007896933
foodind2    .o-cereal    .USA         0.0012662813
foodind2    .o-cereal    .TREG        0.0000000000
foodind2    .o-culture   .rdm         82.9533624400
foodind2    .o-culture   .UE          3.2746371311
foodind2    .o-culture   .USA         0.2518820007
foodind2    .o-culture   .TREG        0.0000000000
foodind2    .o-animals   .rdm         423.7290135000
foodind2    .o-animals   .UE          90.3046760000
foodind2    .o-animals   .USA         17.4770558350
foodind2    .o-animals   .TREG        0.0000000000
foodind3    .wheat       .rdm         52.6102771800
foodind3    .wheat       .UE          0.0855900131
foodind3    .wheat       .USA         0.0019349098
foodind3    .wheat       .TREG        0.0000000000
foodind3    .oilseeds    .rdm         67.1063542300
foodind3    .oilseeds    .UE          0.0678494233
foodind3    .oilseeds    .USA         0.0087111250
foodind3    .oilseeds    .TREG        0.0000000000
foodind3    .sugar       .rdm         42.5733332900
foodind3    .sugar       .UE          0.0688394509
foodind3    .sugar       .USA         0.0013600710
foodind3    .sugar       .TREG        0.0000000000
foodind3    .lvstock     .rdm         303.5399551000
foodind3    .lvstock     .UE          112.0257750900
foodind3    .lvstock     .USA         107.8735485000
foodind3    .lvstock     .TREG        0.0000000000
foodind3    .milk        .rdm         512.2671130000
foodind3    .milk        .UE          159.6313493000
foodind3    .milk        .USA         54.8058271000
foodind3    .milk        .TREG        0.0000000000
foodind3    .forest      .rdm         11.4231236000
foodind3    .forest      .UE          1.9832170795
foodind3    .forest      .USA         0.1951450855
foodind3    .forest      .TREG        0.0000000000
foodind3    .ressource   .rdm         136.1843718000
foodind3    .ressource   .UE          4.5627547034
foodind3    .ressource   .USA         1.9178313030
foodind3    .ressource   .TREG        0.0000000000
foodind3    .foodind1    .rdm         348.2904570000
foodind3    .foodind1    .UE          74.2657223000
foodind3    .foodind1    .USA         6.7574799100
foodind3    .foodind1    .TREG        0.0000000000
foodind3    .foodind2    .rdm         828.3122020000
foodind3    .foodind2    .UE          846.8603210000
foodind3    .foodind2    .USA         268.3846357000
foodind3    .foodind2    .TREG        0.0000000000
foodind3    .foodind3    .rdm         3557.5864200000
foodind3    .foodind3    .UE          2744.2692300000
foodind3    .foodind3    .USA         2093.6241740000
foodind3    .foodind3    .TREG        0.0000000000
foodind3    .foodind4    .rdm         16702.5840000000
foodind3    .foodind4    .UE          8180.2390100000
foodind3    .foodind4    .USA         3429.4305440000
foodind3    .foodind4    .TREG        0.0000000000
foodind3    .wood        .rdm         5.0982298900
foodind3    .wood        .UE          2.2768735550
foodind3    .wood        .USA         0.0055012514
foodind3    .wood        .TREG        0.0000000000
foodind3    .manufac     .rdm         1024.8278200000
foodind3    .manufac     .UE          675.2224120000
foodind3    .manufac     .USA         19.5894599000
foodind3    .manufac     .TREG        0.0000000000
foodind3    .service     .rdm         3687.7944940000
foodind3    .service     .UE          2043.6506350000
foodind3    .service     .USA         1018.2339020000
foodind3    .service     .TREG        0.0000000000
foodind3    .o-cereal    .rdm         102.7448453000
foodind3    .o-cereal    .UE          0.2115431778
foodind3    .o-cereal    .USA         0.0259259583
foodind3    .o-cereal    .TREG        0.0000000000
foodind3    .o-culture   .rdm         511.0791395000
foodind3    .o-culture   .UE          2.2235946600
foodind3    .o-culture   .USA         0.2373500986
foodind3    .o-culture   .TREG        0.0000000000
foodind3    .o-animals   .rdm         658.2818600000
foodind3    .o-animals   .UE          266.2725371000
foodind3    .o-animals   .USA         13.4489689100
foodind3    .o-animals   .TREG        0.0000000000
foodind4    .wheat       .rdm         440.0120736000
foodind4    .wheat       .UE          310.0878730000
foodind4    .wheat       .USA         0.0232946593
foodind4    .wheat       .TREG        0.0000000000
foodind4    .oilseeds    .rdm         599.8895109000
foodind4    .oilseeds    .UE          52.4992714400
foodind4    .oilseeds    .USA         0.1340253745
foodind4    .oilseeds    .TREG        0.0000000000
foodind4    .sugar       .rdm         386.4401515000
foodind4    .sugar       .UE          74.3887524900
foodind4    .sugar       .USA         0.0217342481
foodind4    .sugar       .TREG        0.0000000000
foodind4    .lvstock     .rdm         7284.4348120000
foodind4    .lvstock     .UE          7722.7017260000
foodind4    .lvstock     .USA         6312.8230000000
foodind4    .lvstock     .TREG        0.0000000000
foodind4    .milk        .rdm         7838.9603240000
foodind4    .milk        .UE          10412.7204600000
foodind4    .milk        .USA         3463.1136770000
foodind4    .milk        .TREG        0.0000000000
foodind4    .forest      .rdm         500.2924006000
foodind4    .forest      .UE          143.3741149000
foodind4    .forest      .USA         494.4148022000
foodind4    .forest      .TREG        0.0000000000
foodind4    .ressource   .rdm         1595.6581450000
foodind4    .ressource   .UE          128.2451994800
foodind4    .ressource   .USA         83.8503193600
foodind4    .ressource   .TREG        0.0000000000
foodind4    .foodind1    .rdm         3447.0125680000
foodind4    .foodind1    .UE          3448.9378680000
foodind4    .foodind1    .USA         586.8194048000
foodind4    .foodind1    .TREG        0.0000000000
foodind4    .foodind2    .rdm         4137.5773350000
foodind4    .foodind2    .UE          2683.8380750000
foodind4    .foodind2    .USA         1065.1721653000
foodind4    .foodind2    .TREG        0.0000000000
foodind4    .foodind3    .rdm         1729.5985670000
foodind4    .foodind3    .UE          773.1863860000
foodind4    .foodind3    .USA         2.4356842300
foodind4    .foodind3    .TREG        0.0000000000
foodind4    .foodind4    .rdm         148310.8162000000
foodind4    .foodind4    .UE          59597.8301000000
foodind4    .foodind4    .USA         45635.7455900000
foodind4    .foodind4    .TREG        0.0000000000
foodind4    .wood        .rdm         250.2982675000
foodind4    .wood        .UE          72.4490929000
foodind4    .wood        .USA         76.4876862000
foodind4    .wood        .TREG        0.0000000000
foodind4    .manufac     .rdm         16567.0663800000
foodind4    .manufac     .UE          9211.5078100000
foodind4    .manufac     .USA         2236.4210250000
foodind4    .manufac     .TREG        0.0000000000
foodind4    .service     .rdm         112555.7265000000
foodind4    .service     .UE          81017.2373200000
foodind4    .service     .USA         58060.5483800000
foodind4    .service     .TREG        0.0000000000
foodind4    .o-cereal    .rdm         1459.6075170000
foodind4    .o-cereal    .UE          175.7880972000
foodind4    .o-cereal    .USA         0.4644010369
foodind4    .o-cereal    .TREG        0.0000000000
foodind4    .o-culture   .rdm         6531.5003660000
foodind4    .o-culture   .UE          795.1622690000
foodind4    .o-culture   .USA         153.1876127000
foodind4    .o-culture   .TREG        0.0000000000
foodind4    .o-animals   .rdm         44633.7478500000
foodind4    .o-animals   .UE          24136.2023600000
foodind4    .o-animals   .USA         10588.5073250000
foodind4    .o-animals   .TREG        0.0000000000
wood        .wheat       .rdm         50.3583545300
wood        .wheat       .UE          68.4691315000
wood        .wheat       .USA         5.1076897950
wood        .wheat       .TREG        0.0000000000
wood        .oilseeds    .rdm         27.4075884900
wood        .oilseeds    .UE          22.4887914600
wood        .oilseeds    .USA         6.7942646780
wood        .oilseeds    .TREG        0.0000000000
wood        .sugar       .rdm         22.2657978500
wood        .sugar       .UE          19.4804754400
wood        .sugar       .USA         2.3488627700
wood        .sugar       .TREG        0.0000000000
wood        .lvstock     .rdm         79.3961506000
wood        .lvstock     .UE          53.8462601000
wood        .lvstock     .USA         13.8893568500
wood        .lvstock     .TREG        0.0000000000
wood        .milk        .rdm         145.1032181000
wood        .milk        .UE          83.3327293000
wood        .milk        .USA         30.5680489200
wood        .milk        .TREG        0.0000000000
wood        .forest      .rdm         229.2007214000
wood        .forest      .UE          15.4710908200
wood        .forest      .USA         2.5256565180
wood        .forest      .TREG        0.0000000000
wood        .ressource   .rdm         2458.3439980000
wood        .ressource   .UE          115.9387322000
wood        .ressource   .USA         371.4487575000
wood        .ressource   .TREG        0.0000000000
wood        .foodind1    .rdm         112.0686531000
wood        .foodind1    .UE          51.6904526000
wood        .foodind1    .USA         0.2403402295
wood        .foodind1    .TREG        0.0000000000
wood        .foodind2    .rdm         108.2872887000
wood        .foodind2    .UE          42.7225280200
wood        .foodind2    .USA         14.5620693100
wood        .foodind2    .TREG        0.0000000000
wood        .foodind3    .rdm         69.2227783600
wood        .foodind3    .UE          12.9726309800
wood        .foodind3    .USA         0.0152709743
wood        .foodind3    .TREG        0.0000000000
wood        .foodind4    .rdm         1130.8574220000
wood        .foodind4    .UE          439.0608140000
wood        .foodind4    .USA         90.4677982000
wood        .foodind4    .TREG        0.0000000000
wood        .wood        .rdm         42361.0253700000
wood        .wood        .UE          32036.9053000000
wood        .wood        .USA         39589.3832900000
wood        .wood        .TREG        0.0000000000
wood        .manufac     .rdm         109276.3926000000
wood        .manufac     .UE          36460.3281000000
wood        .manufac     .USA         73155.0888500000
wood        .manufac     .TREG        0.0000000000
wood        .service     .rdm         14889.8549400000
wood        .service     .UE          6457.6584500000
wood        .service     .USA         6948.5321060000
wood        .service     .TREG        0.0000000000
wood        .o-cereal    .rdm         140.4087640000
wood        .o-cereal    .UE          72.1555061000
wood        .o-cereal    .USA         12.4954277000
wood        .o-cereal    .TREG        0.0000000000
wood        .o-culture   .rdm         1159.0546720000
wood        .o-culture   .UE          154.9784240000
wood        .o-culture   .USA         782.1016310000
wood        .o-culture   .TREG        0.0000000000
wood        .o-animals   .rdm         620.1616666000
wood        .o-animals   .UE          118.3674320000
wood        .o-animals   .USA         8.4426292200
wood        .o-animals   .TREG        0.0000000000
manufac     .wheat       .rdm         8953.1606400000
manufac     .wheat       .UE          6215.7510900000
manufac     .wheat       .USA         1711.2586080000
manufac     .wheat       .TREG        0.0000000000
manufac     .oilseeds    .rdm         5959.4737600000
manufac     .oilseeds    .UE          2085.5117170000
manufac     .oilseeds    .USA         2922.6768810000
manufac     .oilseeds    .TREG        0.0000000000
manufac     .sugar       .rdm         4223.2936390000
manufac     .sugar       .UE          1876.3889770000
manufac     .sugar       .USA         289.9106786000
manufac     .sugar       .TREG        0.0000000000
manufac     .lvstock     .rdm         6148.6165800000
manufac     .lvstock     .UE          3405.6599100000
manufac     .lvstock     .USA         2447.3485120000
manufac     .lvstock     .TREG        0.0000000000
manufac     .milk        .rdm         8424.5720300000
manufac     .milk        .UE          5066.1893300000
manufac     .milk        .USA         801.1154784000
manufac     .milk        .TREG        0.0000000000
manufac     .forest      .rdm         8253.9626400000
manufac     .forest      .UE          1285.3338320000
manufac     .forest      .USA         669.7511211000
manufac     .forest      .TREG        0.0000000000
manufac     .ressource   .rdm         160383.8596000000
manufac     .ressource   .UE          33230.1416000000
manufac     .ressource   .USA         52280.7192100000
manufac     .ressource   .TREG        0.0000000000
manufac     .foodind1    .rdm         8299.3535100000
manufac     .foodind1    .UE          8233.5871600000
manufac     .foodind1    .USA         4384.4138440000
manufac     .foodind1    .TREG        0.0000000000
manufac     .foodind2    .rdm         8867.6573500000
manufac     .foodind2    .UE          8930.4539800000
manufac     .foodind2    .USA         5270.8681990000
manufac     .foodind2    .TREG        0.0000000000
manufac     .foodind3    .rdm         5814.6788300000
manufac     .foodind3    .UE          1267.0192570000
manufac     .foodind3    .USA         339.3729955000
manufac     .foodind3    .TREG        0.0000000000
manufac     .foodind4    .rdm         109283.7735000000
manufac     .foodind4    .UE          51751.6182000000
manufac     .foodind4    .USA         50494.0351100000
manufac     .foodind4    .TREG        0.0000000000
manufac     .wood        .rdm         34473.9013900000
manufac     .wood        .UE          22478.8530800000
manufac     .wood        .USA         27268.0126800000
manufac     .wood        .TREG        0.0000000000
manufac     .manufac     .rdm         4093611.0600000000
manufac     .manufac     .UE          2044111.9430000000
manufac     .manufac     .USA         1459117.5990000000
manufac     .manufac     .TREG        0.0000000000
manufac     .service     .rdm         1049664.1880000000
manufac     .service     .UE          615774.1260000000
manufac     .service     .USA         609872.6646000000
manufac     .service     .TREG        0.0000000000
manufac     .o-cereal    .rdm         27765.7070200000
manufac     .o-cereal    .UE          5959.1684600000
manufac     .o-cereal    .USA         10127.5433300000
manufac     .o-cereal    .TREG        0.0000000000
manufac     .o-culture   .rdm         67170.8906000000
manufac     .o-culture   .UE          13666.2417000000
manufac     .o-culture   .USA         8025.4702180000
manufac     .o-culture   .TREG        0.0000000000
manufac     .o-animals   .rdm         20498.0063700000
manufac     .o-animals   .UE          5625.3903800000
manufac     .o-animals   .USA         2036.6546360000
manufac     .o-animals   .TREG        0.0000000000
service     .wheat       .rdm         6590.6165170000
service     .wheat       .UE          2682.0365910000
service     .wheat       .USA         1808.3434181000
service     .wheat       .TREG        883.3418285150
service     .oilseeds    .rdm         3342.4890245000
service     .oilseeds    .UE          1581.2783309000
service     .oilseeds    .USA         3561.7949340000
service     .oilseeds    .TREG        1398.7735513900
service     .sugar       .rdm         3031.3136396000
service     .sugar       .UE          1093.1912380000
service     .sugar       .USA         276.8041202400
service     .sugar       .TREG        2.4797724560
service     .lvstock     .rdm         8782.6712680000
service     .lvstock     .UE          6809.9954510000
service     .lvstock     .USA         9908.7146030000
service     .lvstock     .TREG        195.6905680000
service     .milk        .rdm         9986.1932420000
service     .milk        .UE          7934.7061490000
service     .milk        .USA         4798.5008030000
service     .milk        .TREG        0.0000000000
service     .forest      .rdm         14479.1363190000
service     .forest      .UE          2726.1134265000
service     .forest      .USA         5127.6466382000
service     .forest      .TREG        1409.2230465000
service     .ressource   .rdm         182065.6482000000
service     .ressource   .UE          38931.0092600000
service     .ressource   .USA         78920.3442100000
service     .ressource   .TREG        27791.8853800000
service     .foodind1    .rdm         25503.2342300000
service     .foodind1    .UE          22973.7020100000
service     .foodind1    .USA         8826.2384470000
service     .foodind1    .TREG        2410.0005550000
service     .foodind2    .rdm         13209.4781980000
service     .foodind2    .UE          18727.0541540000
service     .foodind2    .USA         7268.7236900000
service     .foodind2    .TREG        1865.4701198000
service     .foodind3    .rdm         9793.1069950000
service     .foodind3    .UE          3889.2789110000
service     .foodind3    .USA         1315.7704381000
service     .foodind3    .TREG        915.2591909200
service     .foodind4    .rdm         149629.3397300000
service     .foodind4    .UE          99175.2299600000
service     .foodind4    .USA         74051.7228200000
service     .foodind4    .TREG        11678.4371800000
service     .wood        .rdm         33689.8628700000
service     .wood        .UE          28077.6006200000
service     .wood        .USA         29656.1239890000
service     .wood        .TREG        7571.8080700000
service     .manufac     .rdm         1451515.8828000000
service     .manufac     .UE          987209.6953000000
service     .manufac     .USA         804787.5468999999
service     .manufac     .TREG        142506.4750000000
service     .service     .rdm         2302275.6880000000
service     .service     .UE          2071471.9380000000
service     .service     .USA         2164725.4063000000
service     .service     .TREG        0.0000000000
service     .o-cereal    .rdm         17737.9097810000
service     .o-cereal    .UE          3329.2526010000
service     .o-cereal    .USA         9773.6896540000
service     .o-cereal    .TREG        2173.6780302000
service     .o-culture   .rdm         43594.9823800000
service     .o-culture   .UE          15704.1749770000
service     .o-culture   .USA         12181.1013600000
service     .o-culture   .TREG        8903.9643680000
service     .o-animals   .rdm         26945.8423300000
service     .o-animals   .UE          17438.8595310000
service     .o-animals   .USA         5586.1659800000
service     .o-animals   .TREG        1665.6313160000
o-cereal    .wheat       .rdm         281.5357433000
o-cereal    .wheat       .UE          80.1307366300
o-cereal    .wheat       .USA         0.0111373075
o-cereal    .wheat       .TREG        0.0000000000
o-cereal    .oilseeds    .rdm         593.6039086000
o-cereal    .oilseeds    .UE          20.8868255300
o-cereal    .oilseeds    .USA         0.1915844062
o-cereal    .oilseeds    .TREG        0.0000000000
o-cereal    .sugar       .rdm         396.1747224300
o-cereal    .sugar       .UE          15.3299401750
o-cereal    .sugar       .USA         0.0261522870
o-cereal    .sugar       .TREG        0.0000000000
o-cereal    .lvstock     .rdm         6348.5754400000
o-cereal    .lvstock     .UE          1642.9546652000
o-cereal    .lvstock     .USA         15728.6882530000
o-cereal    .lvstock     .TREG        0.0000000000
o-cereal    .milk        .rdm         6700.2870440000
o-cereal    .milk        .UE          2367.8855950000
o-cereal    .milk        .USA         8503.3473630000
o-cereal    .milk        .TREG        0.0000000000
o-cereal    .forest      .rdm         151.6245704000
o-cereal    .forest      .UE          0.1445169487
o-cereal    .forest      .USA         16.3574130190
o-cereal    .forest      .TREG        0.0000000000
o-cereal    .ressource   .rdm         289.7498702000
o-cereal    .ressource   .UE          6.1316214800
o-cereal    .ressource   .USA         0.0650885198
o-cereal    .ressource   .TREG        0.0000000000
o-cereal    .foodind1    .rdm         672.9837950000
o-cereal    .foodind1    .UE          41.4857984700
o-cereal    .foodind1    .USA         165.4108344800
o-cereal    .foodind1    .TREG        0.0000000000
o-cereal    .foodind2    .rdm         500.9085848000
o-cereal    .foodind2    .UE          22.6551911570
o-cereal    .foodind2    .USA         180.6054729400
o-cereal    .foodind2    .TREG        0.0000000000
o-cereal    .foodind3    .rdm         1758.2524100000
o-cereal    .foodind3    .UE          16.9010066800
o-cereal    .foodind3    .USA         1.1317232835
o-cereal    .foodind3    .TREG        0.0000000000
o-cereal    .foodind4    .rdm         118541.0291000000
o-cereal    .foodind4    .UE          8128.6965300000
o-cereal    .foodind4    .USA         9249.5522120000
o-cereal    .foodind4    .TREG        0.0000000000
o-cereal    .wood        .rdm         176.2945621700
o-cereal    .wood        .UE          22.3770937800
o-cereal    .wood        .USA         0.0377788753
o-cereal    .wood        .TREG        0.0000000000
o-cereal    .manufac     .rdm         6298.3889110000
o-cereal    .manufac     .UE          333.7902300000
o-cereal    .manufac     .USA         1283.3592962000
o-cereal    .manufac     .TREG        0.0000000000
o-cereal    .service     .rdm         3377.2830240000
o-cereal    .service     .UE          418.9946140000
o-cereal    .service     .USA         360.9315344900
o-cereal    .service     .TREG        0.0000000000
o-cereal    .o-cereal    .rdm         14175.4473780000
o-cereal    .o-cereal    .UE          1365.5032350000
o-cereal    .o-cereal    .USA         680.2205002000
o-cereal    .o-cereal    .TREG        0.0000000000
o-cereal    .o-culture   .rdm         3357.2168090000
o-cereal    .o-culture   .UE          43.8265114000
o-cereal    .o-culture   .USA         16.7906007450
o-cereal    .o-culture   .TREG        0.0000000000
o-cereal    .o-animals   .rdm         16949.7927860000
o-cereal    .o-animals   .UE          6624.0550177000
o-cereal    .o-animals   .USA         1137.5756557000
o-cereal    .o-animals   .TREG        0.0000000000
o-culture   .wheat       .rdm         682.1175228000
o-culture   .wheat       .UE          82.6484101693
o-culture   .wheat       .USA         0.0510413852
o-culture   .wheat       .TREG        0.0000000000
o-culture   .oilseeds    .rdm         714.6011356000
o-culture   .oilseeds    .UE          29.6881229160
o-culture   .oilseeds    .USA         0.4387906160
o-culture   .oilseeds    .TREG        0.0000000000
o-culture   .sugar       .rdm         554.5056421000
o-culture   .sugar       .UE          10.1570014790
o-culture   .sugar       .USA         0.0552550936
o-culture   .sugar       .TREG        0.0000000000
o-culture   .lvstock     .rdm         4236.1228320000
o-culture   .lvstock     .UE          915.5047610000
o-culture   .lvstock     .USA         15.2258603100
o-culture   .lvstock     .TREG        0.0000000000
o-culture   .milk        .rdm         9187.4309840000
o-culture   .milk        .UE          1141.8215640000
o-culture   .milk        .USA         1.4755785890
o-culture   .milk        .TREG        0.0000000000
o-culture   .forest      .rdm         444.8698212000
o-culture   .forest      .UE          118.4634514000
o-culture   .forest      .USA         157.9091611000
o-culture   .forest      .TREG        0.0000000000
o-culture   .ressource   .rdm         363.6371770000
o-culture   .ressource   .UE          16.7412984400
o-culture   .ressource   .USA         104.0857811000
o-culture   .ressource   .TREG        0.0000000000
o-culture   .foodind1    .rdm         3388.5740920000
o-culture   .foodind1    .UE          759.9501490950
o-culture   .foodind1    .USA         353.3488766000
o-culture   .foodind1    .TREG        0.0000000000
o-culture   .foodind2    .rdm         1795.5918910000
o-culture   .foodind2    .UE          375.2608967200
o-culture   .foodind2    .USA         25.7044320500
o-culture   .foodind2    .TREG        0.0000000000
o-culture   .foodind3    .rdm         4232.8937500000
o-culture   .foodind3    .UE          43.3791539500
o-culture   .foodind3    .USA         1.8436708780
o-culture   .foodind3    .TREG        0.0000000000
o-culture   .foodind4    .rdm         92809.0136000000
o-culture   .foodind4    .UE          32236.2041000000
o-culture   .foodind4    .USA         18325.7500000000
o-culture   .foodind4    .TREG        0.0000000000
o-culture   .wood        .rdm         2409.1175270000
o-culture   .wood        .UE          84.4454422000
o-culture   .wood        .USA         11.2521204900
o-culture   .wood        .TREG        0.0000000000
o-culture   .manufac     .rdm         55502.1142200000
o-culture   .manufac     .UE          6341.3305700000
o-culture   .manufac     .USA         7013.5806900000
o-culture   .manufac     .TREG        0.0000000000
o-culture   .service     .rdm         26229.5627400000
o-culture   .service     .UE          8331.9158900000
o-culture   .service     .USA         9175.9563000000
o-culture   .service     .TREG        0.0000000000
o-culture   .o-cereal    .rdm         3710.0378890000
o-culture   .o-cereal    .UE          39.9088613590
o-culture   .o-cereal    .USA         389.5857240000
o-culture   .o-cereal    .TREG        0.0000000000
o-culture   .o-culture   .rdm         28530.6213300000
o-culture   .o-culture   .UE          4059.6286600000
o-culture   .o-culture   .USA         1764.7909220000
o-culture   .o-culture   .TREG        0.0000000000
o-culture   .o-animals   .rdm         7607.0637770000
o-culture   .o-animals   .UE          1986.3000770000
o-culture   .o-animals   .USA         4.8186502400
o-culture   .o-animals   .TREG        0.0000000000
o-animals   .wheat       .rdm         513.0917553300
o-animals   .wheat       .UE          81.4768019000
o-animals   .wheat       .USA         1.4424901828
o-animals   .wheat       .TREG        0.0000000000
o-animals   .oilseeds    .rdm         712.0265459500
o-animals   .oilseeds    .UE          22.5950605500
o-animals   .oilseeds    .USA         2.0230801749
o-animals   .oilseeds    .TREG        0.0000000000
o-animals   .sugar       .rdm         527.3483033500
o-animals   .sugar       .UE          20.5205290940
o-animals   .sugar       .USA         0.0331080502
o-animals   .sugar       .TREG        0.0000000000
o-animals   .lvstock     .rdm         368.4931868000
o-animals   .lvstock     .UE          336.4405235000
o-animals   .lvstock     .USA         0.7136967367
o-animals   .lvstock     .TREG        0.0000000000
o-animals   .milk        .rdm         370.3137358000
o-animals   .milk        .UE          171.0911142000
o-animals   .milk        .USA         0.1943161633
o-animals   .milk        .TREG        0.0000000000
o-animals   .forest      .rdm         95.3676740330
o-animals   .forest      .UE          16.1115245800
o-animals   .forest      .USA         123.9761083600
o-animals   .forest      .TREG        0.0000000000
o-animals   .ressource   .rdm         68.7999096000
o-animals   .ressource   .UE          8.2345745540
o-animals   .ressource   .USA         11.3917494930
o-animals   .ressource   .TREG        0.0000000000
o-animals   .foodind1    .rdm         63597.4492630000
o-animals   .foodind1    .UE          51868.9401500000
o-animals   .foodind1    .USA         16311.9900700000
o-animals   .foodind1    .TREG        0.0000000000
o-animals   .foodind2    .rdm         1142.0451660000
o-animals   .foodind2    .UE          33.9984073100
o-animals   .foodind2    .USA         34.4115691400
o-animals   .foodind2    .TREG        0.0000000000
o-animals   .foodind3    .rdm         1286.8888585000
o-animals   .foodind3    .UE          150.7699377000
o-animals   .foodind3    .USA         0.2878285795
o-animals   .foodind3    .TREG        0.0000000000
o-animals   .foodind4    .rdm         36701.9778100000
o-animals   .foodind4    .UE          6192.9870700000
o-animals   .foodind4    .USA         2684.4755810000
o-animals   .foodind4    .TREG        0.0000000000
o-animals   .wood        .rdm         140.5705859000
o-animals   .wood        .UE          1352.4227232000
o-animals   .wood        .USA         0.4389717491
o-animals   .wood        .TREG        0.0000000000
o-animals   .manufac     .rdm         9615.9184500000
o-animals   .manufac     .UE          1446.8245850000
o-animals   .manufac     .USA         635.1155512000
o-animals   .manufac     .TREG        0.0000000000
o-animals   .service     .rdm         16743.6372000000
o-animals   .service     .UE          8716.7207000000
o-animals   .service     .USA         1926.6186510000
o-animals   .service     .TREG        0.0000000000
o-animals   .o-cereal    .rdm         1466.5390896000
o-animals   .o-cereal    .UE          46.6722779700
o-animals   .o-cereal    .USA         2.0627688961
o-animals   .o-cereal    .TREG        0.0000000000
o-animals   .o-culture   .rdm         4337.7966930000
o-animals   .o-culture   .UE          201.9358754000
o-animals   .o-culture   .USA         3.2677388390
o-animals   .o-culture   .TREG        0.0000000000
o-animals   .o-animals   .rdm         15626.3369020000
o-animals   .o-animals   .UE          2582.3195800000
o-animals   .o-animals   .USA         287.5291587000
o-animals   .o-animals   .TREG        0.0000000000
/;

$onlisting
Parameter OUTT(I,j,RRTOT) /
$offlisting
wheat       .wheat       .rdm         863.7476254530
wheat       .wheat       .UE          100.6744686451
wheat       .wheat       .USA         776.9426170486
wheat       .wheat       .TREG        0.0000000000
wheat       .oilseeds    .rdm         0.0000000000
wheat       .oilseeds    .UE          0.0000000000
wheat       .oilseeds    .USA         0.0000000000
wheat       .oilseeds    .TREG        0.0000000000
wheat       .sugar       .rdm         0.0000000000
wheat       .sugar       .UE          0.0000000000
wheat       .sugar       .USA         0.0000000000
wheat       .sugar       .TREG        0.0000000000
wheat       .lvstock     .rdm         0.0000000000
wheat       .lvstock     .UE          0.0000000000
wheat       .lvstock     .USA         0.0000000000
wheat       .lvstock     .TREG        0.0000000000
wheat       .milk        .rdm         0.0000000000
wheat       .milk        .UE          0.0000000000
wheat       .milk        .USA         0.0000000000
wheat       .milk        .TREG        0.0000000000
wheat       .forest      .rdm         0.0000000000
wheat       .forest      .UE          0.0000000000
wheat       .forest      .USA         0.0000000000
wheat       .forest      .TREG        0.0000000000
wheat       .ressource   .rdm         0.0000000000
wheat       .ressource   .UE          0.0000000000
wheat       .ressource   .USA         0.0000000000
wheat       .ressource   .TREG        0.0000000000
wheat       .foodind1    .rdm         0.0000000000
wheat       .foodind1    .UE          0.0000000000
wheat       .foodind1    .USA         0.0000000000
wheat       .foodind1    .TREG        0.0000000000
wheat       .foodind2    .rdm         0.0000000000
wheat       .foodind2    .UE          0.0000000000
wheat       .foodind2    .USA         0.0000000000
wheat       .foodind2    .TREG        0.0000000000
wheat       .foodind3    .rdm         0.0000000000
wheat       .foodind3    .UE          0.0000000000
wheat       .foodind3    .USA         0.0000000000
wheat       .foodind3    .TREG        0.0000000000
wheat       .foodind4    .rdm         0.0000000000
wheat       .foodind4    .UE          0.0000000000
wheat       .foodind4    .USA         0.0000000000
wheat       .foodind4    .TREG        0.0000000000
wheat       .wood        .rdm         0.0000000000
wheat       .wood        .UE          0.0000000000
wheat       .wood        .USA         0.0000000000
wheat       .wood        .TREG        0.0000000000
wheat       .manufac     .rdm         0.0000000000
wheat       .manufac     .UE          0.0000000000
wheat       .manufac     .USA         0.0000000000
wheat       .manufac     .TREG        0.0000000000
wheat       .service     .rdm         0.0000000000
wheat       .service     .UE          0.0000000000
wheat       .service     .USA         0.0000000000
wheat       .service     .TREG        0.0000000000
wheat       .o-cereal    .rdm         0.0000000000
wheat       .o-cereal    .UE          0.0000000000
wheat       .o-cereal    .USA         0.0000000000
wheat       .o-cereal    .TREG        0.0000000000
wheat       .o-culture   .rdm         0.0000000000
wheat       .o-culture   .UE          0.0000000000
wheat       .o-culture   .USA         0.0000000000
wheat       .o-culture   .TREG        0.0000000000
wheat       .o-animals   .rdm         0.0000000000
wheat       .o-animals   .UE          0.0000000000
wheat       .o-animals   .USA         0.0000000000
wheat       .o-animals   .TREG        0.0000000000
oilseeds    .wheat       .rdm         0.0000000000
oilseeds    .wheat       .UE          0.0000000000
oilseeds    .wheat       .USA         0.0000000000
oilseeds    .wheat       .TREG        0.0000000000
oilseeds    .oilseeds    .rdm         276.5201057830
oilseeds    .oilseeds    .UE          27.2341492374
oilseeds    .oilseeds    .USA         941.0234984244
oilseeds    .oilseeds    .TREG        0.0000000000
oilseeds    .sugar       .rdm         0.0000000000
oilseeds    .sugar       .UE          0.0000000000
oilseeds    .sugar       .USA         0.0000000000
oilseeds    .sugar       .TREG        0.0000000000
oilseeds    .lvstock     .rdm         0.0000000000
oilseeds    .lvstock     .UE          0.0000000000
oilseeds    .lvstock     .USA         0.0000000000
oilseeds    .lvstock     .TREG        0.0000000000
oilseeds    .milk        .rdm         0.0000000000
oilseeds    .milk        .UE          0.0000000000
oilseeds    .milk        .USA         0.0000000000
oilseeds    .milk        .TREG        0.0000000000
oilseeds    .forest      .rdm         0.0000000000
oilseeds    .forest      .UE          0.0000000000
oilseeds    .forest      .USA         0.0000000000
oilseeds    .forest      .TREG        0.0000000000
oilseeds    .ressource   .rdm         0.0000000000
oilseeds    .ressource   .UE          0.0000000000
oilseeds    .ressource   .USA         0.0000000000
oilseeds    .ressource   .TREG        0.0000000000
oilseeds    .foodind1    .rdm         0.0000000000
oilseeds    .foodind1    .UE          0.0000000000
oilseeds    .foodind1    .USA         0.0000000000
oilseeds    .foodind1    .TREG        0.0000000000
oilseeds    .foodind2    .rdm         0.0000000000
oilseeds    .foodind2    .UE          0.0000000000
oilseeds    .foodind2    .USA         0.0000000000
oilseeds    .foodind2    .TREG        0.0000000000
oilseeds    .foodind3    .rdm         0.0000000000
oilseeds    .foodind3    .UE          0.0000000000
oilseeds    .foodind3    .USA         0.0000000000
oilseeds    .foodind3    .TREG        0.0000000000
oilseeds    .foodind4    .rdm         0.0000000000
oilseeds    .foodind4    .UE          0.0000000000
oilseeds    .foodind4    .USA         0.0000000000
oilseeds    .foodind4    .TREG        0.0000000000
oilseeds    .wood        .rdm         0.0000000000
oilseeds    .wood        .UE          0.0000000000
oilseeds    .wood        .USA         0.0000000000
oilseeds    .wood        .TREG        0.0000000000
oilseeds    .manufac     .rdm         0.0000000000
oilseeds    .manufac     .UE          0.0000000000
oilseeds    .manufac     .USA         0.0000000000
oilseeds    .manufac     .TREG        0.0000000000
oilseeds    .service     .rdm         0.0000000000
oilseeds    .service     .UE          0.0000000000
oilseeds    .service     .USA         0.0000000000
oilseeds    .service     .TREG        0.0000000000
oilseeds    .o-cereal    .rdm         0.0000000000
oilseeds    .o-cereal    .UE          0.0000000000
oilseeds    .o-cereal    .USA         0.0000000000
oilseeds    .o-cereal    .TREG        0.0000000000
oilseeds    .o-culture   .rdm         0.0000000000
oilseeds    .o-culture   .UE          0.0000000000
oilseeds    .o-culture   .USA         0.0000000000
oilseeds    .o-culture   .TREG        0.0000000000
oilseeds    .o-animals   .rdm         0.0000000000
oilseeds    .o-animals   .UE          0.0000000000
oilseeds    .o-animals   .USA         0.0000000000
oilseeds    .o-animals   .TREG        0.0000000000
sugar       .wheat       .rdm         0.0000000000
sugar       .wheat       .UE          0.0000000000
sugar       .wheat       .USA         0.0000000000
sugar       .wheat       .TREG        0.0000000000
sugar       .oilseeds    .rdm         0.0000000000
sugar       .oilseeds    .UE          0.0000000000
sugar       .oilseeds    .USA         0.0000000000
sugar       .oilseeds    .TREG        0.0000000000
sugar       .sugar       .rdm         251.3804118885
sugar       .sugar       .UE          28.8569736057
sugar       .sugar       .USA         18.2156505505
sugar       .sugar       .TREG        0.0000000000
sugar       .lvstock     .rdm         0.0000000000
sugar       .lvstock     .UE          0.0000000000
sugar       .lvstock     .USA         0.0000000000
sugar       .lvstock     .TREG        0.0000000000
sugar       .milk        .rdm         0.0000000000
sugar       .milk        .UE          0.0000000000
sugar       .milk        .USA         0.0000000000
sugar       .milk        .TREG        0.0000000000
sugar       .forest      .rdm         0.0000000000
sugar       .forest      .UE          0.0000000000
sugar       .forest      .USA         0.0000000000
sugar       .forest      .TREG        0.0000000000
sugar       .ressource   .rdm         0.0000000000
sugar       .ressource   .UE          0.0000000000
sugar       .ressource   .USA         0.0000000000
sugar       .ressource   .TREG        0.0000000000
sugar       .foodind1    .rdm         0.0000000000
sugar       .foodind1    .UE          0.0000000000
sugar       .foodind1    .USA         0.0000000000
sugar       .foodind1    .TREG        0.0000000000
sugar       .foodind2    .rdm         0.0000000000
sugar       .foodind2    .UE          0.0000000000
sugar       .foodind2    .USA         0.0000000000
sugar       .foodind2    .TREG        0.0000000000
sugar       .foodind3    .rdm         0.0000000000
sugar       .foodind3    .UE          0.0000000000
sugar       .foodind3    .USA         0.0000000000
sugar       .foodind3    .TREG        0.0000000000
sugar       .foodind4    .rdm         0.0000000000
sugar       .foodind4    .UE          0.0000000000
sugar       .foodind4    .USA         0.0000000000
sugar       .foodind4    .TREG        0.0000000000
sugar       .wood        .rdm         0.0000000000
sugar       .wood        .UE          0.0000000000
sugar       .wood        .USA         0.0000000000
sugar       .wood        .TREG        0.0000000000
sugar       .manufac     .rdm         0.0000000000
sugar       .manufac     .UE          0.0000000000
sugar       .manufac     .USA         0.0000000000
sugar       .manufac     .TREG        0.0000000000
sugar       .service     .rdm         0.0000000000
sugar       .service     .UE          0.0000000000
sugar       .service     .USA         0.0000000000
sugar       .service     .TREG        0.0000000000
sugar       .o-cereal    .rdm         0.0000000000
sugar       .o-cereal    .UE          0.0000000000
sugar       .o-cereal    .USA         0.0000000000
sugar       .o-cereal    .TREG        0.0000000000
sugar       .o-culture   .rdm         0.0000000000
sugar       .o-culture   .UE          0.0000000000
sugar       .o-culture   .USA         0.0000000000
sugar       .o-culture   .TREG        0.0000000000
sugar       .o-animals   .rdm         0.0000000000
sugar       .o-animals   .UE          0.0000000000
sugar       .o-animals   .USA         0.0000000000
sugar       .o-animals   .TREG        0.0000000000
lvstock     .wheat       .rdm         0.0000000000
lvstock     .wheat       .UE          0.0000000000
lvstock     .wheat       .USA         0.0000000000
lvstock     .wheat       .TREG        0.0000000000
lvstock     .oilseeds    .rdm         0.0000000000
lvstock     .oilseeds    .UE          0.0000000000
lvstock     .oilseeds    .USA         0.0000000000
lvstock     .oilseeds    .TREG        0.0000000000
lvstock     .sugar       .rdm         0.0000000000
lvstock     .sugar       .UE          0.0000000000
lvstock     .sugar       .USA         0.0000000000
lvstock     .sugar       .TREG        0.0000000000
lvstock     .lvstock     .rdm         10.8950066872
lvstock     .lvstock     .UE          150.1059226378
lvstock     .lvstock     .USA         390.9032924963
lvstock     .lvstock     .TREG        0.0000000000
lvstock     .milk        .rdm         0.0000000000
lvstock     .milk        .UE          0.0000000000
lvstock     .milk        .USA         0.0000000000
lvstock     .milk        .TREG        0.0000000000
lvstock     .forest      .rdm         0.0000000000
lvstock     .forest      .UE          0.0000000000
lvstock     .forest      .USA         0.0000000000
lvstock     .forest      .TREG        0.0000000000
lvstock     .ressource   .rdm         0.0000000000
lvstock     .ressource   .UE          0.0000000000
lvstock     .ressource   .USA         0.0000000000
lvstock     .ressource   .TREG        0.0000000000
lvstock     .foodind1    .rdm         0.0000000000
lvstock     .foodind1    .UE          0.0000000000
lvstock     .foodind1    .USA         0.0000000000
lvstock     .foodind1    .TREG        0.0000000000
lvstock     .foodind2    .rdm         0.0000000000
lvstock     .foodind2    .UE          0.0000000000
lvstock     .foodind2    .USA         0.0000000000
lvstock     .foodind2    .TREG        0.0000000000
lvstock     .foodind3    .rdm         0.0000000000
lvstock     .foodind3    .UE          0.0000000000
lvstock     .foodind3    .USA         0.0000000000
lvstock     .foodind3    .TREG        0.0000000000
lvstock     .foodind4    .rdm         0.0000000000
lvstock     .foodind4    .UE          0.0000000000
lvstock     .foodind4    .USA         0.0000000000
lvstock     .foodind4    .TREG        0.0000000000
lvstock     .wood        .rdm         0.0000000000
lvstock     .wood        .UE          0.0000000000
lvstock     .wood        .USA         0.0000000000
lvstock     .wood        .TREG        0.0000000000
lvstock     .manufac     .rdm         0.0000000000
lvstock     .manufac     .UE          0.0000000000
lvstock     .manufac     .USA         0.0000000000
lvstock     .manufac     .TREG        0.0000000000
lvstock     .service     .rdm         0.0000000000
lvstock     .service     .UE          0.0000000000
lvstock     .service     .USA         0.0000000000
lvstock     .service     .TREG        0.0000000000
lvstock     .o-cereal    .rdm         0.0000000000
lvstock     .o-cereal    .UE          0.0000000000
lvstock     .o-cereal    .USA         0.0000000000
lvstock     .o-cereal    .TREG        0.0000000000
lvstock     .o-culture   .rdm         0.0000000000
lvstock     .o-culture   .UE          0.0000000000
lvstock     .o-culture   .USA         0.0000000000
lvstock     .o-culture   .TREG        0.0000000000
lvstock     .o-animals   .rdm         0.0000000000
lvstock     .o-animals   .UE          0.0000000000
lvstock     .o-animals   .USA         0.0000000000
lvstock     .o-animals   .TREG        0.0000000000
milk        .wheat       .rdm         0.0000000000
milk        .wheat       .UE          0.0000000000
milk        .wheat       .USA         0.0000000000
milk        .wheat       .TREG        0.0000000000
milk        .oilseeds    .rdm         0.0000000000
milk        .oilseeds    .UE          0.0000000000
milk        .oilseeds    .USA         0.0000000000
milk        .oilseeds    .TREG        0.0000000000
milk        .sugar       .rdm         0.0000000000
milk        .sugar       .UE          0.0000000000
milk        .sugar       .USA         0.0000000000
milk        .sugar       .TREG        0.0000000000
milk        .lvstock     .rdm         0.0000000000
milk        .lvstock     .UE          0.0000000000
milk        .lvstock     .USA         0.0000000000
milk        .lvstock     .TREG        0.0000000000
milk        .milk        .rdm         1066.0978744270
milk        .milk        .UE          214.1453391886
milk        .milk        .USA         158.3966165995
milk        .milk        .TREG        0.0000000000
milk        .forest      .rdm         0.0000000000
milk        .forest      .UE          0.0000000000
milk        .forest      .USA         0.0000000000
milk        .forest      .TREG        0.0000000000
milk        .ressource   .rdm         0.0000000000
milk        .ressource   .UE          0.0000000000
milk        .ressource   .USA         0.0000000000
milk        .ressource   .TREG        0.0000000000
milk        .foodind1    .rdm         0.0000000000
milk        .foodind1    .UE          0.0000000000
milk        .foodind1    .USA         0.0000000000
milk        .foodind1    .TREG        0.0000000000
milk        .foodind2    .rdm         0.0000000000
milk        .foodind2    .UE          0.0000000000
milk        .foodind2    .USA         0.0000000000
milk        .foodind2    .TREG        0.0000000000
milk        .foodind3    .rdm         0.0000000000
milk        .foodind3    .UE          0.0000000000
milk        .foodind3    .USA         0.0000000000
milk        .foodind3    .TREG        0.0000000000
milk        .foodind4    .rdm         0.0000000000
milk        .foodind4    .UE          0.0000000000
milk        .foodind4    .USA         0.0000000000
milk        .foodind4    .TREG        0.0000000000
milk        .wood        .rdm         0.0000000000
milk        .wood        .UE          0.0000000000
milk        .wood        .USA         0.0000000000
milk        .wood        .TREG        0.0000000000
milk        .manufac     .rdm         0.0000000000
milk        .manufac     .UE          0.0000000000
milk        .manufac     .USA         0.0000000000
milk        .manufac     .TREG        0.0000000000
milk        .service     .rdm         0.0000000000
milk        .service     .UE          0.0000000000
milk        .service     .USA         0.0000000000
milk        .service     .TREG        0.0000000000
milk        .o-cereal    .rdm         0.0000000000
milk        .o-cereal    .UE          0.0000000000
milk        .o-cereal    .USA         0.0000000000
milk        .o-cereal    .TREG        0.0000000000
milk        .o-culture   .rdm         0.0000000000
milk        .o-culture   .UE          0.0000000000
milk        .o-culture   .USA         0.0000000000
milk        .o-culture   .TREG        0.0000000000
milk        .o-animals   .rdm         0.0000000000
milk        .o-animals   .UE          0.0000000000
milk        .o-animals   .USA         0.0000000000
milk        .o-animals   .TREG        0.0000000000
forest      .wheat       .rdm         0.0000000000
forest      .wheat       .UE          0.0000000000
forest      .wheat       .USA         0.0000000000
forest      .wheat       .TREG        0.0000000000
forest      .oilseeds    .rdm         0.0000000000
forest      .oilseeds    .UE          0.0000000000
forest      .oilseeds    .USA         0.0000000000
forest      .oilseeds    .TREG        0.0000000000
forest      .sugar       .rdm         0.0000000000
forest      .sugar       .UE          0.0000000000
forest      .sugar       .USA         0.0000000000
forest      .sugar       .TREG        0.0000000000
forest      .lvstock     .rdm         0.0000000000
forest      .lvstock     .UE          0.0000000000
forest      .lvstock     .USA         0.0000000000
forest      .lvstock     .TREG        0.0000000000
forest      .milk        .rdm         0.0000000000
forest      .milk        .UE          0.0000000000
forest      .milk        .USA         0.0000000000
forest      .milk        .TREG        0.0000000000
forest      .forest      .rdm         -1275.0510548046
forest      .forest      .UE          531.2094161125
forest      .forest      .USA         0.0005114440
forest      .forest      .TREG        0.0000000000
forest      .ressource   .rdm         0.0000000000
forest      .ressource   .UE          0.0000000000
forest      .ressource   .USA         0.0000000000
forest      .ressource   .TREG        0.0000000000
forest      .foodind1    .rdm         0.0000000000
forest      .foodind1    .UE          0.0000000000
forest      .foodind1    .USA         0.0000000000
forest      .foodind1    .TREG        0.0000000000
forest      .foodind2    .rdm         0.0000000000
forest      .foodind2    .UE          0.0000000000
forest      .foodind2    .USA         0.0000000000
forest      .foodind2    .TREG        0.0000000000
forest      .foodind3    .rdm         0.0000000000
forest      .foodind3    .UE          0.0000000000
forest      .foodind3    .USA         0.0000000000
forest      .foodind3    .TREG        0.0000000000
forest      .foodind4    .rdm         0.0000000000
forest      .foodind4    .UE          0.0000000000
forest      .foodind4    .USA         0.0000000000
forest      .foodind4    .TREG        0.0000000000
forest      .wood        .rdm         0.0000000000
forest      .wood        .UE          0.0000000000
forest      .wood        .USA         0.0000000000
forest      .wood        .TREG        0.0000000000
forest      .manufac     .rdm         0.0000000000
forest      .manufac     .UE          0.0000000000
forest      .manufac     .USA         0.0000000000
forest      .manufac     .TREG        0.0000000000
forest      .service     .rdm         0.0000000000
forest      .service     .UE          0.0000000000
forest      .service     .USA         0.0000000000
forest      .service     .TREG        0.0000000000
forest      .o-cereal    .rdm         0.0000000000
forest      .o-cereal    .UE          0.0000000000
forest      .o-cereal    .USA         0.0000000000
forest      .o-cereal    .TREG        0.0000000000
forest      .o-culture   .rdm         0.0000000000
forest      .o-culture   .UE          0.0000000000
forest      .o-culture   .USA         0.0000000000
forest      .o-culture   .TREG        0.0000000000
forest      .o-animals   .rdm         0.0000000000
forest      .o-animals   .UE          0.0000000000
forest      .o-animals   .USA         0.0000000000
forest      .o-animals   .TREG        0.0000000000
ressource   .wheat       .rdm         0.0000000000
ressource   .wheat       .UE          0.0000000000
ressource   .wheat       .USA         0.0000000000
ressource   .wheat       .TREG        0.0000000000
ressource   .oilseeds    .rdm         0.0000000000
ressource   .oilseeds    .UE          0.0000000000
ressource   .oilseeds    .USA         0.0000000000
ressource   .oilseeds    .TREG        0.0000000000
ressource   .sugar       .rdm         0.0000000000
ressource   .sugar       .UE          0.0000000000
ressource   .sugar       .USA         0.0000000000
ressource   .sugar       .TREG        0.0000000000
ressource   .lvstock     .rdm         0.0000000000
ressource   .lvstock     .UE          0.0000000000
ressource   .lvstock     .USA         0.0000000000
ressource   .lvstock     .TREG        0.0000000000
ressource   .milk        .rdm         0.0000000000
ressource   .milk        .UE          0.0000000000
ressource   .milk        .USA         0.0000000000
ressource   .milk        .TREG        0.0000000000
ressource   .forest      .rdm         0.0000000000
ressource   .forest      .UE          0.0000000000
ressource   .forest      .USA         0.0000000000
ressource   .forest      .TREG        0.0000000000
ressource   .ressource   .rdm         -36370.7897827378
ressource   .ressource   .UE          -15760.7091624705
ressource   .ressource   .USA         -0.0189741143
ressource   .ressource   .TREG        0.0000000000
ressource   .foodind1    .rdm         0.0000000000
ressource   .foodind1    .UE          0.0000000000
ressource   .foodind1    .USA         0.0000000000
ressource   .foodind1    .TREG        0.0000000000
ressource   .foodind2    .rdm         0.0000000000
ressource   .foodind2    .UE          0.0000000000
ressource   .foodind2    .USA         0.0000000000
ressource   .foodind2    .TREG        0.0000000000
ressource   .foodind3    .rdm         0.0000000000
ressource   .foodind3    .UE          0.0000000000
ressource   .foodind3    .USA         0.0000000000
ressource   .foodind3    .TREG        0.0000000000
ressource   .foodind4    .rdm         0.0000000000
ressource   .foodind4    .UE          0.0000000000
ressource   .foodind4    .USA         0.0000000000
ressource   .foodind4    .TREG        0.0000000000
ressource   .wood        .rdm         0.0000000000
ressource   .wood        .UE          0.0000000000
ressource   .wood        .USA         0.0000000000
ressource   .wood        .TREG        0.0000000000
ressource   .manufac     .rdm         0.0000000000
ressource   .manufac     .UE          0.0000000000
ressource   .manufac     .USA         0.0000000000
ressource   .manufac     .TREG        0.0000000000
ressource   .service     .rdm         0.0000000000
ressource   .service     .UE          0.0000000000
ressource   .service     .USA         0.0000000000
ressource   .service     .TREG        0.0000000000
ressource   .o-cereal    .rdm         0.0000000000
ressource   .o-cereal    .UE          0.0000000000
ressource   .o-cereal    .USA         0.0000000000
ressource   .o-cereal    .TREG        0.0000000000
ressource   .o-culture   .rdm         0.0000000000
ressource   .o-culture   .UE          0.0000000000
ressource   .o-culture   .USA         0.0000000000
ressource   .o-culture   .TREG        0.0000000000
ressource   .o-animals   .rdm         0.0000000000
ressource   .o-animals   .UE          0.0000000000
ressource   .o-animals   .USA         0.0000000000
ressource   .o-animals   .TREG        0.0000000000
foodind1    .wheat       .rdm         0.0000000000
foodind1    .wheat       .UE          0.0000000000
foodind1    .wheat       .USA         0.0000000000
foodind1    .wheat       .TREG        0.0000000000
foodind1    .oilseeds    .rdm         0.0000000000
foodind1    .oilseeds    .UE          0.0000000000
foodind1    .oilseeds    .USA         0.0000000000
foodind1    .oilseeds    .TREG        0.0000000000
foodind1    .sugar       .rdm         0.0000000000
foodind1    .sugar       .UE          0.0000000000
foodind1    .sugar       .USA         0.0000000000
foodind1    .sugar       .TREG        0.0000000000
foodind1    .lvstock     .rdm         0.0000000000
foodind1    .lvstock     .UE          0.0000000000
foodind1    .lvstock     .USA         0.0000000000
foodind1    .lvstock     .TREG        0.0000000000
foodind1    .milk        .rdm         0.0000000000
foodind1    .milk        .UE          0.0000000000
foodind1    .milk        .USA         0.0000000000
foodind1    .milk        .TREG        0.0000000000
foodind1    .forest      .rdm         0.0000000000
foodind1    .forest      .UE          0.0000000000
foodind1    .forest      .USA         0.0000000000
foodind1    .forest      .TREG        0.0000000000
foodind1    .ressource   .rdm         0.0000000000
foodind1    .ressource   .UE          0.0000000000
foodind1    .ressource   .USA         0.0000000000
foodind1    .ressource   .TREG        0.0000000000
foodind1    .foodind1    .rdm         -311.8407852830
foodind1    .foodind1    .UE          -0.7042920012
foodind1    .foodind1    .USA         -0.0025823306
foodind1    .foodind1    .TREG        0.0000000000
foodind1    .foodind2    .rdm         0.0000000000
foodind1    .foodind2    .UE          0.0000000000
foodind1    .foodind2    .USA         0.0000000000
foodind1    .foodind2    .TREG        0.0000000000
foodind1    .foodind3    .rdm         0.0000000000
foodind1    .foodind3    .UE          0.0000000000
foodind1    .foodind3    .USA         0.0000000000
foodind1    .foodind3    .TREG        0.0000000000
foodind1    .foodind4    .rdm         0.0000000000
foodind1    .foodind4    .UE          0.0000000000
foodind1    .foodind4    .USA         0.0000000000
foodind1    .foodind4    .TREG        0.0000000000
foodind1    .wood        .rdm         0.0000000000
foodind1    .wood        .UE          0.0000000000
foodind1    .wood        .USA         0.0000000000
foodind1    .wood        .TREG        0.0000000000
foodind1    .manufac     .rdm         0.0000000000
foodind1    .manufac     .UE          0.0000000000
foodind1    .manufac     .USA         0.0000000000
foodind1    .manufac     .TREG        0.0000000000
foodind1    .service     .rdm         0.0000000000
foodind1    .service     .UE          0.0000000000
foodind1    .service     .USA         0.0000000000
foodind1    .service     .TREG        0.0000000000
foodind1    .o-cereal    .rdm         0.0000000000
foodind1    .o-cereal    .UE          0.0000000000
foodind1    .o-cereal    .USA         0.0000000000
foodind1    .o-cereal    .TREG        0.0000000000
foodind1    .o-culture   .rdm         0.0000000000
foodind1    .o-culture   .UE          0.0000000000
foodind1    .o-culture   .USA         0.0000000000
foodind1    .o-culture   .TREG        0.0000000000
foodind1    .o-animals   .rdm         0.0000000000
foodind1    .o-animals   .UE          0.0000000000
foodind1    .o-animals   .USA         0.0000000000
foodind1    .o-animals   .TREG        0.0000000000
foodind2    .wheat       .rdm         0.0000000000
foodind2    .wheat       .UE          0.0000000000
foodind2    .wheat       .USA         0.0000000000
foodind2    .wheat       .TREG        0.0000000000
foodind2    .oilseeds    .rdm         0.0000000000
foodind2    .oilseeds    .UE          0.0000000000
foodind2    .oilseeds    .USA         0.0000000000
foodind2    .oilseeds    .TREG        0.0000000000
foodind2    .sugar       .rdm         0.0000000000
foodind2    .sugar       .UE          0.0000000000
foodind2    .sugar       .USA         0.0000000000
foodind2    .sugar       .TREG        0.0000000000
foodind2    .lvstock     .rdm         0.0000000000
foodind2    .lvstock     .UE          0.0000000000
foodind2    .lvstock     .USA         0.0000000000
foodind2    .lvstock     .TREG        0.0000000000
foodind2    .milk        .rdm         0.0000000000
foodind2    .milk        .UE          0.0000000000
foodind2    .milk        .USA         0.0000000000
foodind2    .milk        .TREG        0.0000000000
foodind2    .forest      .rdm         0.0000000000
foodind2    .forest      .UE          0.0000000000
foodind2    .forest      .USA         0.0000000000
foodind2    .forest      .TREG        0.0000000000
foodind2    .ressource   .rdm         0.0000000000
foodind2    .ressource   .UE          0.0000000000
foodind2    .ressource   .USA         0.0000000000
foodind2    .ressource   .TREG        0.0000000000
foodind2    .foodind1    .rdm         0.0000000000
foodind2    .foodind1    .UE          0.0000000000
foodind2    .foodind1    .USA         0.0000000000
foodind2    .foodind1    .TREG        0.0000000000
foodind2    .foodind2    .rdm         456.6810428483
foodind2    .foodind2    .UE          -6.9923970508
foodind2    .foodind2    .USA         -0.0052149599
foodind2    .foodind2    .TREG        0.0000000000
foodind2    .foodind3    .rdm         0.0000000000
foodind2    .foodind3    .UE          0.0000000000
foodind2    .foodind3    .USA         0.0000000000
foodind2    .foodind3    .TREG        0.0000000000
foodind2    .foodind4    .rdm         0.0000000000
foodind2    .foodind4    .UE          0.0000000000
foodind2    .foodind4    .USA         0.0000000000
foodind2    .foodind4    .TREG        0.0000000000
foodind2    .wood        .rdm         0.0000000000
foodind2    .wood        .UE          0.0000000000
foodind2    .wood        .USA         0.0000000000
foodind2    .wood        .TREG        0.0000000000
foodind2    .manufac     .rdm         0.0000000000
foodind2    .manufac     .UE          0.0000000000
foodind2    .manufac     .USA         0.0000000000
foodind2    .manufac     .TREG        0.0000000000
foodind2    .service     .rdm         0.0000000000
foodind2    .service     .UE          0.0000000000
foodind2    .service     .USA         0.0000000000
foodind2    .service     .TREG        0.0000000000
foodind2    .o-cereal    .rdm         0.0000000000
foodind2    .o-cereal    .UE          0.0000000000
foodind2    .o-cereal    .USA         0.0000000000
foodind2    .o-cereal    .TREG        0.0000000000
foodind2    .o-culture   .rdm         0.0000000000
foodind2    .o-culture   .UE          0.0000000000
foodind2    .o-culture   .USA         0.0000000000
foodind2    .o-culture   .TREG        0.0000000000
foodind2    .o-animals   .rdm         0.0000000000
foodind2    .o-animals   .UE          0.0000000000
foodind2    .o-animals   .USA         0.0000000000
foodind2    .o-animals   .TREG        0.0000000000
foodind3    .wheat       .rdm         0.0000000000
foodind3    .wheat       .UE          0.0000000000
foodind3    .wheat       .USA         0.0000000000
foodind3    .wheat       .TREG        0.0000000000
foodind3    .oilseeds    .rdm         0.0000000000
foodind3    .oilseeds    .UE          0.0000000000
foodind3    .oilseeds    .USA         0.0000000000
foodind3    .oilseeds    .TREG        0.0000000000
foodind3    .sugar       .rdm         0.0000000000
foodind3    .sugar       .UE          0.0000000000
foodind3    .sugar       .USA         0.0000000000
foodind3    .sugar       .TREG        0.0000000000
foodind3    .lvstock     .rdm         0.0000000000
foodind3    .lvstock     .UE          0.0000000000
foodind3    .lvstock     .USA         0.0000000000
foodind3    .lvstock     .TREG        0.0000000000
foodind3    .milk        .rdm         0.0000000000
foodind3    .milk        .UE          0.0000000000
foodind3    .milk        .USA         0.0000000000
foodind3    .milk        .TREG        0.0000000000
foodind3    .forest      .rdm         0.0000000000
foodind3    .forest      .UE          0.0000000000
foodind3    .forest      .USA         0.0000000000
foodind3    .forest      .TREG        0.0000000000
foodind3    .ressource   .rdm         0.0000000000
foodind3    .ressource   .UE          0.0000000000
foodind3    .ressource   .USA         0.0000000000
foodind3    .ressource   .TREG        0.0000000000
foodind3    .foodind1    .rdm         0.0000000000
foodind3    .foodind1    .UE          0.0000000000
foodind3    .foodind1    .USA         0.0000000000
foodind3    .foodind1    .TREG        0.0000000000
foodind3    .foodind2    .rdm         0.0000000000
foodind3    .foodind2    .UE          0.0000000000
foodind3    .foodind2    .USA         0.0000000000
foodind3    .foodind2    .TREG        0.0000000000
foodind3    .foodind3    .rdm         -699.7186387070
foodind3    .foodind3    .UE          -0.9947013404
foodind3    .foodind3    .USA         -0.0027678259
foodind3    .foodind3    .TREG        0.0000000000
foodind3    .foodind4    .rdm         0.0000000000
foodind3    .foodind4    .UE          0.0000000000
foodind3    .foodind4    .USA         0.0000000000
foodind3    .foodind4    .TREG        0.0000000000
foodind3    .wood        .rdm         0.0000000000
foodind3    .wood        .UE          0.0000000000
foodind3    .wood        .USA         0.0000000000
foodind3    .wood        .TREG        0.0000000000
foodind3    .manufac     .rdm         0.0000000000
foodind3    .manufac     .UE          0.0000000000
foodind3    .manufac     .USA         0.0000000000
foodind3    .manufac     .TREG        0.0000000000
foodind3    .service     .rdm         0.0000000000
foodind3    .service     .UE          0.0000000000
foodind3    .service     .USA         0.0000000000
foodind3    .service     .TREG        0.0000000000
foodind3    .o-cereal    .rdm         0.0000000000
foodind3    .o-cereal    .UE          0.0000000000
foodind3    .o-cereal    .USA         0.0000000000
foodind3    .o-cereal    .TREG        0.0000000000
foodind3    .o-culture   .rdm         0.0000000000
foodind3    .o-culture   .UE          0.0000000000
foodind3    .o-culture   .USA         0.0000000000
foodind3    .o-culture   .TREG        0.0000000000
foodind3    .o-animals   .rdm         0.0000000000
foodind3    .o-animals   .UE          0.0000000000
foodind3    .o-animals   .USA         0.0000000000
foodind3    .o-animals   .TREG        0.0000000000
foodind4    .wheat       .rdm         0.0000000000
foodind4    .wheat       .UE          0.0000000000
foodind4    .wheat       .USA         0.0000000000
foodind4    .wheat       .TREG        0.0000000000
foodind4    .oilseeds    .rdm         0.0000000000
foodind4    .oilseeds    .UE          0.0000000000
foodind4    .oilseeds    .USA         0.0000000000
foodind4    .oilseeds    .TREG        0.0000000000
foodind4    .sugar       .rdm         0.0000000000
foodind4    .sugar       .UE          0.0000000000
foodind4    .sugar       .USA         0.0000000000
foodind4    .sugar       .TREG        0.0000000000
foodind4    .lvstock     .rdm         0.0000000000
foodind4    .lvstock     .UE          0.0000000000
foodind4    .lvstock     .USA         0.0000000000
foodind4    .lvstock     .TREG        0.0000000000
foodind4    .milk        .rdm         0.0000000000
foodind4    .milk        .UE          0.0000000000
foodind4    .milk        .USA         0.0000000000
foodind4    .milk        .TREG        0.0000000000
foodind4    .forest      .rdm         0.0000000000
foodind4    .forest      .UE          0.0000000000
foodind4    .forest      .USA         0.0000000000
foodind4    .forest      .TREG        0.0000000000
foodind4    .ressource   .rdm         0.0000000000
foodind4    .ressource   .UE          0.0000000000
foodind4    .ressource   .USA         0.0000000000
foodind4    .ressource   .TREG        0.0000000000
foodind4    .foodind1    .rdm         0.0000000000
foodind4    .foodind1    .UE          0.0000000000
foodind4    .foodind1    .USA         0.0000000000
foodind4    .foodind1    .TREG        0.0000000000
foodind4    .foodind2    .rdm         0.0000000000
foodind4    .foodind2    .UE          0.0000000000
foodind4    .foodind2    .USA         0.0000000000
foodind4    .foodind2    .TREG        0.0000000000
foodind4    .foodind3    .rdm         0.0000000000
foodind4    .foodind3    .UE          0.0000000000
foodind4    .foodind3    .USA         0.0000000000
foodind4    .foodind3    .TREG        0.0000000000
foodind4    .foodind4    .rdm         -73227.0129793198
foodind4    .foodind4    .UE          -15330.8813289600
foodind4    .foodind4    .USA         -0.0057792007
foodind4    .foodind4    .TREG        0.0000000000
foodind4    .wood        .rdm         0.0000000000
foodind4    .wood        .UE          0.0000000000
foodind4    .wood        .USA         0.0000000000
foodind4    .wood        .TREG        0.0000000000
foodind4    .manufac     .rdm         0.0000000000
foodind4    .manufac     .UE          0.0000000000
foodind4    .manufac     .USA         0.0000000000
foodind4    .manufac     .TREG        0.0000000000
foodind4    .service     .rdm         0.0000000000
foodind4    .service     .UE          0.0000000000
foodind4    .service     .USA         0.0000000000
foodind4    .service     .TREG        0.0000000000
foodind4    .o-cereal    .rdm         0.0000000000
foodind4    .o-cereal    .UE          0.0000000000
foodind4    .o-cereal    .USA         0.0000000000
foodind4    .o-cereal    .TREG        0.0000000000
foodind4    .o-culture   .rdm         0.0000000000
foodind4    .o-culture   .UE          0.0000000000
foodind4    .o-culture   .USA         0.0000000000
foodind4    .o-culture   .TREG        0.0000000000
foodind4    .o-animals   .rdm         0.0000000000
foodind4    .o-animals   .UE          0.0000000000
foodind4    .o-animals   .USA         0.0000000000
foodind4    .o-animals   .TREG        0.0000000000
wood        .wheat       .rdm         0.0000000000
wood        .wheat       .UE          0.0000000000
wood        .wheat       .USA         0.0000000000
wood        .wheat       .TREG        0.0000000000
wood        .oilseeds    .rdm         0.0000000000
wood        .oilseeds    .UE          0.0000000000
wood        .oilseeds    .USA         0.0000000000
wood        .oilseeds    .TREG        0.0000000000
wood        .sugar       .rdm         0.0000000000
wood        .sugar       .UE          0.0000000000
wood        .sugar       .USA         0.0000000000
wood        .sugar       .TREG        0.0000000000
wood        .lvstock     .rdm         0.0000000000
wood        .lvstock     .UE          0.0000000000
wood        .lvstock     .USA         0.0000000000
wood        .lvstock     .TREG        0.0000000000
wood        .milk        .rdm         0.0000000000
wood        .milk        .UE          0.0000000000
wood        .milk        .USA         0.0000000000
wood        .milk        .TREG        0.0000000000
wood        .forest      .rdm         0.0000000000
wood        .forest      .UE          0.0000000000
wood        .forest      .USA         0.0000000000
wood        .forest      .TREG        0.0000000000
wood        .ressource   .rdm         0.0000000000
wood        .ressource   .UE          0.0000000000
wood        .ressource   .USA         0.0000000000
wood        .ressource   .TREG        0.0000000000
wood        .foodind1    .rdm         0.0000000000
wood        .foodind1    .UE          0.0000000000
wood        .foodind1    .USA         0.0000000000
wood        .foodind1    .TREG        0.0000000000
wood        .foodind2    .rdm         0.0000000000
wood        .foodind2    .UE          0.0000000000
wood        .foodind2    .USA         0.0000000000
wood        .foodind2    .TREG        0.0000000000
wood        .foodind3    .rdm         0.0000000000
wood        .foodind3    .UE          0.0000000000
wood        .foodind3    .USA         0.0000000000
wood        .foodind3    .TREG        0.0000000000
wood        .foodind4    .rdm         0.0000000000
wood        .foodind4    .UE          0.0000000000
wood        .foodind4    .USA         0.0000000000
wood        .foodind4    .TREG        0.0000000000
wood        .wood        .rdm         -3945.7315337613
wood        .wood        .UE          -903.5670414090
wood        .wood        .USA         -0.0244939503
wood        .wood        .TREG        0.0000000000
wood        .manufac     .rdm         0.0000000000
wood        .manufac     .UE          0.0000000000
wood        .manufac     .USA         0.0000000000
wood        .manufac     .TREG        0.0000000000
wood        .service     .rdm         0.0000000000
wood        .service     .UE          0.0000000000
wood        .service     .USA         0.0000000000
wood        .service     .TREG        0.0000000000
wood        .o-cereal    .rdm         0.0000000000
wood        .o-cereal    .UE          0.0000000000
wood        .o-cereal    .USA         0.0000000000
wood        .o-cereal    .TREG        0.0000000000
wood        .o-culture   .rdm         0.0000000000
wood        .o-culture   .UE          0.0000000000
wood        .o-culture   .USA         0.0000000000
wood        .o-culture   .TREG        0.0000000000
wood        .o-animals   .rdm         0.0000000000
wood        .o-animals   .UE          0.0000000000
wood        .o-animals   .USA         0.0000000000
wood        .o-animals   .TREG        0.0000000000
manufac     .wheat       .rdm         0.0000000000
manufac     .wheat       .UE          0.0000000000
manufac     .wheat       .USA         0.0000000000
manufac     .wheat       .TREG        0.0000000000
manufac     .oilseeds    .rdm         0.0000000000
manufac     .oilseeds    .UE          0.0000000000
manufac     .oilseeds    .USA         0.0000000000
manufac     .oilseeds    .TREG        0.0000000000
manufac     .sugar       .rdm         0.0000000000
manufac     .sugar       .UE          0.0000000000
manufac     .sugar       .USA         0.0000000000
manufac     .sugar       .TREG        0.0000000000
manufac     .lvstock     .rdm         0.0000000000
manufac     .lvstock     .UE          0.0000000000
manufac     .lvstock     .USA         0.0000000000
manufac     .lvstock     .TREG        0.0000000000
manufac     .milk        .rdm         0.0000000000
manufac     .milk        .UE          0.0000000000
manufac     .milk        .USA         0.0000000000
manufac     .milk        .TREG        0.0000000000
manufac     .forest      .rdm         0.0000000000
manufac     .forest      .UE          0.0000000000
manufac     .forest      .USA         0.0000000000
manufac     .forest      .TREG        0.0000000000
manufac     .ressource   .rdm         0.0000000000
manufac     .ressource   .UE          0.0000000000
manufac     .ressource   .USA         0.0000000000
manufac     .ressource   .TREG        0.0000000000
manufac     .foodind1    .rdm         0.0000000000
manufac     .foodind1    .UE          0.0000000000
manufac     .foodind1    .USA         0.0000000000
manufac     .foodind1    .TREG        0.0000000000
manufac     .foodind2    .rdm         0.0000000000
manufac     .foodind2    .UE          0.0000000000
manufac     .foodind2    .USA         0.0000000000
manufac     .foodind2    .TREG        0.0000000000
manufac     .foodind3    .rdm         0.0000000000
manufac     .foodind3    .UE          0.0000000000
manufac     .foodind3    .USA         0.0000000000
manufac     .foodind3    .TREG        0.0000000000
manufac     .foodind4    .rdm         0.0000000000
manufac     .foodind4    .UE          0.0000000000
manufac     .foodind4    .USA         0.0000000000
manufac     .foodind4    .TREG        0.0000000000
manufac     .wood        .rdm         0.0000000000
manufac     .wood        .UE          0.0000000000
manufac     .wood        .USA         0.0000000000
manufac     .wood        .TREG        0.0000000000
manufac     .manufac     .rdm         -265345.9501051512
manufac     .manufac     .UE          -1090.6956432629
manufac     .manufac     .USA         0.1732371040
manufac     .manufac     .TREG        0.0000000000
manufac     .service     .rdm         0.0000000000
manufac     .service     .UE          0.0000000000
manufac     .service     .USA         0.0000000000
manufac     .service     .TREG        0.0000000000
manufac     .o-cereal    .rdm         0.0000000000
manufac     .o-cereal    .UE          0.0000000000
manufac     .o-cereal    .USA         0.0000000000
manufac     .o-cereal    .TREG        0.0000000000
manufac     .o-culture   .rdm         0.0000000000
manufac     .o-culture   .UE          0.0000000000
manufac     .o-culture   .USA         0.0000000000
manufac     .o-culture   .TREG        0.0000000000
manufac     .o-animals   .rdm         0.0000000000
manufac     .o-animals   .UE          0.0000000000
manufac     .o-animals   .USA         0.0000000000
manufac     .o-animals   .TREG        0.0000000000
service     .wheat       .rdm         0.0000000000
service     .wheat       .UE          0.0000000000
service     .wheat       .USA         0.0000000000
service     .wheat       .TREG        0.0000000000
service     .oilseeds    .rdm         0.0000000000
service     .oilseeds    .UE          0.0000000000
service     .oilseeds    .USA         0.0000000000
service     .oilseeds    .TREG        0.0000000000
service     .sugar       .rdm         0.0000000000
service     .sugar       .UE          0.0000000000
service     .sugar       .USA         0.0000000000
service     .sugar       .TREG        0.0000000000
service     .lvstock     .rdm         0.0000000000
service     .lvstock     .UE          0.0000000000
service     .lvstock     .USA         0.0000000000
service     .lvstock     .TREG        0.0000000000
service     .milk        .rdm         0.0000000000
service     .milk        .UE          0.0000000000
service     .milk        .USA         0.0000000000
service     .milk        .TREG        0.0000000000
service     .forest      .rdm         0.0000000000
service     .forest      .UE          0.0000000000
service     .forest      .USA         0.0000000000
service     .forest      .TREG        0.0000000000
service     .ressource   .rdm         0.0000000000
service     .ressource   .UE          0.0000000000
service     .ressource   .USA         0.0000000000
service     .ressource   .TREG        0.0000000000
service     .foodind1    .rdm         0.0000000000
service     .foodind1    .UE          0.0000000000
service     .foodind1    .USA         0.0000000000
service     .foodind1    .TREG        0.0000000000
service     .foodind2    .rdm         0.0000000000
service     .foodind2    .UE          0.0000000000
service     .foodind2    .USA         0.0000000000
service     .foodind2    .TREG        0.0000000000
service     .foodind3    .rdm         0.0000000000
service     .foodind3    .UE          0.0000000000
service     .foodind3    .USA         0.0000000000
service     .foodind3    .TREG        0.0000000000
service     .foodind4    .rdm         0.0000000000
service     .foodind4    .UE          0.0000000000
service     .foodind4    .USA         0.0000000000
service     .foodind4    .TREG        0.0000000000
service     .wood        .rdm         0.0000000000
service     .wood        .UE          0.0000000000
service     .wood        .USA         0.0000000000
service     .wood        .TREG        0.0000000000
service     .manufac     .rdm         0.0000000000
service     .manufac     .UE          0.0000000000
service     .manufac     .USA         0.0000000000
service     .manufac     .TREG        0.0000000000
service     .service     .rdm         -359993.5656554122
service     .service     .UE          -138553.0450783894
service     .service     .USA         0.8157946747
service     .service     .TREG        0.0000000000
service     .o-cereal    .rdm         0.0000000000
service     .o-cereal    .UE          0.0000000000
service     .o-cereal    .USA         0.0000000000
service     .o-cereal    .TREG        0.0000000000
service     .o-culture   .rdm         0.0000000000
service     .o-culture   .UE          0.0000000000
service     .o-culture   .USA         0.0000000000
service     .o-culture   .TREG        0.0000000000
service     .o-animals   .rdm         0.0000000000
service     .o-animals   .UE          0.0000000000
service     .o-animals   .USA         0.0000000000
service     .o-animals   .TREG        0.0000000000
o-cereal    .wheat       .rdm         0.0000000000
o-cereal    .wheat       .UE          0.0000000000
o-cereal    .wheat       .USA         0.0000000000
o-cereal    .wheat       .TREG        0.0000000000
o-cereal    .oilseeds    .rdm         0.0000000000
o-cereal    .oilseeds    .UE          0.0000000000
o-cereal    .oilseeds    .USA         0.0000000000
o-cereal    .oilseeds    .TREG        0.0000000000
o-cereal    .sugar       .rdm         0.0000000000
o-cereal    .sugar       .UE          0.0000000000
o-cereal    .sugar       .USA         0.0000000000
o-cereal    .sugar       .TREG        0.0000000000
o-cereal    .lvstock     .rdm         0.0000000000
o-cereal    .lvstock     .UE          0.0000000000
o-cereal    .lvstock     .USA         0.0000000000
o-cereal    .lvstock     .TREG        0.0000000000
o-cereal    .milk        .rdm         0.0000000000
o-cereal    .milk        .UE          0.0000000000
o-cereal    .milk        .USA         0.0000000000
o-cereal    .milk        .TREG        0.0000000000
o-cereal    .forest      .rdm         0.0000000000
o-cereal    .forest      .UE          0.0000000000
o-cereal    .forest      .USA         0.0000000000
o-cereal    .forest      .TREG        0.0000000000
o-cereal    .ressource   .rdm         0.0000000000
o-cereal    .ressource   .UE          0.0000000000
o-cereal    .ressource   .USA         0.0000000000
o-cereal    .ressource   .TREG        0.0000000000
o-cereal    .foodind1    .rdm         0.0000000000
o-cereal    .foodind1    .UE          0.0000000000
o-cereal    .foodind1    .USA         0.0000000000
o-cereal    .foodind1    .TREG        0.0000000000
o-cereal    .foodind2    .rdm         0.0000000000
o-cereal    .foodind2    .UE          0.0000000000
o-cereal    .foodind2    .USA         0.0000000000
o-cereal    .foodind2    .TREG        0.0000000000
o-cereal    .foodind3    .rdm         0.0000000000
o-cereal    .foodind3    .UE          0.0000000000
o-cereal    .foodind3    .USA         0.0000000000
o-cereal    .foodind3    .TREG        0.0000000000
o-cereal    .foodind4    .rdm         0.0000000000
o-cereal    .foodind4    .UE          0.0000000000
o-cereal    .foodind4    .USA         0.0000000000
o-cereal    .foodind4    .TREG        0.0000000000
o-cereal    .wood        .rdm         0.0000000000
o-cereal    .wood        .UE          0.0000000000
o-cereal    .wood        .USA         0.0000000000
o-cereal    .wood        .TREG        0.0000000000
o-cereal    .manufac     .rdm         0.0000000000
o-cereal    .manufac     .UE          0.0000000000
o-cereal    .manufac     .USA         0.0000000000
o-cereal    .manufac     .TREG        0.0000000000
o-cereal    .service     .rdm         0.0000000000
o-cereal    .service     .UE          0.0000000000
o-cereal    .service     .USA         0.0000000000
o-cereal    .service     .TREG        0.0000000000
o-cereal    .o-cereal    .rdm         751.5266302670
o-cereal    .o-cereal    .UE          50.4751805871
o-cereal    .o-cereal    .USA         2906.0540254978
o-cereal    .o-cereal    .TREG        0.0000000000
o-cereal    .o-culture   .rdm         0.0000000000
o-cereal    .o-culture   .UE          0.0000000000
o-cereal    .o-culture   .USA         0.0000000000
o-cereal    .o-culture   .TREG        0.0000000000
o-cereal    .o-animals   .rdm         0.0000000000
o-cereal    .o-animals   .UE          0.0000000000
o-cereal    .o-animals   .USA         0.0000000000
o-cereal    .o-animals   .TREG        0.0000000000
o-culture   .wheat       .rdm         0.0000000000
o-culture   .wheat       .UE          0.0000000000
o-culture   .wheat       .USA         0.0000000000
o-culture   .wheat       .TREG        0.0000000000
o-culture   .oilseeds    .rdm         0.0000000000
o-culture   .oilseeds    .UE          0.0000000000
o-culture   .oilseeds    .USA         0.0000000000
o-culture   .oilseeds    .TREG        0.0000000000
o-culture   .sugar       .rdm         0.0000000000
o-culture   .sugar       .UE          0.0000000000
o-culture   .sugar       .USA         0.0000000000
o-culture   .sugar       .TREG        0.0000000000
o-culture   .lvstock     .rdm         0.0000000000
o-culture   .lvstock     .UE          0.0000000000
o-culture   .lvstock     .USA         0.0000000000
o-culture   .lvstock     .TREG        0.0000000000
o-culture   .milk        .rdm         0.0000000000
o-culture   .milk        .UE          0.0000000000
o-culture   .milk        .USA         0.0000000000
o-culture   .milk        .TREG        0.0000000000
o-culture   .forest      .rdm         0.0000000000
o-culture   .forest      .UE          0.0000000000
o-culture   .forest      .USA         0.0000000000
o-culture   .forest      .TREG        0.0000000000
o-culture   .ressource   .rdm         0.0000000000
o-culture   .ressource   .UE          0.0000000000
o-culture   .ressource   .USA         0.0000000000
o-culture   .ressource   .TREG        0.0000000000
o-culture   .foodind1    .rdm         0.0000000000
o-culture   .foodind1    .UE          0.0000000000
o-culture   .foodind1    .USA         0.0000000000
o-culture   .foodind1    .TREG        0.0000000000
o-culture   .foodind2    .rdm         0.0000000000
o-culture   .foodind2    .UE          0.0000000000
o-culture   .foodind2    .USA         0.0000000000
o-culture   .foodind2    .TREG        0.0000000000
o-culture   .foodind3    .rdm         0.0000000000
o-culture   .foodind3    .UE          0.0000000000
o-culture   .foodind3    .USA         0.0000000000
o-culture   .foodind3    .TREG        0.0000000000
o-culture   .foodind4    .rdm         0.0000000000
o-culture   .foodind4    .UE          0.0000000000
o-culture   .foodind4    .USA         0.0000000000
o-culture   .foodind4    .TREG        0.0000000000
o-culture   .wood        .rdm         0.0000000000
o-culture   .wood        .UE          0.0000000000
o-culture   .wood        .USA         0.0000000000
o-culture   .wood        .TREG        0.0000000000
o-culture   .manufac     .rdm         0.0000000000
o-culture   .manufac     .UE          0.0000000000
o-culture   .manufac     .USA         0.0000000000
o-culture   .manufac     .TREG        0.0000000000
o-culture   .service     .rdm         0.0000000000
o-culture   .service     .UE          0.0000000000
o-culture   .service     .USA         0.0000000000
o-culture   .service     .TREG        0.0000000000
o-culture   .o-cereal    .rdm         0.0000000000
o-culture   .o-cereal    .UE          0.0000000000
o-culture   .o-cereal    .USA         0.0000000000
o-culture   .o-cereal    .TREG        0.0000000000
o-culture   .o-culture   .rdm         -1632.7892766651
o-culture   .o-culture   .UE          -0.5571881567
o-culture   .o-culture   .USA         2.7389409391
o-culture   .o-culture   .TREG        0.0000000000
o-culture   .o-animals   .rdm         0.0000000000
o-culture   .o-animals   .UE          0.0000000000
o-culture   .o-animals   .USA         0.0000000000
o-culture   .o-animals   .TREG        0.0000000000
o-animals   .wheat       .rdm         0.0000000000
o-animals   .wheat       .UE          0.0000000000
o-animals   .wheat       .USA         0.0000000000
o-animals   .wheat       .TREG        0.0000000000
o-animals   .oilseeds    .rdm         0.0000000000
o-animals   .oilseeds    .UE          0.0000000000
o-animals   .oilseeds    .USA         0.0000000000
o-animals   .oilseeds    .TREG        0.0000000000
o-animals   .sugar       .rdm         0.0000000000
o-animals   .sugar       .UE          0.0000000000
o-animals   .sugar       .USA         0.0000000000
o-animals   .sugar       .TREG        0.0000000000
o-animals   .lvstock     .rdm         0.0000000000
o-animals   .lvstock     .UE          0.0000000000
o-animals   .lvstock     .USA         0.0000000000
o-animals   .lvstock     .TREG        0.0000000000
o-animals   .milk        .rdm         0.0000000000
o-animals   .milk        .UE          0.0000000000
o-animals   .milk        .USA         0.0000000000
o-animals   .milk        .TREG        0.0000000000
o-animals   .forest      .rdm         0.0000000000
o-animals   .forest      .UE          0.0000000000
o-animals   .forest      .USA         0.0000000000
o-animals   .forest      .TREG        0.0000000000
o-animals   .ressource   .rdm         0.0000000000
o-animals   .ressource   .UE          0.0000000000
o-animals   .ressource   .USA         0.0000000000
o-animals   .ressource   .TREG        0.0000000000
o-animals   .foodind1    .rdm         0.0000000000
o-animals   .foodind1    .UE          0.0000000000
o-animals   .foodind1    .USA         0.0000000000
o-animals   .foodind1    .TREG        0.0000000000
o-animals   .foodind2    .rdm         0.0000000000
o-animals   .foodind2    .UE          0.0000000000
o-animals   .foodind2    .USA         0.0000000000
o-animals   .foodind2    .TREG        0.0000000000
o-animals   .foodind3    .rdm         0.0000000000
o-animals   .foodind3    .UE          0.0000000000
o-animals   .foodind3    .USA         0.0000000000
o-animals   .foodind3    .TREG        0.0000000000
o-animals   .foodind4    .rdm         0.0000000000
o-animals   .foodind4    .UE          0.0000000000
o-animals   .foodind4    .USA         0.0000000000
o-animals   .foodind4    .TREG        0.0000000000
o-animals   .wood        .rdm         0.0000000000
o-animals   .wood        .UE          0.0000000000
o-animals   .wood        .USA         0.0000000000
o-animals   .wood        .TREG        0.0000000000
o-animals   .manufac     .rdm         0.0000000000
o-animals   .manufac     .UE          0.0000000000
o-animals   .manufac     .USA         0.0000000000
o-animals   .manufac     .TREG        0.0000000000
o-animals   .service     .rdm         0.0000000000
o-animals   .service     .UE          0.0000000000
o-animals   .service     .USA         0.0000000000
o-animals   .service     .TREG        0.0000000000
o-animals   .o-cereal    .rdm         0.0000000000
o-animals   .o-cereal    .UE          0.0000000000
o-animals   .o-cereal    .USA         0.0000000000
o-animals   .o-cereal    .TREG        0.0000000000
o-animals   .o-culture   .rdm         0.0000000000
o-animals   .o-culture   .UE          0.0000000000
o-animals   .o-culture   .USA         0.0000000000
o-animals   .o-culture   .TREG        0.0000000000
o-animals   .o-animals   .rdm         -3095.7924173430
o-animals   .o-animals   .UE          1551.4415779440
o-animals   .o-animals   .USA         169.0936657320
o-animals   .o-animals   .TREG        0.0000000000
/;

$onlisting
Parameter CON(I,H,RRTOT) /
$offlisting
wheat       .rich        .rdm         15817.0920339503
wheat       .rich        .UE          89.7211783760
wheat       .rich        .USA         9.6869301803
wheat       .rich        .TREG        0.0000000000
wheat       .poor        .rdm         12784.1747860497
wheat       .poor        .UE          68.1853081240
wheat       .poor        .USA         8.3742754849
wheat       .poor        .TREG        0.0000000000
oilseeds    .rich        .rdm         10483.2778227709
oilseeds    .rich        .UE          899.7148330574
oilseeds    .rich        .USA         29.5253456349
oilseeds    .rich        .TREG        0.0000000000
oilseeds    .poor        .rdm         8473.1160272291
oilseeds    .poor        .UE          683.7553209426
oilseeds    .poor        .USA         25.5244307051
oilseeds    .poor        .TREG        0.0000000000
sugar       .rich        .rdm         4947.2604393537
sugar       .rich        .UE          205.8702550231
sugar       .rich        .USA         8.4775646558
sugar       .rich        .TREG        0.0000000000
sugar       .poor        .rdm         3998.6264246963
sugar       .poor        .UE          156.4549978769
sugar       .poor        .USA         7.3287884342
sugar       .poor        .TREG        0.0000000000
lvstock     .rich        .rdm         12823.7064328521
lvstock     .rich        .UE          2927.5082882436
lvstock     .rich        .USA         4.7233780483
lvstock     .rich        .TREG        0.0000000000
lvstock     .poor        .rdm         10364.7689531479
lvstock     .poor        .UE          2224.8153477564
lvstock     .poor        .USA         4.0833234327
lvstock     .poor        .TREG        0.0000000000
milk        .rich        .rdm         20847.7849213132
milk        .rich        .UE          3748.6185239296
milk        .rich        .USA         48.4106428853
milk        .rich        .TREG        0.0000000000
milk        .poor        .rdm         16850.2355403868
milk        .poor        .UE          2848.8336167704
milk        .poor        .USA         41.8506226817
milk        .poor        .TREG        0.0000000000
forest      .rich        .rdm         14001.1229358070
forest      .rich        .UE          1423.2421704748
forest      .rich        .USA         1343.0999404474
forest      .rich        .TREG        0.0000000000
forest      .poor        .rdm         11316.4165971930
forest      .poor        .UE          1081.6198325252
forest      .poor        .USA         1161.0994087526
forest      .poor        .TREG        0.0000000000
ressource   .rich        .rdm         82679.7964139458
ressource   .rich        .UE          41724.6265302863
ressource   .rich        .USA         50744.0941298886
ressource   .rich        .TREG        0.0000000000
ressource   .poor        .rdm         66825.9985060542
ressource   .poor        .UE          31709.4198697137
ressource   .poor        .USA         43867.8730581114
ressource   .poor        .TREG        0.0000000000
foodind1    .rich        .rdm         90624.8457609783
foodind1    .rich        .UE          73245.8187432491
foodind1    .rich        .USA         35151.7773716281
foodind1    .rich        .TREG        0.0000000000
foodind1    .poor        .rdm         73247.5897390216
foodind1    .poor        .UE          55664.5466567509
foodind1    .poor        .USA         30388.4369983719
foodind1    .poor        .TREG        0.0000000000
foodind2    .rich        .rdm         49401.4880684352
foodind2    .rich        .UE          45503.6080670640
foodind2    .rich        .USA         16625.1278981764
foodind2    .rich        .TREG        0.0000000000
foodind2    .poor        .rdm         39928.7844315648
foodind2    .poor        .UE          34581.3284329359
foodind2    .poor        .USA         14372.2932238236
foodind2    .poor        .TREG        0.0000000000
foodind3    .rich        .rdm         23061.9909146629
foodind3    .rich        .UE          4076.2498614821
foodind3    .rich        .USA         1271.5378384853
foodind3    .rich        .TREG        0.0000000000
foodind3    .poor        .rdm         18639.8689553371
foodind3    .poor        .UE          3097.8232545179
foodind3    .poor        .USA         1099.2345305147
foodind3    .poor        .TREG        0.0000000000
foodind4    .rich        .rdm         465156.7808186496
foodind4    .rich        .UE          159022.2541336446
foodind4    .rich        .USA         130714.1560699947
foodind4    .rich        .TREG        0.0000000000
foodind4    .poor        .rdm         375963.2665813502
foodind4    .poor        .UE          120851.9726663553
foodind4    .poor        .USA         113001.3670300054
foodind4    .poor        .TREG        0.0000000000
wood        .rich        .rdm         25630.9628607579
wood        .rich        .UE          33328.3449085876
wood        .rich        .USA         17661.2073403319
wood        .rich        .TREG        0.0000000000
wood        .poor        .rdm         20716.2421792421
wood        .poor        .UE          25328.5066914124
wood        .poor        .USA         15267.9758096681
wood        .poor        .TREG        0.0000000000
manufac     .rich        .rdm         766405.4551130721
manufac     .rich        .UE          476742.1337159870
manufac     .rich        .USA         398680.8987628883
manufac     .rich        .TREG        0.0000000000
manufac     .poor        .rdm         619447.7008869276
manufac     .poor        .UE          362309.2102840130
manufac     .poor        .USA         344656.5232371118
manufac     .poor        .TREG        0.0000000000
service     .rich        .rdm         2401378.7446804660
service     .rich        .UE          1627360.5269025570
service     .rich        .USA         2276390.8709428740
service     .rich        .TREG        0.0000000000
service     .poor        .rdm         1940915.9113195340
service     .poor        .UE          1236743.4418974430
service     .poor        .USA         1967922.1290571260
service     .poor        .TREG        0.0000000000
o-cereal    .rich        .rdm         31645.6558791207
o-cereal    .rich        .UE          510.6599091429
o-cereal    .rich        .USA         244.6187430895
o-cereal    .rich        .TREG        0.0000000000
o-cereal    .poor        .rdm         25577.6216708793
o-cereal    .poor        .UE          388.0856658571
o-cereal    .poor        .USA         211.4709929005
o-cereal    .poor        .TREG        0.0000000000
o-culture   .rich        .rdm         136937.4135927855
o-culture   .rich        .UE          38537.1948106477
o-culture   .rich        .USA         15503.0839478993
o-culture   .rich        .TREG        0.0000000000
o-culture   .poor        .rdm         110679.7524072144
o-culture   .poor        .UE          29287.0707893522
o-culture   .poor        .USA         13402.2949921007
o-culture   .poor        .TREG        0.0000000000
o-animals   .rich        .rdm         79417.8863534578
o-animals   .rich        .UE          18425.9227177853
o-animals   .rich        .USA         2824.2075534373
o-animals   .rich        .TREG        0.0000000000
o-animals   .poor        .rdm         64189.5576065422
o-animals   .poor        .UE          14003.1288122147
o-animals   .poor        .USA         2441.5053725627
o-animals   .poor        .TREG        0.0000000000
/;

$onlisting
Parameter CONG(I,RRTOT) /
$offlisting
wheat       .rdm         314.9633945000
wheat       .UE          0.1581925385
wheat       .USA         6.9815594830
wheat       .TREG        0.0000000000
oilseeds    .rdm         123.3573124400
oilseeds    .UE          0.0612317547
oilseeds    .USA         19.8652346580
oilseeds    .TREG        0.0000000000
sugar       .rdm         110.2386434871
sugar       .UE          0.0276463583
sugar       .USA         0.0224722747
sugar       .TREG        0.0000000000
lvstock     .rdm         189.8399867800
lvstock     .UE          0.3121524712
lvstock     .USA         0.1841472511
lvstock     .TREG        0.0000000000
milk        .rdm         512.3066572100
milk        .UE          0.8293750294
milk        .USA         0.6423859554
milk        .TREG        0.0000000000
forest      .rdm         1417.3998427260
forest      .UE          102.9653474587
forest      .USA         21.3667007510
forest      .TREG        0.0000000000
ressource   .rdm         10964.0148319000
ressource   .UE          687.5721172000
ressource   .USA         2824.5036737200
ressource   .TREG        0.0000000000
foodind1    .rdm         1972.6579722000
foodind1    .UE          937.4034730000
foodind1    .USA         2170.0451510000
foodind1    .TREG        0.0000000000
foodind2    .rdm         646.8943944000
foodind2    .UE          237.8160400000
foodind2    .USA         3204.8699980000
foodind2    .TREG        0.0000000000
foodind3    .rdm         199.6610718000
foodind3    .UE          176.0147569000
foodind3    .USA         145.8138012000
foodind3    .TREG        0.0000000000
foodind4    .rdm         6835.3558350000
foodind4    .UE          1246.2262870000
foodind4    .USA         4481.5070840000
foodind4    .TREG        0.0000000000
wood        .rdm         1231.9721350000
wood        .UE          531.7396168000
wood        .USA         3102.6711450000
wood        .TREG        0.0000000000
manufac     .rdm         125249.7228000000
manufac     .UE          52395.8769000000
manufac     .USA         338880.5625000000
manufac     .TREG        0.0000000000
service     .rdm         1510263.4922000000
service     .UE          1432812.3448400000
service     .USA         845850.3085999999
service     .TREG        0.0000000000
o-cereal    .rdm         548.3186265000
o-cereal    .UE          0.1562890021
o-cereal    .USA         17.6783221140
o-cereal    .TREG        0.0000000000
o-culture   .rdm         1392.3783540000
o-culture   .UE          225.6629665131
o-culture   .USA         1191.2320560000
o-culture   .TREG        0.0000000000
o-animals   .rdm         329.9760107500
o-animals   .UE          63.7963068178
o-animals   .USA         239.7344036000
o-animals   .TREG        0.0000000000
/;

Parameter INPI(I,RRTOT) /
$offlisting
wheat       .rdm         260.0451730000
wheat       .UE          0.4668580499
wheat       .USA         0.0010335265
wheat       .TREG        0.0000000000
oilseeds    .rdm         389.5679397000
oilseeds    .UE          9.0728871800
oilseeds    .USA         0.0002795626
oilseeds    .TREG        0.0000000000
sugar       .rdm         281.6412391250
sugar       .UE          8.8262337136
sugar       .USA         0.0002271669
sugar       .TREG        0.0000000000
lvstock     .rdm         1808.5643470000
lvstock     .UE          27.8351357319
lvstock     .USA         0.6391818839
lvstock     .TREG        0.0000000000
milk        .rdm         4325.8050802000
milk        .UE          102.9382701100
milk        .USA         3.4677075460
milk        .TREG        0.0000000000
forest      .rdm         3565.0024160000
forest      .UE          858.1764370000
forest      .USA         0.3632804731
forest      .TREG        0.0000000000
ressource   .rdm         474.6875878000
ressource   .UE          119.9979747000
ressource   .USA         77.0053901600
ressource   .TREG        0.0000000000
foodind1    .rdm         432.3633953000
foodind1    .UE          2.5772721800
foodind1    .USA         0.0031499895
foodind1    .TREG        0.0000000000
foodind2    .rdm         279.4419884000
foodind2    .UE          2.4307413800
foodind2    .USA         0.0012196844
foodind2    .TREG        0.0000000000
foodind3    .rdm         138.7678986000
foodind3    .UE          6.5208492300
foodind3    .USA         0.0062809740
foodind3    .TREG        0.0000000000
foodind4    .rdm         1367.7551270000
foodind4    .UE          21.5438017237
foodind4    .USA         0.0205076681
foodind4    .TREG        0.0000000000
wood        .rdm         15813.7875100000
wood        .UE          11263.5147700000
wood        .USA         35887.7280500000
wood        .TREG        0.0000000000
manufac     .rdm         2898248.0940000000
manufac     .UE          1259821.9380000000
manufac     .USA         1136563.8280000000
manufac     .TREG        0.0000000000
service     .rdm         342141.1570000000
service     .UE          136151.2143600000
service     .USA         225829.4740000000
service     .TREG        0.0000000000
o-cereal    .rdm         1168.5270980000
o-cereal    .UE          3.6537340900
o-cereal    .USA         0.0013069763
o-cereal    .TREG        0.0000000000
o-culture   .rdm         6440.7034940000
o-culture   .UE          533.3866466000
o-culture   .USA         5.2709287400
o-culture   .TREG        0.0000000000
o-animals   .rdm         5235.3786620000
o-animals   .UE          528.3284150000
o-animals   .USA         0.4283378430
o-animals   .TREG        0.0000000000
/;

$onlisting
Parameter EXP(I,RRTOT2,RRTOT) /
$offlisting
wheat       .rdm         .rdm         7423.0756800000
wheat       .rdm         .UE          1453.1435500000
wheat       .rdm         .USA         4097.3881800000
wheat       .rdm         .TREG        696.0515200000
wheat       .UE          .rdm         457.4280400000
wheat       .UE          .UE          3057.1879900000
wheat       .UE          .USA         179.3255000000
wheat       .UE          .TREG        171.1899680000
wheat       .USA         .rdm         377.7301030000
wheat       .USA         .UE          0.4252460900
wheat       .USA         .USA         0.0000010395
wheat       .USA         .TREG        16.1003405150
wheat       .TREG        .rdm         0.0000000000
wheat       .TREG        .UE          0.0000000000
wheat       .TREG        .USA         0.0000000000
wheat       .TREG        .TREG        0.0000000000
oilseeds    .rdm         .rdm         3280.2529300000
oilseeds    .rdm         .UE          220.7380070000
oilseeds    .rdm         .USA         5623.2485400000
oilseeds    .rdm         .TREG        840.1608350000
oilseeds    .UE          .rdm         2431.5327100000
oilseeds    .UE          .UE          1363.5562700000
oilseeds    .UE          .USA         2152.6691900000
oilseeds    .UE          .TREG        536.7017900000
oilseeds    .USA         .rdm         376.4381100000
oilseeds    .USA         .UE          3.6542506200
oilseeds    .USA         .USA         0.0000285224
oilseeds    .USA         .TREG        21.9109263900
oilseeds    .TREG        .rdm         0.0000000000
oilseeds    .TREG        .UE          0.0000000000
oilseeds    .TREG        .USA         0.0000000000
oilseeds    .TREG        .TREG        0.0000000000
sugar       .rdm         .rdm         21.7774467000
sugar       .rdm         .UE          1.5851378400
sugar       .rdm         .USA         0.2819727060
sugar       .rdm         .TREG        1.0609439360
sugar       .UE          .rdm         9.0586223600
sugar       .UE          .UE          10.4092464000
sugar       .UE          .USA         0.0000377349
sugar       .UE          .TREG        1.1178331700
sugar       .USA         .rdm         6.6967668500
sugar       .USA         .UE          0.3121517000
sugar       .USA         .USA         0.0000010310
sugar       .USA         .TREG        0.3009953500
sugar       .TREG        .rdm         0.0000000000
sugar       .TREG        .UE          0.0000000000
sugar       .TREG        .USA         0.0000000000
sugar       .TREG        .TREG        0.0000000000
lvstock     .rdm         .rdm         1001.7324800000
lvstock     .rdm         .UE          421.9889220000
lvstock     .rdm         .USA         436.8529970000
lvstock     .rdm         .TREG        88.6473110000
lvstock     .UE          .rdm         441.6950070000
lvstock     .UE          .UE          2390.8549800000
lvstock     .UE          .USA         146.7102510000
lvstock     .UE          .TREG        78.8441030000
lvstock     .USA         .rdm         1235.0325900000
lvstock     .USA         .UE          141.2442470000
lvstock     .USA         .USA         0.0000017658
lvstock     .USA         .TREG        28.1991540000
lvstock     .TREG        .rdm         0.0000000000
lvstock     .TREG        .UE          0.0000000000
lvstock     .TREG        .USA         0.0000000000
lvstock     .TREG        .TREG        0.0000000000
milk        .rdm         .rdm         61.2630005000
milk        .rdm         .UE          17.6766949000
milk        .rdm         .USA         0.1571842130
milk        .rdm         .TREG        0.0000000000
milk        .UE          .rdm         51.1825676000
milk        .UE          .UE          13.5264912000
milk        .UE          .USA         0.1271400300
milk        .UE          .TREG        0.0000000000
milk        .USA         .rdm         22.7796841000
milk        .USA         .UE          6.1721572900
milk        .USA         .USA         0.0001055340
milk        .USA         .TREG        0.0000000000
milk        .TREG        .rdm         0.0000000000
milk        .TREG        .UE          0.0000000000
milk        .TREG        .USA         0.0000000000
milk        .TREG        .TREG        0.0000000000
forest      .rdm         .rdm         4776.6015600000
forest      .rdm         .UE          355.2275090000
forest      .rdm         .USA         1912.0358900000
forest      .rdm         .TREG        1069.9477560000
forest      .UE          .rdm         1938.5419900000
forest      .UE          .UE          1119.6870100000
forest      .UE          .USA         148.4378200000
forest      .UE          .TREG        317.7128370000
forest      .USA         .rdm         291.4366760000
forest      .USA         .UE          35.0537415000
forest      .USA         .USA         0.0067808772
forest      .USA         .TREG        21.5624535000
forest      .TREG        .rdm         0.0000000000
forest      .TREG        .UE          0.0000000000
forest      .TREG        .USA         0.0000000000
forest      .TREG        .TREG        0.0000000000
ressource   .rdm         .rdm         163432.9690000000
ressource   .rdm         .UE          7409.6533200000
ressource   .rdm         .USA         4914.8525400000
ressource   .rdm         .TREG        15151.1125400000
ressource   .UE          .rdm         90746.2500000000
ressource   .UE          .UE          22272.8438000000
ressource   .UE          .USA         2244.1835900000
ressource   .UE          .TREG        8481.1632200000
ressource   .USA         .rdm         66412.8047000000
ressource   .USA         .UE          2319.5866700000
ressource   .USA         .USA         13.3922529000
ressource   .USA         .TREG        4159.6096200000
ressource   .TREG        .rdm         0.0000000000
ressource   .TREG        .UE          0.0000000000
ressource   .TREG        .USA         0.0000000000
ressource   .TREG        .TREG        0.0000000000
foodind1    .rdm         .rdm         10173.8691000000
foodind1    .rdm         .UE          5824.8789100000
foodind1    .rdm         .USA         7568.9853500000
foodind1    .rdm         .TREG        1632.5102500000
foodind1    .UE          .rdm         3660.0097700000
foodind1    .UE          .UE          18660.9707000000
foodind1    .UE          .USA         243.4671630000
foodind1    .UE          .TREG        606.3795250000
foodind1    .USA         .rdm         2541.9902300000
foodind1    .USA         .UE          366.4326780000
foodind1    .USA         .USA         0.0468095317
foodind1    .USA         .TREG        171.1107800000
foodind1    .TREG        .rdm         0.0000000000
foodind1    .TREG        .UE          0.0000000000
foodind1    .TREG        .USA         0.0000000000
foodind1    .TREG        .TREG        0.0000000000
foodind2    .rdm         .rdm         5518.9917000000
foodind2    .rdm         .UE          6225.0673800000
foodind2    .rdm         .USA         797.0336910000
foodind2    .rdm         .TREG        1309.4360320000
foodind2    .UE          .rdm         1456.8022500000
foodind2    .UE          .UE          15249.7676000000
foodind2    .UE          .USA         47.6121445000
foodind2    .UE          .TREG        505.0629878000
foodind2    .USA         .rdm         501.4240420000
foodind2    .USA         .UE          728.8988650000
foodind2    .USA         .USA         0.0289168544
foodind2    .USA         .TREG        50.9711000000
foodind2    .TREG        .rdm         0.0000000000
foodind2    .TREG        .UE          0.0000000000
foodind2    .TREG        .USA         0.0000000000
foodind2    .TREG        .TREG        0.0000000000
foodind3    .rdm         .rdm         5407.5673800000
foodind3    .rdm         .UE          2549.4870600000
foodind3    .rdm         .USA         67.0569229000
foodind3    .rdm         .TREG        579.3510601000
foodind3    .UE          .rdm         1310.6405000000
foodind3    .UE          .UE          1573.4379900000
foodind3    .UE          .USA         11.7561140000
foodind3    .UE          .TREG        237.5786844000
foodind3    .USA         .rdm         1065.6778600000
foodind3    .USA         .UE          14.9322844000
foodind3    .USA         .USA         0.0016584921
foodind3    .USA         .TREG        98.3294464200
foodind3    .TREG        .rdm         0.0000000000
foodind3    .TREG        .UE          0.0000000000
foodind3    .TREG        .USA         0.0000000000
foodind3    .TREG        .TREG        0.0000000000
foodind4    .rdm         .rdm         56099.6250000000
foodind4    .rdm         .UE          28663.8125000000
foodind4    .rdm         .USA         17966.2402000000
foodind4    .rdm         .TREG        7064.7247000000
foodind4    .UE          .rdm         19378.3906000000
foodind4    .UE          .UE          56975.5625000000
foodind4    .UE          .USA         3971.6420900000
foodind4    .UE          .TREG        3431.6636600000
foodind4    .USA         .rdm         15730.2061000000
foodind4    .USA         .UE          6504.4218800000
foodind4    .USA         .USA         0.1808816640
foodind4    .USA         .TREG        1182.0488200000
foodind4    .TREG        .rdm         0.0000000000
foodind4    .TREG        .UE          0.0000000000
foodind4    .TREG        .USA         0.0000000000
foodind4    .TREG        .TREG        0.0000000000
wood        .rdm         .rdm         21518.5488000000
wood        .rdm         .UE          11790.7412000000
wood        .rdm         .USA         7535.2973600000
wood        .rdm         .TREG        4130.0591000000
wood        .UE          .rdm         13777.6494000000
wood        .UE          .UE          26648.6230000000
wood        .UE          .USA         1937.9637500000
wood        .UE          .TREG        2095.6510600000
wood        .USA         .rdm         21652.9219000000
wood        .USA         .UE          2215.3947800000
wood        .USA         .USA         0.1139167850
wood        .USA         .TREG        1346.0979100000
wood        .TREG        .rdm         0.0000000000
wood        .TREG        .UE          0.0000000000
wood        .TREG        .USA         0.0000000000
wood        .TREG        .TREG        0.0000000000
manufac     .rdm         .rdm         950979.0000000000
manufac     .rdm         .UE          560649.5000000000
manufac     .rdm         .USA         438698.0940000000
manufac     .rdm         .TREG        80042.7520000000
manufac     .UE          .rdm         413016.7500000000
manufac     .UE          .UE          991502.6879999999
manufac     .UE          .USA         126421.5630000000
manufac     .UE          .TREG        37174.3790000000
manufac     .USA         .rdm         555908.5000000000
manufac     .USA         .UE          136788.2030000000
manufac     .USA         .USA         8.4321985200
manufac     .USA         .TREG        25289.3440000000
manufac     .TREG        .rdm         0.0000000000
manufac     .TREG        .UE          0.0000000000
manufac     .TREG        .USA         0.0000000000
manufac     .TREG        .TREG        0.0000000000
service     .rdm         .rdm         197422.4060000000
service     .rdm         .UE          183600.0940000000
service     .rdm         .USA         112478.2030000000
service     .rdm         .TREG        0.0000000000
service     .UE          .rdm         166007.8590000000
service     .UE          .UE          153571.8130000000
service     .UE          .USA         92771.5078000000
service     .UE          .TREG        0.0000000000
service     .USA         .rdm         81083.7969000000
service     .USA         .UE          71876.1641000000
service     .USA         .USA         66.6398697000
service     .USA         .TREG        0.0000000000
service     .TREG        .rdm         96760.7166907136
service     .TREG        .UE          94777.7851564588
service     .TREG        .USA         19833.6161296086
service     .TREG        .TREG        0.0000000000
o-cereal    .rdm         .rdm         4167.0498000000
o-cereal    .rdm         .UE          1048.2268100000
o-cereal    .rdm         .USA         6253.8017600000
o-cereal    .rdm         .TREG        1869.4919500000
o-cereal    .UE          .rdm         550.9091190000
o-cereal    .UE          .UE          2653.1377000000
o-cereal    .UE          .USA         395.8118900000
o-cereal    .UE          .TREG        254.2919880000
o-cereal    .USA         .rdm         514.2154540000
o-cereal    .USA         .UE          63.7106972000
o-cereal    .USA         .USA         0.0001833995
o-cereal    .USA         .TREG        49.8940922000
o-cereal    .TREG        .rdm         0.0000000000
o-cereal    .TREG        .UE          0.0000000000
o-cereal    .TREG        .USA         0.0000000000
o-cereal    .TREG        .TREG        0.0000000000
o-culture   .rdm         .rdm         23615.6543000000
o-culture   .rdm         .UE          4687.6826200000
o-culture   .rdm         .USA         8774.5263700000
o-culture   .rdm         .TREG        3985.2719500000
o-culture   .UE          .rdm         20472.5039000000
o-culture   .UE          .UE          21548.0488000000
o-culture   .UE          .USA         2119.6372100000
o-culture   .UE          .TREG        3681.8201200000
o-culture   .USA         .rdm         10678.5264000000
o-culture   .USA         .UE          638.9092410000
o-culture   .USA         .USA         0.0178306773
o-culture   .USA         .TREG        1236.8722980000
o-culture   .TREG        .rdm         0.0000000000
o-culture   .TREG        .UE          0.0000000000
o-culture   .TREG        .USA         0.0000000000
o-culture   .TREG        .TREG        0.0000000000
o-animals   .rdm         .rdm         6727.1674800000
o-animals   .rdm         .UE          2157.7746600000
o-animals   .rdm         .USA         2626.3960000000
o-animals   .rdm         .TREG        1043.8200600000
o-animals   .UE          .rdm         3671.3176300000
o-animals   .UE          .UE          6584.5732400000
o-animals   .UE          .USA         310.5050350000
o-animals   .UE          .TREG        444.3783580000
o-animals   .USA         .rdm         2231.8662100000
o-animals   .USA         .UE          147.2630920000
o-animals   .USA         .USA         0.0049961861
o-animals   .USA         .TREG        177.4328980000
o-animals   .TREG        .rdm         0.0000000000
o-animals   .TREG        .UE          0.0000000000
o-animals   .TREG        .USA         0.0000000000
o-animals   .TREG        .TREG        0.0000000000
/;

$onlisting
Parameter WIMP(I,RRTOT2,RRTOT) /
$offlisting
wheat       .rdm         .rdm         7456.4321300000
wheat       .rdm         .UE          458.0063780000
wheat       .rdm         .USA         378.7451170000
wheat       .rdm         .TREG        0.0000000000
wheat       .UE          .rdm         1331.7700200000
wheat       .UE          .UE          3057.1879900000
wheat       .UE          .USA         0.3897274430
wheat       .UE          .TREG        0.0000000000
wheat       .USA         .rdm         4097.3881800000
wheat       .USA         .UE          179.3255000000
wheat       .USA         .USA         0.0000010395
wheat       .USA         .TREG        0.0000000000
wheat       .TREG        .rdm         696.0515200000
wheat       .TREG        .UE          171.1899680000
wheat       .TREG        .USA         16.1003405150
wheat       .TREG        .TREG        0.0000000000
oilseeds    .rdm         .rdm         3366.2392600000
oilseeds    .rdm         .UE          2618.4846200000
oilseeds    .rdm         .USA         386.6227720000
oilseeds    .rdm         .TREG        0.0000000000
oilseeds    .UE          .rdm         220.7380070000
oilseeds    .UE          .UE          1363.5562700000
oilseeds    .UE          .USA         3.6542506200
oilseeds    .UE          .TREG        0.0000000000
oilseeds    .USA         .rdm         5623.2485400000
oilseeds    .USA         .UE          2152.6691900000
oilseeds    .USA         .USA         0.0000285224
oilseeds    .USA         .TREG        0.0000000000
oilseeds    .TREG        .rdm         840.1608350000
oilseeds    .TREG        .UE          536.7017900000
oilseeds    .TREG        .USA         21.9109263900
oilseeds    .TREG        .TREG        0.0000000000
sugar       .rdm         .rdm         21.7888145000
sugar       .rdm         .UE          9.0593586000
sugar       .rdm         .USA         6.7025837900
sugar       .rdm         .TREG        0.0000000000
sugar       .UE          .rdm         1.5851378400
sugar       .UE          .UE          10.4092464000
sugar       .UE          .USA         0.3121517000
sugar       .UE          .TREG        0.0000000000
sugar       .USA         .rdm         0.2819727060
sugar       .USA         .UE          0.0000377349
sugar       .USA         .USA         0.0000010310
sugar       .USA         .TREG        0.0000000000
sugar       .TREG        .rdm         1.0609439360
sugar       .TREG        .UE          1.1178331700
sugar       .TREG        .USA         0.3009953500
sugar       .TREG        .TREG        0.0000000000
lvstock     .rdm         .rdm         1036.4669200000
lvstock     .rdm         .UE          439.7056270000
lvstock     .rdm         .USA         1237.8288600000
lvstock     .rdm         .TREG        0.0000000000
lvstock     .UE          .rdm         421.9889220000
lvstock     .UE          .UE          2390.8549800000
lvstock     .UE          .USA         141.2442470000
lvstock     .UE          .TREG        0.0000000000
lvstock     .USA         .rdm         436.8529970000
lvstock     .USA         .UE          146.7102510000
lvstock     .USA         .USA         0.0000017658
lvstock     .USA         .TREG        0.0000000000
lvstock     .TREG        .rdm         88.6473110000
lvstock     .TREG        .UE          78.8441030000
lvstock     .TREG        .USA         28.1991540000
lvstock     .TREG        .TREG        0.0000000000
milk        .rdm         .rdm         61.5868301000
milk        .rdm         .UE          51.5400505000
milk        .rdm         .USA         22.8305187000
milk        .rdm         .TREG        0.0000000000
milk        .UE          .rdm         17.6766949000
milk        .UE          .UE          13.5264912000
milk        .UE          .USA         6.1721572900
milk        .UE          .TREG        0.0000000000
milk        .USA         .rdm         0.1571842130
milk        .USA         .UE          0.1271400300
milk        .USA         .USA         0.0001055340
milk        .USA         .TREG        0.0000000000
milk        .TREG        .rdm         0.0000000000
milk        .TREG        .UE          0.0000000000
milk        .TREG        .USA         0.0000000000
milk        .TREG        .TREG        0.0000000000
forest      .rdm         .rdm         4818.9848600000
forest      .rdm         .UE          1966.4556900000
forest      .rdm         .USA         292.1407780000
forest      .rdm         .TREG        0.0000000000
forest      .UE          .rdm         355.2275090000
forest      .UE          .UE          1119.6870100000
forest      .UE          .USA         35.0537415000
forest      .UE          .TREG        0.0000000000
forest      .USA         .rdm         1912.0358900000
forest      .USA         .UE          148.4378200000
forest      .USA         .USA         0.0067808772
forest      .USA         .TREG        0.0000000000
forest      .TREG        .rdm         1069.9477560000
forest      .TREG        .UE          317.7128370000
forest      .TREG        .USA         21.5624535000
forest      .TREG        .TREG        0.0000000000
ressource   .rdm         .rdm         164302.9690000000
ressource   .rdm         .UE          91128.3047000000
ressource   .rdm         .USA         65849.2031000000
ressource   .rdm         .TREG        0.0000000000
ressource   .UE          .rdm         7409.6533200000
ressource   .UE          .UE          22272.8438000000
ressource   .UE          .USA         2319.5866700000
ressource   .UE          .TREG        0.0000000000
ressource   .USA         .rdm         4914.8525400000
ressource   .USA         .UE          2244.1835900000
ressource   .USA         .USA         13.3922529000
ressource   .USA         .TREG        0.0000000000
ressource   .TREG        .rdm         15151.1125400000
ressource   .TREG        .UE          8481.1632200000
ressource   .TREG        .USA         4159.6096200000
ressource   .TREG        .TREG        0.0000000000
foodind1    .rdm         .rdm         10186.3848000000
foodind1    .rdm         .UE          3615.6037600000
foodind1    .rdm         .USA         2552.8967300000
foodind1    .rdm         .TREG        0.0000000000
foodind1    .UE          .rdm         5269.5966800000
foodind1    .UE          .UE          18660.9707000000
foodind1    .UE          .USA         343.3737180000
foodind1    .UE          .TREG        0.0000000000
foodind1    .USA         .rdm         7568.0703100000
foodind1    .USA         .UE          243.4439090000
foodind1    .USA         .USA         0.0468031950
foodind1    .USA         .TREG        0.0000000000
foodind1    .TREG        .rdm         1632.5102500000
foodind1    .TREG        .UE          606.3795250000
foodind1    .TREG        .USA         171.1107800000
foodind1    .TREG        .TREG        0.0000000000
foodind2    .rdm         .rdm         5323.6689500000
foodind2    .rdm         .UE          1147.9993900000
foodind2    .rdm         .USA         445.9537350000
foodind2    .rdm         .TREG        0.0000000000
foodind2    .UE          .rdm         5010.7075200000
foodind2    .UE          .UE          15249.7676000000
foodind2    .UE          .USA         586.7083740000
foodind2    .UE          .TREG        0.0000000000
foodind2    .USA         .rdm         672.0828250000
foodind2    .USA         .UE          40.1479912000
foodind2    .USA         .USA         0.0243837181
foodind2    .USA         .TREG        0.0000000000
foodind2    .TREG        .rdm         1309.4360320000
foodind2    .TREG        .UE          505.0629878000
foodind2    .TREG        .USA         50.9711000000
foodind2    .TREG        .TREG        0.0000000000
foodind3    .rdm         .rdm         5659.0014600000
foodind3    .rdm         .UE          1323.6514900000
foodind3    .rdm         .USA         1104.1711400000
foodind3    .rdm         .TREG        0.0000000000
foodind3    .UE          .rdm         1651.1269500000
foodind3    .UE          .UE          1573.4379900000
foodind3    .UE          .USA         9.6706113800
foodind3    .UE          .TREG        0.0000000000
foodind3    .USA         .rdm         67.0569229000
foodind3    .USA         .UE          11.7561140000
foodind3    .USA         .USA         0.0016584921
foodind3    .USA         .TREG        0.0000000000
foodind3    .TREG        .rdm         579.3510601000
foodind3    .TREG        .UE          237.5786844000
foodind3    .TREG        .USA         98.3294464200
foodind3    .TREG        .TREG        0.0000000000
foodind4    .rdm         .rdm         56782.3633000000
foodind4    .rdm         .UE          19592.8398000000
foodind4    .rdm         .USA         15850.0391000000
foodind4    .rdm         .TREG        0.0000000000
foodind4    .UE          .rdm         28005.1992000000
foodind4    .UE          .UE          56975.5625000000
foodind4    .UE          .USA         6417.4726600000
foodind4    .UE          .TREG        0.0000000000
foodind4    .USA         .rdm         17966.2402000000
foodind4    .USA         .UE          3971.6420900000
foodind4    .USA         .USA         0.1808816640
foodind4    .USA         .TREG        0.0000000000
foodind4    .TREG        .rdm         7064.7247000000
foodind4    .TREG        .UE          3431.6636600000
foodind4    .TREG        .USA         1182.0488200000
foodind4    .TREG        .TREG        0.0000000000
wood        .rdm         .rdm         21581.4316000000
wood        .rdm         .UE          13814.2324000000
wood        .rdm         .USA         21661.8457000000
wood        .rdm         .TREG        0.0000000000
wood        .UE          .rdm         11790.7412000000
wood        .UE          .UE          26648.6230000000
wood        .UE          .USA         2215.3947800000
wood        .UE          .TREG        0.0000000000
wood        .USA         .rdm         7535.2973600000
wood        .USA         .UE          1937.9637500000
wood        .USA         .USA         0.1139167850
wood        .USA         .TREG        0.0000000000
wood        .TREG        .rdm         4130.0591000000
wood        .TREG        .UE          2095.6510600000
wood        .TREG        .USA         1346.0979100000
wood        .TREG        .TREG        0.0000000000
manufac     .rdm         .rdm         957774.3129999999
manufac     .rdm         .UE          417520.0630000000
manufac     .rdm         .USA         562397.1879999999
manufac     .rdm         .TREG        0.0000000000
manufac     .UE          .rdm         560649.5000000000
manufac     .UE          .UE          991502.6879999999
manufac     .UE          .USA         136788.2340000000
manufac     .UE          .TREG        0.0000000000
manufac     .USA         .rdm         438698.0940000000
manufac     .USA         .UE          126421.5630000000
manufac     .USA         .USA         8.4322118800
manufac     .USA         .TREG        0.0000000000
manufac     .TREG        .rdm         80042.7520000000
manufac     .TREG        .UE          37174.3790000000
manufac     .TREG        .USA         25289.3440000000
manufac     .TREG        .TREG        0.0000000000
service     .rdm         .rdm         198264.9060000000
service     .rdm         .UE          166754.7340000000
service     .rdm         .USA         81669.5234000000
service     .rdm         .TREG        96760.7166907136
service     .UE          .rdm         183600.1410000000
service     .UE          .UE          153571.8130000000
service     .UE          .USA         71876.1797000000
service     .UE          .TREG        94777.7851564588
service     .USA         .rdm         112478.2030000000
service     .USA         .UE          92771.5078000000
service     .USA         .USA         66.6398697000
service     .USA         .TREG        19833.6161296086
service     .TREG        .rdm         0.0000000000
service     .TREG        .UE          0.0000000000
service     .TREG        .USA         0.0000000000
service     .TREG        .TREG        0.0000000000
o-cereal    .rdm         .rdm         4181.3671900000
o-cereal    .rdm         .UE          551.3666380000
o-cereal    .rdm         .USA         515.6093750000
o-cereal    .rdm         .TREG        0.0000000000
o-cereal    .UE          .rdm         782.0842290000
o-cereal    .UE          .UE          2653.1377000000
o-cereal    .UE          .USA         47.5309067000
o-cereal    .UE          .TREG        0.0000000000
o-cereal    .USA         .rdm         6252.4277300000
o-cereal    .USA         .UE          395.7383420000
o-cereal    .USA         .USA         0.0001833580
o-cereal    .USA         .TREG        0.0000000000
o-cereal    .TREG        .rdm         1869.4919500000
o-cereal    .TREG        .UE          254.2919880000
o-cereal    .TREG        .USA         49.8940922000
o-cereal    .TREG        .TREG        0.0000000000
o-culture   .rdm         .rdm         24061.2520000000
o-culture   .rdm         .UE          21126.9902000000
o-culture   .rdm         .USA         10948.6875000000
o-culture   .rdm         .TREG        0.0000000000
o-culture   .UE          .rdm         4661.4565400000
o-culture   .UE          .UE          21548.0488000000
o-culture   .UE          .USA         635.5335080000
o-culture   .UE          .TREG        0.0000000000
o-culture   .USA         .rdm         8774.5263700000
o-culture   .USA         .UE          2119.6372100000
o-culture   .USA         .USA         0.0178306773
o-culture   .USA         .TREG        0.0000000000
o-culture   .TREG        .rdm         3985.2719500000
o-culture   .TREG        .UE          3681.8201200000
o-culture   .TREG        .USA         1236.8722980000
o-culture   .TREG        .TREG        0.0000000000
o-animals   .rdm         .rdm         6756.4238300000
o-animals   .rdm         .UE          3695.1057100000
o-animals   .rdm         .USA         2243.4902300000
o-animals   .rdm         .TREG        0.0000000000
o-animals   .UE          .rdm         2157.7746600000
o-animals   .UE          .UE          6584.5732400000
o-animals   .UE          .USA         147.2630920000
o-animals   .UE          .TREG        0.0000000000
o-animals   .USA         .rdm         2626.3960000000
o-animals   .USA         .UE          310.5050350000
o-animals   .USA         .USA         0.0049961861
o-animals   .USA         .TREG        0.0000000000
o-animals   .TREG        .rdm         1043.8200600000
o-animals   .TREG        .UE          444.3783580000
o-animals   .TREG        .USA         177.4328980000
o-animals   .TREG        .TREG        0.0000000000
/;

Parameter TAR(I,RRTOT) /
$offlisting
wheat       .rdm         6546.9491210500
wheat       .UE          412.6796592502
wheat       .USA         10.0811754674
wheat       .TREG        0.0000000000
oilseeds    .rdm         4686.1224132900
oilseeds    .UE          0.0001795676
oilseeds    .USA         72.9256615320
oilseeds    .TREG        0.0000000000
sugar       .rdm         3.4893353890
sugar       .UE          22.8135219836
sugar       .USA         0.0476627096
sugar       .TREG        0.0000000000
lvstock     .rdm         782.5229626800
lvstock     .UE          228.0648700080
lvstock     .USA         15.0065057442
lvstock     .TREG        0.0000000000
milk        .rdm         12.7639639176
milk        .UE          0.0000063347
milk        .USA         -0.0000002838
milk        .TREG        0.0000000000
forest      .rdm         97.7131644360
forest      .UE          18.1912077939
forest      .USA         1.6170527826
forest      .TREG        0.0000000000
ressource   .rdm         3277.4928110300
ressource   .UE          1.0411740000
ressource   .USA         177.1022475540
ressource   .TREG        0.0000000000
foodind1    .rdm         10791.0536547460
foodind1    .UE          2626.3550799386
foodind1    .USA         142.0635672661
foodind1    .TREG        0.0000000000
foodind2    .rdm         8478.7594536839
foodind2    .UE          1093.4423468312
foodind2    .USA         460.4732706324
foodind2    .TREG        0.0000000000
foodind3    .rdm         1851.3564254200
foodind3    .UE          1128.7475488058
foodind3    .USA         647.8609442861
foodind3    .TREG        0.0000000000
foodind4    .rdm         35522.7397091000
foodind4    .UE          5781.4624231337
foodind4    .USA         1955.1700563903
foodind4    .TREG        0.0000000000
wood        .rdm         3041.6839981300
wood        .UE          452.0812123500
wood        .USA         205.6924397007
wood        .TREG        0.0000000000
manufac     .rdm         149201.6812490001
manufac     .UE          24618.8146919999
manufac     .USA         19623.9770677200
manufac     .TREG        0.0000000000
service     .rdm         1505.4321340999
service     .UE          0.0254904000
service     .USA         -0.0093600600
service     .TREG        0.0000000000
o-cereal    .rdm         6642.5209602000
o-cereal    .UE          505.6946853363
o-cereal    .USA         5.2654340277
o-cereal    .TREG        0.0000000000
o-culture   .rdm         9308.9024797000
o-culture   .UE          1788.4890558531
o-culture   .USA         1764.7680250465
o-culture   .TREG        0.0000000000
o-animals   .rdm         1295.8081954130
o-animals   .UE          252.7940561058
o-animals   .USA         10.9125837245
o-animals   .TREG        0.0000000000
/;


$onlisting
Parameter PRIM(F,i,RRTOT) /
$offlisting
Land        .wheat       .rdm         10620.6787000000
Land        .wheat       .UE          1400.9022200000
Land        .wheat       .USA         1742.8498500000
Land        .wheat       .TREG        0.0000000000
Land        .oilseeds    .rdm         14070.8115000000
Land        .oilseeds    .UE          825.9174800000
Land        .oilseeds    .USA         3167.9697300000
Land        .oilseeds    .TREG        0.0000000000
Land        .sugar       .rdm         8596.0849600000
Land        .sugar       .UE          489.7894590000
Land        .sugar       .USA         483.6680300000
Land        .sugar       .TREG        0.0000000000
Land        .lvstock     .rdm         12562.5859000000
Land        .lvstock     .UE          2483.8034700000
Land        .lvstock     .USA         2731.3425300000
Land        .lvstock     .TREG        0.0000000000
Land        .milk        .rdm         18110.2051000000
Land        .milk        .UE          3736.0656700000
Land        .milk        .USA         1075.6561300000
Land        .milk        .TREG        0.0000000000
Land        .forest      .rdm         0.0000000000
Land        .forest      .UE          0.0000000000
Land        .forest      .USA         0.0000000000
Land        .forest      .TREG        0.0000000000
Land        .ressource   .rdm         0.0000000000
Land        .ressource   .UE          0.0000000000
Land        .ressource   .USA         0.0000000000
Land        .ressource   .TREG        0.0000000000
Land        .foodind1    .rdm         0.0000000000
Land        .foodind1    .UE          0.0000000000
Land        .foodind1    .USA         0.0000000000
Land        .foodind1    .TREG        0.0000000000
Land        .foodind2    .rdm         0.0000000000
Land        .foodind2    .UE          0.0000000000
Land        .foodind2    .USA         0.0000000000
Land        .foodind2    .TREG        0.0000000000
Land        .foodind3    .rdm         0.0000000000
Land        .foodind3    .UE          0.0000000000
Land        .foodind3    .USA         0.0000000000
Land        .foodind3    .TREG        0.0000000000
Land        .foodind4    .rdm         0.0000000000
Land        .foodind4    .UE          0.0000000000
Land        .foodind4    .USA         0.0000000000
Land        .foodind4    .TREG        0.0000000000
Land        .wood        .rdm         0.0000000000
Land        .wood        .UE          0.0000000000
Land        .wood        .USA         0.0000000000
Land        .wood        .TREG        0.0000000000
Land        .manufac     .rdm         0.0000000000
Land        .manufac     .UE          0.0000000000
Land        .manufac     .USA         0.0000000000
Land        .manufac     .TREG        0.0000000000
Land        .service     .rdm         0.0000000000
Land        .service     .UE          0.0000000000
Land        .service     .USA         0.0000000000
Land        .service     .TREG        0.0000000000
Land        .o-cereal    .rdm         49421.9844000000
Land        .o-cereal    .UE          1396.6213400000
Land        .o-cereal    .USA         6542.9707000000
Land        .o-cereal    .TREG        0.0000000000
Land        .o-culture   .rdm         93509.9141000000
Land        .o-culture   .UE          7228.2011700000
Land        .o-culture   .USA         10270.7793000000
Land        .o-culture   .TREG        0.0000000000
Land        .o-animals   .rdm         24980.4824000000
Land        .o-animals   .UE          1801.1328100000
Land        .o-animals   .USA         1421.4979200000
Land        .o-animals   .TREG        0.0000000000
Capital     .wheat       .rdm         10251.5469000000
Capital     .wheat       .UE          2444.3083500000
Capital     .wheat       .USA         2116.3176300000
Capital     .wheat       .TREG        0.0000000000
Capital     .oilseeds    .rdm         11259.1650000000
Capital     .oilseeds    .UE          1529.5419900000
Capital     .oilseeds    .USA         3846.8205600000
Capital     .oilseeds    .TREG        0.0000000000
Capital     .sugar       .rdm         6745.2304700000
Capital     .sugar       .UE          811.3139650000
Capital     .sugar       .USA         587.3112790000
Capital     .sugar       .TREG        0.0000000000
Capital     .lvstock     .rdm         13178.5293000000
Capital     .lvstock     .UE          4161.1201200000
Capital     .lvstock     .USA         3316.6301300000
Capital     .lvstock     .TREG        0.0000000000
Capital     .milk        .rdm         16222.9951000000
Capital     .milk        .UE          6386.7768600000
Capital     .milk        .USA         1306.1538100000
Capital     .milk        .TREG        0.0000000000
Capital     .forest      .rdm         32612.6055000000
Capital     .forest      .UE          8713.2500000000
Capital     .forest      .USA         3865.1384300000
Capital     .forest      .TREG        0.0000000000
Capital     .ressource   .rdm         377192.4380000000
Capital     .ressource   .UE          89284.2188000000
Capital     .ressource   .USA         128804.5310000000
Capital     .ressource   .TREG        0.0000000000
Capital     .foodind1    .rdm         20692.4590000000
Capital     .foodind1    .UE          13495.8711000000
Capital     .foodind1    .USA         4709.3764600000
Capital     .foodind1    .TREG        0.0000000000
Capital     .foodind2    .rdm         18326.3223000000
Capital     .foodind2    .UE          15347.8994000000
Capital     .foodind2    .USA         7126.3422900000
Capital     .foodind2    .TREG        0.0000000000
Capital     .foodind3    .rdm         9802.9140600000
Capital     .foodind3    .UE          4608.9453100000
Capital     .foodind3    .USA         411.5811460000
Capital     .foodind3    .TREG        0.0000000000
Capital     .foodind4    .rdm         168075.5780000000
Capital     .foodind4    .UE          86516.7656000000
Capital     .foodind4    .USA         89037.8984000000
Capital     .foodind4    .TREG        0.0000000000
Capital     .wood        .rdm         37060.9102000000
Capital     .wood        .UE          16866.0449000000
Capital     .wood        .USA         26399.1074000000
Capital     .wood        .TREG        0.0000000000
Capital     .manufac     .rdm         1304682.2500000000
Capital     .manufac     .UE          564273.1250000000
Capital     .manufac     .USA         517757.1880000000
Capital     .manufac     .TREG        0.0000000000
Capital     .service     .rdm         2856252.5000000000
Capital     .service     .UE          2286175.7500000000
Capital     .service     .USA         2162541.2500000000
Capital     .service     .TREG        0.0000000000
Capital     .o-cereal    .rdm         28845.1855000000
Capital     .o-cereal    .UE          2523.8305700000
Capital     .o-cereal    .USA         7945.0351600000
Capital     .o-cereal    .TREG        0.0000000000
Capital     .o-culture   .rdm         74747.3125000000
Capital     .o-culture   .UE          12884.8135000000
Capital     .o-culture   .USA         12471.6621000000
Capital     .o-culture   .TREG        0.0000000000
Capital     .o-animals   .rdm         38011.8828000000
Capital     .o-animals   .UE          9008.9726600000
Capital     .o-animals   .USA         2108.0493200000
Capital     .o-animals   .TREG        0.0000000000
labunsk     .wheat       .rdm         19396.5137000000
labunsk     .wheat       .UE          7161.1528300000
labunsk     .wheat       .USA         2197.3601100000
labunsk     .wheat       .TREG        0.0000000000
labunsk     .oilseeds    .rdm         18849.3887000000
labunsk     .oilseeds    .UE          4613.8544900000
labunsk     .oilseeds    .USA         3994.1315900000
labunsk     .oilseeds    .TREG        0.0000000000
labunsk     .sugar       .rdm         10853.1660000000
labunsk     .sugar       .UE          2488.8388700000
labunsk     .sugar       .USA         609.8017580000
labunsk     .sugar       .TREG        0.0000000000
labunsk     .lvstock     .rdm         22285.3711000000
labunsk     .lvstock     .UE          12906.4922000000
labunsk     .lvstock     .USA         3443.6377000000
labunsk     .lvstock     .TREG        0.0000000000
labunsk     .milk        .rdm         26661.2031000000
labunsk     .milk        .UE          19086.6191000000
labunsk     .milk        .USA         1356.1718800000
labunsk     .milk        .TREG        0.0000000000
labunsk     .forest      .rdm         22064.1641000000
labunsk     .forest      .UE          3529.8566900000
labunsk     .forest      .USA         1363.3562000000
labunsk     .forest      .TREG        0.0000000000
labunsk     .ressource   .rdm         122449.7270000000
labunsk     .ressource   .UE          20343.1133000000
labunsk     .ressource   .USA         61606.2188000000
labunsk     .ressource   .TREG        0.0000000000
labunsk     .foodind1    .rdm         15251.8135000000
labunsk     .foodind1    .UE          12358.6064000000
labunsk     .foodind1    .USA         13300.2510000000
labunsk     .foodind1    .TREG        0.0000000000
labunsk     .foodind2    .rdm         9409.7724600000
labunsk     .foodind2    .UE          9520.6084000000
labunsk     .foodind2    .USA         5348.5996100000
labunsk     .foodind2    .TREG        0.0000000000
labunsk     .foodind3    .rdm         5215.1918900000
labunsk     .foodind3    .UE          2204.8327600000
labunsk     .foodind3    .USA         735.0536500000
labunsk     .foodind3    .TREG        0.0000000000
labunsk     .foodind4    .rdm         102862.6170000000
labunsk     .foodind4    .UE          52279.4805000000
labunsk     .foodind4    .USA         38272.9492000000
labunsk     .foodind4    .TREG        0.0000000000
labunsk     .wood        .rdm         37491.1289000000
labunsk     .wood        .UE          24822.8887000000
labunsk     .wood        .USA         33927.4648000000
labunsk     .wood        .TREG        0.0000000000
labunsk     .manufac     .rdm         1287470.0000000000
labunsk     .manufac     .UE          825756.3750000000
labunsk     .manufac     .USA         779398.8129999999
labunsk     .manufac     .TREG        0.0000000000
labunsk     .service     .rdm         2153954.5000000000
labunsk     .service     .UE          1292204.6300000000
labunsk     .service     .USA         1898692.3800000000
labunsk     .service     .TREG        0.0000000000
labunsk     .o-cereal    .rdm         71469.4141000000
labunsk     .o-cereal    .UE          7214.0771500000
labunsk     .o-cereal    .USA         8249.2832000000
labunsk     .o-cereal    .TREG        0.0000000000
labunsk     .o-culture   .rdm         156807.5310000000
labunsk     .o-culture   .UE          39416.2188000000
labunsk     .o-culture   .USA         12949.2520000000
labunsk     .o-culture   .TREG        0.0000000000
labunsk     .o-animals   .rdm         57865.6680000000
labunsk     .o-animals   .UE          15978.2598000000
labunsk     .o-animals   .USA         2038.2226600000
labunsk     .o-animals   .TREG        0.0000000000
labskil     .wheat       .rdm         336.4285580000
labskil     .wheat       .UE          522.4876100000
labskil     .wheat       .USA         167.9360350000
labskil     .wheat       .TREG        0.0000000000
labskil     .oilseeds    .rdm         297.5203550000
labskil     .oilseeds    .UE          336.6332090000
labskil     .oilseeds    .USA         305.2565310000
labskil     .oilseeds    .TREG        0.0000000000
labskil     .sugar       .rdm         138.7274630000
labskil     .sugar       .UE          181.5891110000
labskil     .sugar       .USA         46.6048737000
labskil     .sugar       .TREG        0.0000000000
labskil     .lvstock     .rdm         420.9153440000
labskil     .lvstock     .UE          941.6754150000
labskil     .lvstock     .USA         263.1843870000
labskil     .lvstock     .TREG        0.0000000000
labskil     .milk        .rdm         524.0563960000
labskil     .milk        .UE          1392.5860600000
labskil     .milk        .USA         103.6471480000
labskil     .milk        .TREG        0.0000000000
labskil     .forest      .rdm         489.1868590000
labskil     .forest      .UE          257.5432130000
labskil     .forest      .USA         104.1962200000
labskil     .forest      .TREG        0.0000000000
labskil     .ressource   .rdm         42925.0664000000
labskil     .ressource   .UE          23767.3633000000
labskil     .ressource   .USA         28577.9922000000
labskil     .ressource   .TREG        0.0000000000
labskil     .foodind1    .rdm         3543.9809600000
labskil     .foodind1    .UE          4410.1948200000
labskil     .foodind1    .USA         2183.1611300000
labskil     .foodind1    .TREG        0.0000000000
labskil     .foodind2    .rdm         2356.8503400000
labskil     .foodind2    .UE          3139.7756300000
labskil     .foodind2    .USA         877.9424440000
labskil     .foodind2    .TREG        0.0000000000
labskil     .foodind3    .rdm         1260.6803000000
labskil     .foodind3    .UE          692.4506840000
labskil     .foodind3    .USA         273.2503970000
labskil     .foodind3    .TREG        0.0000000000
labskil     .foodind4    .rdm         29622.4375000000
labskil     .foodind4    .UE          17166.6836000000
labskil     .foodind4    .USA         15227.0107000000
labskil     .foodind4    .TREG        0.0000000000
labskil     .wood        .rdm         7301.7856400000
labskil     .wood        .UE          5974.7397500000
labskil     .wood        .USA         9906.4677700000
labskil     .wood        .TREG        0.0000000000
labskil     .manufac     .rdm         486098.7190000000
labskil     .manufac     .UE          354234.8750000000
labskil     .manufac     .USA         410400.5630000000
labskil     .manufac     .TREG        0.0000000000
labskil     .service     .rdm         1413742.7500000000
labskil     .service     .UE          1146676.5000000000
labskil     .service     .USA         1565486.2500000000
labskil     .service     .TREG        0.0000000000
labskil     .o-cereal    .rdm         804.8341670000
labskil     .o-cereal    .UE          526.3489990000
labskil     .o-cereal    .USA         630.4619140000
labskil     .o-cereal    .TREG        0.0000000000
labskil     .o-culture   .rdm         2170.0170900000
labskil     .o-culture   .UE          2875.8620600000
labskil     .o-culture   .USA         989.6629640000
labskil     .o-culture   .TREG        0.0000000000
labskil     .o-animals   .rdm         778.5399170000
labskil     .o-animals   .UE          1165.7960200000
labskil     .o-animals   .USA         155.7737430000
labskil     .o-animals   .TREG        0.0000000000
nat-ress    .wheat       .rdm         0.0000000000
nat-ress    .wheat       .UE          0.0000000000
nat-ress    .wheat       .USA         0.0000000000
nat-ress    .wheat       .TREG        0.0000000000
nat-ress    .oilseeds    .rdm         0.0000000000
nat-ress    .oilseeds    .UE          0.0000000000
nat-ress    .oilseeds    .USA         0.0000000000
nat-ress    .oilseeds    .TREG        0.0000000000
nat-ress    .sugar       .rdm         0.0000000000
nat-ress    .sugar       .UE          0.0000000000
nat-ress    .sugar       .USA         0.0000000000
nat-ress    .sugar       .TREG        0.0000000000
nat-ress    .lvstock     .rdm         0.0000000000
nat-ress    .lvstock     .UE          0.0000000000
nat-ress    .lvstock     .USA         0.0000000000
nat-ress    .lvstock     .TREG        0.0000000000
nat-ress    .milk        .rdm         0.0000000000
nat-ress    .milk        .UE          0.0000000000
nat-ress    .milk        .USA         0.0000000000
nat-ress    .milk        .TREG        0.0000000000
nat-ress    .forest      .rdm         6732.1811500000
nat-ress    .forest      .UE          1363.4368900000
nat-ress    .forest      .USA         941.8303220000
nat-ress    .forest      .TREG        0.0000000000
nat-ress    .ressource   .rdm         134115.6250000000
nat-ress    .ressource   .UE          10089.4902000000
nat-ress    .ressource   .USA         23192.3164000000
nat-ress    .ressource   .TREG        0.0000000000
nat-ress    .foodind1    .rdm         0.0000000000
nat-ress    .foodind1    .UE          0.0000000000
nat-ress    .foodind1    .USA         0.0000000000
nat-ress    .foodind1    .TREG        0.0000000000
nat-ress    .foodind2    .rdm         0.0000000000
nat-ress    .foodind2    .UE          0.0000000000
nat-ress    .foodind2    .USA         0.0000000000
nat-ress    .foodind2    .TREG        0.0000000000
nat-ress    .foodind3    .rdm         0.0000000000
nat-ress    .foodind3    .UE          0.0000000000
nat-ress    .foodind3    .USA         0.0000000000
nat-ress    .foodind3    .TREG        0.0000000000
nat-ress    .foodind4    .rdm         0.0000000000
nat-ress    .foodind4    .UE          0.0000000000
nat-ress    .foodind4    .USA         0.0000000000
nat-ress    .foodind4    .TREG        0.0000000000
nat-ress    .wood        .rdm         0.0000000000
nat-ress    .wood        .UE          0.0000000000
nat-ress    .wood        .USA         0.0000000000
nat-ress    .wood        .TREG        0.0000000000
nat-ress    .manufac     .rdm         0.0000000000
nat-ress    .manufac     .UE          0.0000000000
nat-ress    .manufac     .USA         0.0000000000
nat-ress    .manufac     .TREG        0.0000000000
nat-ress    .service     .rdm         0.0000000000
nat-ress    .service     .UE          0.0000000000
nat-ress    .service     .USA         0.0000000000
nat-ress    .service     .TREG        0.0000000000
nat-ress    .o-cereal    .rdm         0.0000000000
nat-ress    .o-cereal    .UE          0.0000000000
nat-ress    .o-cereal    .USA         0.0000000000
nat-ress    .o-cereal    .TREG        0.0000000000
nat-ress    .o-culture   .rdm         0.0000000000
nat-ress    .o-culture   .UE          0.0000000000
nat-ress    .o-culture   .USA         0.0000000000
nat-ress    .o-culture   .TREG        0.0000000000
nat-ress    .o-animals   .rdm         23578.3223000000
nat-ress    .o-animals   .UE          8441.8486300000
nat-ress    .o-animals   .USA         368.6501460000
nat-ress    .o-animals   .TREG        0.0000000000
/;

$onlisting
Parameter PRIMT(F,i,RRTOT) /
$offlisting
Land        .wheat       .rdm         0.0011300000
Land        .wheat       .UE          -0.0008200000
Land        .wheat       .USA         0.0002500000
Land        .wheat       .TREG        0.0000000000
Land        .oilseeds    .rdm         -0.0004860000
Land        .oilseeds    .UE          -0.0004800000
Land        .oilseeds    .USA         0.0000020000
Land        .oilseeds    .TREG        0.0000000000
Land        .sugar       .rdm         0.0006797000
Land        .sugar       .UE          -0.0000610000
Land        .sugar       .USA         0.0000002000
Land        .sugar       .TREG        0.0000000000
Land        .lvstock     .rdm         0.0014420000
Land        .lvstock     .UE          0.0001770000
Land        .lvstock     .USA         0.0000030000
Land        .lvstock     .TREG        0.0000000000
Land        .milk        .rdm         -0.0015040000
Land        .milk        .UE          0.0006110000
Land        .milk        .USA         -0.0000070000
Land        .milk        .TREG        0.0000000000
Land        .forest      .rdm         0.0000000000
Land        .forest      .UE          0.0000000000
Land        .forest      .USA         0.0000000000
Land        .forest      .TREG        0.0000000000
Land        .ressource   .rdm         0.0000000000
Land        .ressource   .UE          0.0000000000
Land        .ressource   .USA         0.0000000000
Land        .ressource   .TREG        0.0000000000
Land        .foodind1    .rdm         0.0000000000
Land        .foodind1    .UE          0.0000000000
Land        .foodind1    .USA         0.0000000000
Land        .foodind1    .TREG        0.0000000000
Land        .foodind2    .rdm         0.0000000000
Land        .foodind2    .UE          0.0000000000
Land        .foodind2    .USA         0.0000000000
Land        .foodind2    .TREG        0.0000000000
Land        .foodind3    .rdm         0.0000000000
Land        .foodind3    .UE          0.0000000000
Land        .foodind3    .USA         0.0000000000
Land        .foodind3    .TREG        0.0000000000
Land        .foodind4    .rdm         0.0000000000
Land        .foodind4    .UE          0.0000000000
Land        .foodind4    .USA         0.0000000000
Land        .foodind4    .TREG        0.0000000000
Land        .wood        .rdm         0.0000000000
Land        .wood        .UE          0.0000000000
Land        .wood        .USA         0.0000000000
Land        .wood        .TREG        0.0000000000
Land        .manufac     .rdm         0.0000000000
Land        .manufac     .UE          0.0000000000
Land        .manufac     .USA         0.0000000000
Land        .manufac     .TREG        0.0000000000
Land        .service     .rdm         0.0000000000
Land        .service     .UE          0.0000000000
Land        .service     .USA         0.0000000000
Land        .service     .TREG        0.0000000000
Land        .o-cereal    .rdm         -0.0029200000
Land        .o-cereal    .UE          -0.0002400000
Land        .o-cereal    .USA         -0.0009000000
Land        .o-cereal    .TREG        0.0000000000
Land        .o-culture   .rdm         0.0059560000
Land        .o-culture   .UE          0.0000000000
Land        .o-culture   .USA         -0.0004781900
Land        .o-culture   .TREG        0.0000000000
Land        .o-animals   .rdm         0.0030240000
Land        .o-animals   .UE          -0.0003070000
Land        .o-animals   .USA         0.0000010000
Land        .o-animals   .TREG        0.0000000000
Capital     .wheat       .rdm         0.0010270000
Capital     .wheat       .UE          0.0002400000
Capital     .wheat       .USA         -0.0000052000
Capital     .wheat       .TREG        0.0000000000
Capital     .oilseeds    .rdm         -0.0011936000
Capital     .oilseeds    .UE          -0.0002400000
Capital     .oilseeds    .USA         -0.0000065000
Capital     .oilseeds    .TREG        0.0000000000
Capital     .sugar       .rdm         -0.0007502000
Capital     .sugar       .UE          0.0000000000
Capital     .sugar       .USA         0.0000006600
Capital     .sugar       .TREG        0.0000000000
Capital     .lvstock     .rdm         0.0001020000
Capital     .lvstock     .UE          0.0009800000
Capital     .lvstock     .USA         0.0000020000
Capital     .lvstock     .TREG        0.0000000000
Capital     .milk        .rdm         0.0007100000
Capital     .milk        .UE          0.0005040000
Capital     .milk        .USA         0.0000020000
Capital     .milk        .TREG        0.0000000000
Capital     .forest      .rdm         0.0000000000
Capital     .forest      .UE          0.0000000000
Capital     .forest      .USA         0.0000000000
Capital     .forest      .TREG        0.0000000000
Capital     .ressource   .rdm         0.0000000000
Capital     .ressource   .UE          0.0000000000
Capital     .ressource   .USA         0.0000000000
Capital     .ressource   .TREG        0.0000000000
Capital     .foodind1    .rdm         0.0000000000
Capital     .foodind1    .UE          0.0000000000
Capital     .foodind1    .USA         0.0000000000
Capital     .foodind1    .TREG        0.0000000000
Capital     .foodind2    .rdm         0.0000000000
Capital     .foodind2    .UE          0.0000000000
Capital     .foodind2    .USA         0.0000000000
Capital     .foodind2    .TREG        0.0000000000
Capital     .foodind3    .rdm         0.0000000000
Capital     .foodind3    .UE          0.0000000000
Capital     .foodind3    .USA         0.0000000000
Capital     .foodind3    .TREG        0.0000000000
Capital     .foodind4    .rdm         0.0000000000
Capital     .foodind4    .UE          0.0000000000
Capital     .foodind4    .USA         0.0000000000
Capital     .foodind4    .TREG        0.0000000000
Capital     .wood        .rdm         0.0000000000
Capital     .wood        .UE          0.0000000000
Capital     .wood        .USA         0.0000000000
Capital     .wood        .TREG        0.0000000000
Capital     .manufac     .rdm         0.0000000000
Capital     .manufac     .UE          0.0000000000
Capital     .manufac     .USA         0.0000000000
Capital     .manufac     .TREG        0.0000000000
Capital     .service     .rdm         0.0000000000
Capital     .service     .UE          0.0000000000
Capital     .service     .USA         0.0000000000
Capital     .service     .TREG        0.0000000000
Capital     .o-cereal    .rdm         0.0013960000
Capital     .o-cereal    .UE          -0.0002500000
Capital     .o-cereal    .USA         0.0000560000
Capital     .o-cereal    .TREG        0.0000000000
Capital     .o-culture   .rdm         0.0041355400
Capital     .o-culture   .UE          0.0000000000
Capital     .o-culture   .USA         -0.0001870900
Capital     .o-culture   .TREG        0.0000000000
Capital     .o-animals   .rdm         -0.0031990000
Capital     .o-animals   .UE          0.0000920000
Capital     .o-animals   .USA         0.0001165000
Capital     .o-animals   .TREG        0.0000000000
labunsk     .wheat       .rdm         0.0000000000
labunsk     .wheat       .UE          0.0000000000
labunsk     .wheat       .USA         0.0000000000
labunsk     .wheat       .TREG        0.0000000000
labunsk     .oilseeds    .rdm         0.0000000000
labunsk     .oilseeds    .UE          0.0000000000
labunsk     .oilseeds    .USA         0.0000000000
labunsk     .oilseeds    .TREG        0.0000000000
labunsk     .sugar       .rdm         0.0000000000
labunsk     .sugar       .UE          0.0000000000
labunsk     .sugar       .USA         0.0000000000
labunsk     .sugar       .TREG        0.0000000000
labunsk     .lvstock     .rdm         0.0000000000
labunsk     .lvstock     .UE          0.0000000000
labunsk     .lvstock     .USA         0.0000000000
labunsk     .lvstock     .TREG        0.0000000000
labunsk     .milk        .rdm         0.0000000000
labunsk     .milk        .UE          0.0000000000
labunsk     .milk        .USA         0.0000000000
labunsk     .milk        .TREG        0.0000000000
labunsk     .forest      .rdm         0.0000000000
labunsk     .forest      .UE          0.0000000000
labunsk     .forest      .USA         0.0000000000
labunsk     .forest      .TREG        0.0000000000
labunsk     .ressource   .rdm         0.0000000000
labunsk     .ressource   .UE          0.0000000000
labunsk     .ressource   .USA         0.0000000000
labunsk     .ressource   .TREG        0.0000000000
labunsk     .foodind1    .rdm         0.0000000000
labunsk     .foodind1    .UE          0.0000000000
labunsk     .foodind1    .USA         0.0000000000
labunsk     .foodind1    .TREG        0.0000000000
labunsk     .foodind2    .rdm         0.0000000000
labunsk     .foodind2    .UE          0.0000000000
labunsk     .foodind2    .USA         0.0000000000
labunsk     .foodind2    .TREG        0.0000000000
labunsk     .foodind3    .rdm         0.0000000000
labunsk     .foodind3    .UE          0.0000000000
labunsk     .foodind3    .USA         0.0000000000
labunsk     .foodind3    .TREG        0.0000000000
labunsk     .foodind4    .rdm         0.0000000000
labunsk     .foodind4    .UE          0.0000000000
labunsk     .foodind4    .USA         0.0000000000
labunsk     .foodind4    .TREG        0.0000000000
labunsk     .wood        .rdm         0.0000000000
labunsk     .wood        .UE          0.0000000000
labunsk     .wood        .USA         0.0000000000
labunsk     .wood        .TREG        0.0000000000
labunsk     .manufac     .rdm         0.0000000000
labunsk     .manufac     .UE          0.0000000000
labunsk     .manufac     .USA         0.0000000000
labunsk     .manufac     .TREG        0.0000000000
labunsk     .service     .rdm         0.0000000000
labunsk     .service     .UE          0.0000000000
labunsk     .service     .USA         0.0000000000
labunsk     .service     .TREG        0.0000000000
labunsk     .o-cereal    .rdm         0.0000000000
labunsk     .o-cereal    .UE          0.0000000000
labunsk     .o-cereal    .USA         0.0000000000
labunsk     .o-cereal    .TREG        0.0000000000
labunsk     .o-culture   .rdm         0.0000000000
labunsk     .o-culture   .UE          0.0000000000
labunsk     .o-culture   .USA         0.0000000000
labunsk     .o-culture   .TREG        0.0000000000
labunsk     .o-animals   .rdm         0.0000000000
labunsk     .o-animals   .UE          0.0000000000
labunsk     .o-animals   .USA         0.0000000000
labunsk     .o-animals   .TREG        0.0000000000
labskil     .wheat       .rdm         0.0000000000
labskil     .wheat       .UE          0.0000000000
labskil     .wheat       .USA         0.0000000000
labskil     .wheat       .TREG        0.0000000000
labskil     .oilseeds    .rdm         0.0000000000
labskil     .oilseeds    .UE          0.0000000000
labskil     .oilseeds    .USA         0.0000000000
labskil     .oilseeds    .TREG        0.0000000000
labskil     .sugar       .rdm         0.0000000000
labskil     .sugar       .UE          0.0000000000
labskil     .sugar       .USA         0.0000000000
labskil     .sugar       .TREG        0.0000000000
labskil     .lvstock     .rdm         0.0000000000
labskil     .lvstock     .UE          0.0000000000
labskil     .lvstock     .USA         0.0000000000
labskil     .lvstock     .TREG        0.0000000000
labskil     .milk        .rdm         0.0000000000
labskil     .milk        .UE          0.0000000000
labskil     .milk        .USA         0.0000000000
labskil     .milk        .TREG        0.0000000000
labskil     .forest      .rdm         0.0000000000
labskil     .forest      .UE          0.0000000000
labskil     .forest      .USA         0.0000000000
labskil     .forest      .TREG        0.0000000000
labskil     .ressource   .rdm         0.0000000000
labskil     .ressource   .UE          0.0000000000
labskil     .ressource   .USA         0.0000000000
labskil     .ressource   .TREG        0.0000000000
labskil     .foodind1    .rdm         0.0000000000
labskil     .foodind1    .UE          0.0000000000
labskil     .foodind1    .USA         0.0000000000
labskil     .foodind1    .TREG        0.0000000000
labskil     .foodind2    .rdm         0.0000000000
labskil     .foodind2    .UE          0.0000000000
labskil     .foodind2    .USA         0.0000000000
labskil     .foodind2    .TREG        0.0000000000
labskil     .foodind3    .rdm         0.0000000000
labskil     .foodind3    .UE          0.0000000000
labskil     .foodind3    .USA         0.0000000000
labskil     .foodind3    .TREG        0.0000000000
labskil     .foodind4    .rdm         0.0000000000
labskil     .foodind4    .UE          0.0000000000
labskil     .foodind4    .USA         0.0000000000
labskil     .foodind4    .TREG        0.0000000000
labskil     .wood        .rdm         0.0000000000
labskil     .wood        .UE          0.0000000000
labskil     .wood        .USA         0.0000000000
labskil     .wood        .TREG        0.0000000000
labskil     .manufac     .rdm         0.0000000000
labskil     .manufac     .UE          0.0000000000
labskil     .manufac     .USA         0.0000000000
labskil     .manufac     .TREG        0.0000000000
labskil     .service     .rdm         0.0000000000
labskil     .service     .UE          0.0000000000
labskil     .service     .USA         0.0000000000
labskil     .service     .TREG        0.0000000000
labskil     .o-cereal    .rdm         0.0000000000
labskil     .o-cereal    .UE          0.0000000000
labskil     .o-cereal    .USA         0.0000000000
labskil     .o-cereal    .TREG        0.0000000000
labskil     .o-culture   .rdm         0.0000000000
labskil     .o-culture   .UE          0.0000000000
labskil     .o-culture   .USA         0.0000000000
labskil     .o-culture   .TREG        0.0000000000
labskil     .o-animals   .rdm         0.0000000000
labskil     .o-animals   .UE          0.0000000000
labskil     .o-animals   .USA         0.0000000000
labskil     .o-animals   .TREG        0.0000000000
nat-ress    .wheat       .rdm         0.0000000000
nat-ress    .wheat       .UE          0.0000000000
nat-ress    .wheat       .USA         0.0000000000
nat-ress    .wheat       .TREG        0.0000000000
nat-ress    .oilseeds    .rdm         0.0000000000
nat-ress    .oilseeds    .UE          0.0000000000
nat-ress    .oilseeds    .USA         0.0000000000
nat-ress    .oilseeds    .TREG        0.0000000000
nat-ress    .sugar       .rdm         0.0000000000
nat-ress    .sugar       .UE          0.0000000000
nat-ress    .sugar       .USA         0.0000000000
nat-ress    .sugar       .TREG        0.0000000000
nat-ress    .lvstock     .rdm         0.0000000000
nat-ress    .lvstock     .UE          0.0000000000
nat-ress    .lvstock     .USA         0.0000000000
nat-ress    .lvstock     .TREG        0.0000000000
nat-ress    .milk        .rdm         0.0000000000
nat-ress    .milk        .UE          0.0000000000
nat-ress    .milk        .USA         0.0000000000
nat-ress    .milk        .TREG        0.0000000000
nat-ress    .forest      .rdm         0.0000000000
nat-ress    .forest      .UE          0.0000000000
nat-ress    .forest      .USA         0.0000000000
nat-ress    .forest      .TREG        0.0000000000
nat-ress    .ressource   .rdm         0.0000000000
nat-ress    .ressource   .UE          0.0000000000
nat-ress    .ressource   .USA         0.0000000000
nat-ress    .ressource   .TREG        0.0000000000
nat-ress    .foodind1    .rdm         0.0000000000
nat-ress    .foodind1    .UE          0.0000000000
nat-ress    .foodind1    .USA         0.0000000000
nat-ress    .foodind1    .TREG        0.0000000000
nat-ress    .foodind2    .rdm         0.0000000000
nat-ress    .foodind2    .UE          0.0000000000
nat-ress    .foodind2    .USA         0.0000000000
nat-ress    .foodind2    .TREG        0.0000000000
nat-ress    .foodind3    .rdm         0.0000000000
nat-ress    .foodind3    .UE          0.0000000000
nat-ress    .foodind3    .USA         0.0000000000
nat-ress    .foodind3    .TREG        0.0000000000
nat-ress    .foodind4    .rdm         0.0000000000
nat-ress    .foodind4    .UE          0.0000000000
nat-ress    .foodind4    .USA         0.0000000000
nat-ress    .foodind4    .TREG        0.0000000000
nat-ress    .wood        .rdm         0.0000000000
nat-ress    .wood        .UE          0.0000000000
nat-ress    .wood        .USA         0.0000000000
nat-ress    .wood        .TREG        0.0000000000
nat-ress    .manufac     .rdm         0.0000000000
nat-ress    .manufac     .UE          0.0000000000
nat-ress    .manufac     .USA         0.0000000000
nat-ress    .manufac     .TREG        0.0000000000
nat-ress    .service     .rdm         0.0000000000
nat-ress    .service     .UE          0.0000000000
nat-ress    .service     .USA         0.0000000000
nat-ress    .service     .TREG        0.0000000000
nat-ress    .o-cereal    .rdm         0.0000000000
nat-ress    .o-cereal    .UE          0.0000000000
nat-ress    .o-cereal    .USA         0.0000000000
nat-ress    .o-cereal    .TREG        0.0000000000
nat-ress    .o-culture   .rdm         0.0000000000
nat-ress    .o-culture   .UE          0.0000000000
nat-ress    .o-culture   .USA         0.0000000000
nat-ress    .o-culture   .TREG        0.0000000000
nat-ress    .o-animals   .rdm         0.0000000000
nat-ress    .o-animals   .UE          0.0000000000
nat-ress    .o-animals   .USA         0.0000000000
nat-ress    .o-animals   .TREG        0.0000000000
/;


$onlisting
Parameter INPIT(I,RRTOT) /
$offlisting
wheat       .rdm         0.8505260000
wheat       .UE          0.0000000000
wheat       .USA         0.0000000000
wheat       .TREG        0.0000000000
oilseeds    .rdm         -0.0195460000
oilseeds    .UE          0.0000000000
oilseeds    .USA         0.0000000000
oilseeds    .TREG        0.0000000000
sugar       .rdm         -0.3310563380
sugar       .UE          0.3150672900
sugar       .USA         0.0000000000
sugar       .TREG        0.0000000000
lvstock     .rdm         1.7385430000
lvstock     .UE          0.6370926000
lvstock     .USA         0.0000000000
lvstock     .TREG        0.0000000000
milk        .rdm         20.4576384000
milk        .UE          1.9123343880
milk        .USA         0.0000000000
milk        .TREG        0.0000000000
forest      .rdm         0.6624140000
forest      .UE          66.4636690000
forest      .USA         0.0000000000
forest      .TREG        0.0000000000
ressource   .rdm         1.7793580000
ressource   .UE          7.5218563600
ressource   .USA         0.0000000000
ressource   .TREG        0.0000000000
foodind1    .rdm         1.8938065000
foodind1    .UE          0.0000000000
foodind1    .USA         0.0000000000
foodind1    .TREG        0.0000000000
foodind2    .rdm         0.3220708000
foodind2    .UE          0.0000000000
foodind2    .USA         0.0000000000
foodind2    .TREG        0.0000000000
foodind3    .rdm         1.0332947000
foodind3    .UE          0.4195327700
foodind3    .USA         0.0000000000
foodind3    .TREG        0.0000000000
foodind4    .rdm         5.9342650000
foodind4    .UE          0.9006538000
foodind4    .USA         0.0000000000
foodind4    .TREG        0.0000000000
wood        .rdm         548.5846900000
wood        .UE          536.2885800000
wood        .USA         0.0000000000
wood        .TREG        0.0000000000
manufac     .rdm         72720.6560000000
manufac     .UE          69924.6920000000
manufac     .USA         0.0000000000
manufac     .TREG        0.0000000000
service     .rdm         4883.1721000000
service     .UE          7465.2169100000
service     .USA         0.0000000000
service     .TREG        0.0000000000
o-cereal    .rdm         42.6896430000
o-cereal    .UE          0.0000000000
o-cereal    .USA         0.0000000000
o-cereal    .TREG        0.0000000000
o-culture   .rdm         41.4227890000
o-culture   .UE          31.1783786000
o-culture   .USA         0.0000000000
o-culture   .TREG        0.0000000000
o-animals   .rdm         10.3989920000
o-animals   .UE          30.3723600000
o-animals   .USA         0.0000000000
o-animals   .TREG        0.0000000000
/;


$onlisting
Parameter EXPT(I,RRTOT2,RRTOT) /
$offlisting
wheat       .rdm         .rdm         33.3564500000
wheat       .rdm         .UE          -121.3735300000
wheat       .rdm         .USA         0.0000000000
wheat       .rdm         .TREG        0.0000000000
wheat       .UE          .rdm         0.5783380000
wheat       .UE          .UE          0.0000000000
wheat       .UE          .USA         0.0000000000
wheat       .UE          .TREG        0.0000000000
wheat       .USA         .rdm         1.0150140000
wheat       .USA         .UE          -0.0355186470
wheat       .USA         .USA         0.0000000000
wheat       .USA         .TREG        0.0000000000
wheat       .TREG        .rdm         0.0000000000
wheat       .TREG        .UE          0.0000000000
wheat       .TREG        .USA         0.0000000000
wheat       .TREG        .TREG        0.0000000000
oilseeds    .rdm         .rdm         85.9863300000
oilseeds    .rdm         .UE          0.0000000000
oilseeds    .rdm         .USA         0.0000000000
oilseeds    .rdm         .TREG        0.0000000000
oilseeds    .UE          .rdm         186.9519100000
oilseeds    .UE          .UE          0.0000000000
oilseeds    .UE          .USA         0.0000000000
oilseeds    .UE          .TREG        0.0000000000
oilseeds    .USA         .rdm         10.1846620000
oilseeds    .USA         .UE          0.0000000000
oilseeds    .USA         .USA         0.0000000000
oilseeds    .USA         .TREG        0.0000000000
oilseeds    .TREG        .rdm         0.0000000000
oilseeds    .TREG        .UE          0.0000000000
oilseeds    .TREG        .USA         0.0000000000
oilseeds    .TREG        .TREG        0.0000000000
sugar       .rdm         .rdm         0.0113678000
sugar       .rdm         .UE          0.0000000000
sugar       .rdm         .USA         0.0000000000
sugar       .rdm         .TREG        0.0000000000
sugar       .UE          .rdm         0.0007362400
sugar       .UE          .UE          0.0000000000
sugar       .UE          .USA         0.0000000000
sugar       .UE          .TREG        0.0000000000
sugar       .USA         .rdm         0.0058169400
sugar       .USA         .UE          0.0000000000
sugar       .USA         .USA         0.0000000000
sugar       .USA         .TREG        0.0000000000
sugar       .TREG        .rdm         0.0000000000
sugar       .TREG        .UE          0.0000000000
sugar       .TREG        .USA         0.0000000000
sugar       .TREG        .TREG        0.0000000000
lvstock     .rdm         .rdm         34.7344400000
lvstock     .rdm         .UE          0.0000000000
lvstock     .rdm         .USA         0.0000000000
lvstock     .rdm         .TREG        0.0000000000
lvstock     .UE          .rdm         -1.9893800000
lvstock     .UE          .UE          0.0000000000
lvstock     .UE          .USA         0.0000000000
lvstock     .UE          .TREG        0.0000000000
lvstock     .USA         .rdm         2.7962700000
lvstock     .USA         .UE          0.0000000000
lvstock     .USA         .USA         0.0000000000
lvstock     .USA         .TREG        0.0000000000
lvstock     .TREG        .rdm         0.0000000000
lvstock     .TREG        .UE          0.0000000000
lvstock     .TREG        .USA         0.0000000000
lvstock     .TREG        .TREG        0.0000000000
milk        .rdm         .rdm         0.3238296000
milk        .rdm         .UE          0.0000000000
milk        .rdm         .USA         0.0000000000
milk        .rdm         .TREG        0.0000000000
milk        .UE          .rdm         0.3574829000
milk        .UE          .UE          0.0000000000
milk        .UE          .USA         0.0000000000
milk        .UE          .TREG        0.0000000000
milk        .USA         .rdm         0.0508346000
milk        .USA         .UE          0.0000000000
milk        .USA         .USA         0.0000000000
milk        .USA         .TREG        0.0000000000
milk        .TREG        .rdm         0.0000000000
milk        .TREG        .UE          0.0000000000
milk        .TREG        .USA         0.0000000000
milk        .TREG        .TREG        0.0000000000
forest      .rdm         .rdm         42.3833000000
forest      .rdm         .UE          0.0000000000
forest      .rdm         .USA         0.0000000000
forest      .rdm         .TREG        0.0000000000
forest      .UE          .rdm         27.9137000000
forest      .UE          .UE          0.0000000000
forest      .UE          .USA         0.0000000000
forest      .UE          .TREG        0.0000000000
forest      .USA         .rdm         0.7041020000
forest      .USA         .UE          0.0000000000
forest      .USA         .USA         0.0000000000
forest      .USA         .TREG        0.0000000000
forest      .TREG        .rdm         0.0000000000
forest      .TREG        .UE          0.0000000000
forest      .TREG        .USA         0.0000000000
forest      .TREG        .TREG        0.0000000000
ressource   .rdm         .rdm         870.0000000000
ressource   .rdm         .UE          0.0000000000
ressource   .rdm         .USA         0.0000000000
ressource   .rdm         .TREG        0.0000000000
ressource   .UE          .rdm         382.0547000000
ressource   .UE          .UE          0.0000000000
ressource   .UE          .USA         0.0000000000
ressource   .UE          .TREG        0.0000000000
ressource   .USA         .rdm         -563.6016000000
ressource   .USA         .UE          0.0000000000
ressource   .USA         .USA         0.0000000000
ressource   .USA         .TREG        0.0000000000
ressource   .TREG        .rdm         0.0000000000
ressource   .TREG        .UE          0.0000000000
ressource   .TREG        .USA         0.0000000000
ressource   .TREG        .TREG        0.0000000000
foodind1    .rdm         .rdm         12.5157000000
foodind1    .rdm         .UE          -555.2822300000
foodind1    .rdm         .USA         -0.9150400000
foodind1    .rdm         .TREG        0.0000000000
foodind1    .UE          .rdm         -44.4060100000
foodind1    .UE          .UE          0.0000000000
foodind1    .UE          .USA         -0.0232540000
foodind1    .UE          .TREG        0.0000000000
foodind1    .USA         .rdm         10.9065000000
foodind1    .USA         .UE          -23.0589600000
foodind1    .USA         .USA         -0.0000063367
foodind1    .USA         .TREG        0.0000000000
foodind1    .TREG        .rdm         0.0000000000
foodind1    .TREG        .UE          0.0000000000
foodind1    .TREG        .USA         0.0000000000
foodind1    .TREG        .TREG        0.0000000000
foodind2    .rdm         .rdm         -195.3227500000
foodind2    .rdm         .UE          -1214.3598600000
foodind2    .rdm         .USA         -124.9508660000
foodind2    .rdm         .TREG        0.0000000000
foodind2    .UE          .rdm         -308.8028600000
foodind2    .UE          .UE          0.0000000000
foodind2    .UE          .USA         -7.4641533000
foodind2    .UE          .TREG        0.0000000000
foodind2    .USA         .rdm         -55.4703070000
foodind2    .USA         .UE          -142.1904910000
foodind2    .USA         .USA         -0.0045331363
foodind2    .USA         .TREG        0.0000000000
foodind2    .TREG        .rdm         0.0000000000
foodind2    .TREG        .UE          0.0000000000
foodind2    .TREG        .USA         0.0000000000
foodind2    .TREG        .TREG        0.0000000000
foodind3    .rdm         .rdm         251.4340800000
foodind3    .rdm         .UE          -898.3601100000
foodind3    .rdm         .USA         0.0000000000
foodind3    .rdm         .TREG        0.0000000000
foodind3    .UE          .rdm         13.0109900000
foodind3    .UE          .UE          0.0000000000
foodind3    .UE          .USA         0.0000000000
foodind3    .UE          .TREG        0.0000000000
foodind3    .USA         .rdm         38.4932800000
foodind3    .USA         .UE          -5.2616730200
foodind3    .USA         .USA         0.0000000000
foodind3    .USA         .TREG        0.0000000000
foodind3    .TREG        .rdm         0.0000000000
foodind3    .TREG        .UE          0.0000000000
foodind3    .TREG        .USA         0.0000000000
foodind3    .TREG        .TREG        0.0000000000
foodind4    .rdm         .rdm         682.7383000000
foodind4    .rdm         .UE          -658.6133000000
foodind4    .rdm         .USA         0.0000000000
foodind4    .rdm         .TREG        0.0000000000
foodind4    .UE          .rdm         214.4492000000
foodind4    .UE          .UE          0.0000000000
foodind4    .UE          .USA         0.0000000000
foodind4    .UE          .TREG        0.0000000000
foodind4    .USA         .rdm         119.8330000000
foodind4    .USA         .UE          -86.9492200000
foodind4    .USA         .USA         0.0000000000
foodind4    .USA         .TREG        0.0000000000
foodind4    .TREG        .rdm         0.0000000000
foodind4    .TREG        .UE          0.0000000000
foodind4    .TREG        .USA         0.0000000000
foodind4    .TREG        .TREG        0.0000000000
wood        .rdm         .rdm         62.8828000000
wood        .rdm         .UE          0.0000000000
wood        .rdm         .USA         0.0000000000
wood        .rdm         .TREG        0.0000000000
wood        .UE          .rdm         36.5830000000
wood        .UE          .UE          0.0000000000
wood        .UE          .USA         0.0000000000
wood        .UE          .TREG        0.0000000000
wood        .USA         .rdm         8.9238000000
wood        .USA         .UE          0.0000000000
wood        .USA         .USA         0.0000000000
wood        .USA         .TREG        0.0000000000
wood        .TREG        .rdm         0.0000000000
wood        .TREG        .UE          0.0000000000
wood        .TREG        .USA         0.0000000000
wood        .TREG        .TREG        0.0000000000
manufac     .rdm         .rdm         6795.3130000000
manufac     .rdm         .UE          0.0000000000
manufac     .rdm         .USA         0.0000000000
manufac     .rdm         .TREG        0.0000000000
manufac     .UE          .rdm         4503.3130000000
manufac     .UE          .UE          0.0000000000
manufac     .UE          .USA         0.0000000000
manufac     .UE          .TREG        0.0000000000
manufac     .USA         .rdm         6488.6880000000
manufac     .USA         .UE          0.0310000000
manufac     .USA         .USA         0.0000133600
manufac     .USA         .TREG        0.0000000000
manufac     .TREG        .rdm         0.0000000000
manufac     .TREG        .UE          0.0000000000
manufac     .TREG        .USA         0.0000000000
manufac     .TREG        .TREG        0.0000000000
service     .rdm         .rdm         842.5000000000
service     .rdm         .UE          0.0470000000
service     .rdm         .USA         0.0000000000
service     .rdm         .TREG        0.0000000000
service     .UE          .rdm         746.8750000000
service     .UE          .UE          0.0000000000
service     .UE          .USA         0.0000000000
service     .UE          .TREG        0.0000000000
service     .USA         .rdm         585.7265000000
service     .USA         .UE          0.0156000000
service     .USA         .USA         0.0000000000
service     .USA         .TREG        0.0000000000
service     .TREG        .rdm         0.0000000000
service     .TREG        .UE          0.0000000000
service     .TREG        .USA         0.0000000000
service     .TREG        .TREG        0.0000000000
o-cereal    .rdm         .rdm         14.3173900000
o-cereal    .rdm         .UE          -266.1425810000
o-cereal    .rdm         .USA         -1.3740300000
o-cereal    .rdm         .TREG        0.0000000000
o-cereal    .UE          .rdm         0.4575190000
o-cereal    .UE          .UE          0.0000000000
o-cereal    .UE          .USA         -0.0735480000
o-cereal    .UE          .TREG        0.0000000000
o-cereal    .USA         .rdm         1.3939210000
o-cereal    .USA         .UE          -16.1797905000
o-cereal    .USA         .USA         -0.0000000415
o-cereal    .USA         .TREG        0.0000000000
o-cereal    .TREG        .rdm         0.0000000000
o-cereal    .TREG        .UE          0.0000000000
o-cereal    .TREG        .USA         0.0000000000
o-cereal    .TREG        .TREG        0.0000000000
o-culture   .rdm         .rdm         445.5977000000
o-culture   .rdm         .UE          -26.2260800000
o-culture   .rdm         .USA         0.0000000000
o-culture   .rdm         .TREG        0.0000000000
o-culture   .UE          .rdm         654.4863000000
o-culture   .UE          .UE          0.0000000000
o-culture   .UE          .USA         0.0000000000
o-culture   .UE          .TREG        0.0000000000
o-culture   .USA         .rdm         270.1611000000
o-culture   .USA         .UE          -3.3757330000
o-culture   .USA         .USA         0.0000000000
o-culture   .USA         .TREG        0.0000000000
o-culture   .TREG        .rdm         0.0000000000
o-culture   .TREG        .UE          0.0000000000
o-culture   .TREG        .USA         0.0000000000
o-culture   .TREG        .TREG        0.0000000000
o-animals   .rdm         .rdm         29.2563500000
o-animals   .rdm         .UE          0.0000000000
o-animals   .rdm         .USA         0.0000000000
o-animals   .rdm         .TREG        0.0000000000
o-animals   .UE          .rdm         23.7880800000
o-animals   .UE          .UE          0.0000000000
o-animals   .UE          .USA         0.0000000000
o-animals   .UE          .TREG        0.0000000000
o-animals   .USA         .rdm         11.6240200000
o-animals   .USA         .UE          0.0000000000
o-animals   .USA         .USA         0.0000000000
o-animals   .USA         .TREG        0.0000000000
o-animals   .TREG        .rdm         0.0000000000
o-animals   .TREG        .UE          0.0000000000
o-animals   .TREG        .USA         0.0000000000
o-animals   .TREG        .TREG        0.0000000000
/;

$onlisting
Parameter TAXC(I,RRTOT) /
$offlisting
wheat       .rdm         -1740.0272990230
wheat       .UE          -594.5677758071
wheat       .USA         -813.6417186446
wheat       .TREG        0.0000000000
oilseeds    .rdm         -49.1866467730
oilseeds    .UE          -74.2306883883
oilseeds    .USA         -1029.4003334334
oilseeds    .TREG        0.0000000000
sugar       .rdm         -203.0429953228
sugar       .UE          3.6507777109
sugar       .USA         -23.4217218211
sugar       .TREG        0.0000000000
lvstock     .rdm         194.3479875428
lvstock     .UE          -35.0352465058
lvstock     .USA         -746.1268004963
lvstock     .TREG        0.0000000000
milk        .rdm         -978.3012447080
milk        .UE          -81.1293141544
milk        .USA         -164.0075392895
milk        .TREG        0.0000000000
forest      .rdm         1608.8817278506
forest      .UE          -248.5620006506
forest      .USA         -0.0005114440
forest      .TREG        0.0000000000
ressource   .rdm         61552.4706006479
ressource   .UE          53244.5369875505
ressource   .USA         -51.2946431457
ressource   .TREG        0.0000000000
foodind1    .rdm         8375.5512812380
foodind1    .UE          6841.5152556702
foodind1    .USA         -9.2890685211
foodind1    .TREG        0.0000000000
foodind2    .rdm         2626.4537507658
foodind2    .UE          3870.4648118498
foodind2    .USA         -132.7551989816
foodind2    .TREG        0.0000000000
foodind3    .rdm         2387.3320137570
foodind3    .UE          -376.2706175833
foodind3    .USA         -4.2828206441
foodind3    .TREG        0.0000000000
foodind4    .rdm         127943.2476987198
foodind4    .UE          31351.3218616700
foodind4    .USA         -449.6205649293
foodind4    .TREG        0.0000000000
wood        .rdm         7729.3626816713
wood        .UE          5728.9206298790
wood        .USA         -1.7759474917
wood        .TREG        0.0000000000
manufac     .rdm         595662.0130001509
manufac     .UE          417925.9908982631
manufac     .USA         -867.3961184438
manufac     .TREG        0.0000000000
service     .rdm         467632.1704746120
service     .UE          318273.7458560894
service     .USA         -1312.0613596847
service     .TREG        0.0000000000
o-cereal    .rdm         -883.9767941570
o-cereal    .UE          -764.8277177451
o-cereal    .USA         -3565.3528721604
o-cereal    .TREG        0.0000000000
o-culture   .rdm         6216.4431896651
o-culture   .UE          4227.5548081687
o-culture   .USA         -23.5126883591
o-culture   .TREG        0.0000000000
o-animals   .rdm         4080.4392526330
o-animals   .UE          -705.1516403720
o-animals   .USA         -174.8432423996
o-animals   .TREG        0.0000000000
/;

$onlisting
Parameter PRETINC(H,F,RRTOT) /
$offlisting
rich        .Land        .rdm         208685.4723540000
rich        .Land        .UE          17426.1902571000
rich        .Land        .USA         24693.0607710000
rich        .Land        .TREG        0.0000000000
rich        .Capital     .rdm         4521563.8421670010
rich        .Capital     .UE          2812529.2933125000
rich        .Capital     .USA         2676915.3538035000
rich        .Capital     .TREG        0.0000000000
rich        .labunsk     .rdm         0.0000000000
rich        .labunsk     .UE          0.0000000000
rich        .labunsk     .USA         0.0000000000
rich        .labunsk     .TREG        0.0000000000
rich        .labskil     .rdm         1494609.3722167500
rich        .labskil     .UE          1173197.3283607500
rich        .labskil     .USA         1526774.5210925250
rich        .labskil     .TREG        0.0000000000
rich        .nat-ress    .rdm         164426.1284500000
rich        .nat-ress    .UE          19894.7757200000
rich        .nat-ress    .USA         24502.7968680000
rich        .nat-ress    .TREG        0.0000000000
poor        .Land        .rdm         23187.2747060000
poor        .Land        .UE          1936.2433619000
poor        .Land        .USA         2743.6734190000
poor        .Land        .TREG        0.0000000000
poor        .Capital     .rdm         502395.9824630000
poor        .Capital     .UE          312503.2548125000
poor        .Capital     .USA         297435.0393115000
poor        .Capital     .TREG        0.0000000000
poor        .labunsk     .rdm         4140357.1705500000
poor        .labunsk     .UE          2351885.9049900000
poor        .labunsk     .USA         2867482.9471580000
poor        .labunsk     .TREG        0.0000000000
poor        .labskil     .rdm         498203.1240722500
poor        .labskil     .UE          391065.7761202499
poor        .labskil     .USA         508924.8403641750
poor        .labskil     .TREG        0.0000000000
poor        .nat-ress    .rdm         0.0000000000
poor        .nat-ress    .UE          0.0000000000
poor        .nat-ress    .USA         0.0000000000
poor        .nat-ress    .TREG        0.0000000000
/;

$onlisting
Parameter INC(H,F,RRTOT) /
$offlisting
rich        .Land        .rdm         206096.2712511796
rich        .Land        .UE          15920.1971850700
rich        .Land        .USA         20998.4034800434
rich        .Land        .TREG        0.0000000000
rich        .Capital     .rdm         4465463.9232097660
rich        .Capital     .UE          2569467.0078606160
rich        .Capital     .USA         2276386.4391855510
rich        .Capital     .TREG        0.0000000000
rich        .labunsk     .rdm         0.0000000000
rich        .labunsk     .UE          0.0000000000
rich        .labunsk     .USA         0.0000000000
rich        .labunsk     .TREG        0.0000000000
rich        .labskil     .rdm         1476065.4640511410
rich        .labskil     .UE          1071808.1536433710
rich        .labskil     .USA         1298333.4757189190
rich        .labskil     .TREG        0.0000000000
rich        .nat-ress    .rdm         162386.0616053226
rich        .nat-ress    .UE          18175.4444168367
rich        .nat-ress    .USA         20836.6074904764
rich        .nat-ress    .TREG        0.0000000000
poor        .Land        .rdm         22899.5856945755
poor        .Land        .UE          1768.9107983411
poor        .Land        .USA         2333.1559422270
poor        .Land        .TREG        0.0000000000
poor        .Capital     .rdm         496162.6581344184
poor        .Capital     .UE          285496.3342067351
poor        .Capital     .USA         252931.8265761723
poor        .Capital     .TREG        0.0000000000
poor        .labunsk     .rdm         4088986.9566528230
poor        .labunsk     .UE          2148632.9950387340
poor        .labunsk     .USA         2438440.6799533950
poor        .labunsk     .TREG        0.0000000000
poor        .labskil     .rdm         492021.8213503803
poor        .labskil     .UE          357269.3845477902
poor        .labskil     .USA         432777.8252396397
poor        .labskil     .TREG        0.0000000000
poor        .nat-ress    .rdm         0.0000000000
poor        .nat-ress    .UE          0.0000000000
poor        .nat-ress    .USA         0.0000000000
poor        .nat-ress    .TREG        0.0000000000
/;

$onlisting
Parameter TAXY(F,RRTOT) /
$offlisting
Land        .rdm         2876.8901142449
Land        .UE          1673.3256355889
Land        .USA         4105.1747677295
Land        .TREG        0.0000000000
Capital     .rdm         62333.2432858167
Capital     .UE          270069.2060576492
Capital     .USA         445032.1273532768
Capital     .TREG        0.0000000000
labunsk     .rdm         51370.2138971774
labunsk     .UE          203252.9099512657
labunsk     .USA         429042.2672046053
labunsk     .TREG        0.0000000000
labskil     .rdm         24725.2108874788
labskil     .UE          135185.5662898392
labskil     .USA         304588.0604981415
labskil     .TREG        0.0000000000
nat-ress    .rdm         2040.0668446774
nat-ress    .UE          1719.3313031633
nat-ress    .USA         3666.1893775236
nat-ress    .TREG        0.0000000000
/;



$onlisting
Parameter DEPhh(H,RRTOT) /
$offlisting
rich        .rdm         892453.0940551279
rich        .UE          537574.1910566567
rich        .USA         389808.2834257254
rich        .TREG        0.0000000000
poor        .rdm         721325.7859448718
poor        .UE          408539.6839433432
poor        .USA         336986.2165742747
poor        .TREG        0.0000000000
/;

$ontext
$onlisting
Parameter INVP(INSTI,H,RRTOT) /
$offlisting
invest      .rich        .rdm         966057.2573364294
invest      .rich        .UE          307627.2858701742
invest      .rich        .USA         360191.2319747392
invest      .rich        .TREG        0.0000000000
invest      .poor        .rdm         780816.3981477578
invest      .poor        .UE          233787.1799513229
invest      .poor        .USA         311382.5069074554
invest      .poor        .TREG        0.0000000000
/;
$offtext
$onlisting
Parameter INVW_MM(RRTOT) /
$offlisting
rdm         0.0000000000
UE          0.0000000000
USA         0.0000000000
TREG        0.0000000000
/;

$onlisting
Parameter SAVP(H,RRTOT) /
$offlisting
rich        .rdm         997952.0396155755
rich        .UE          360333.3812048489
rich        .USA         279507.1445518090
rich        .TREG        0.0000000000
poor        .rdm         806595.3763913188
poor        .UE          273842.1749420447
poor        .USA         241631.7434822806
poor        .TREG        0.0000000000
/;



$onlisting
Parameter BALDEF(RRTOT,RRTOT2) /
$offlisting
rdm         .rdm         0.0000000000
rdm         .UE          -67522.8247776400
rdm         .USA         147940.2666176712
rdm         .TREG        -22743.6813173224
UE          .rdm         67522.8247776400
UE          .UE          0.0000000000
UE          .USA         -11521.5844743319
UE          .TREG        36759.8500220888
USA         .rdm         -147940.2666176712
USA         .UE          11521.5844743319
USA         .USA         0.0000000000
USA         .TREG        -14016.1687047664
TREG        .rdm         22743.6813173224
TREG        .UE          -36759.8500220888
TREG        .USA         14016.1687047664
TREG        .TREG        0.0000000000
/;

$onlisting
Parameter CPB(RRTOT) /
$offlisting
rdm         40344472.0000000000
UE          23652846.0000000000
USA         18169864.0000000000
TREG        0.0000000000
/;

$onlisting
Parameter CGB(rrtot) /
$offlisting
rdm         0.0000000000
UE          0.0000000000
USA         0.0000000000
TREG        0.0000000000
/;

$onlisting
Parameter WWB(RRTOT,RRTOT2) /
$offlisting
rdm         .rdm         0.0000000000
rdm         .UE          0.0000000000
rdm         .USA         0.0000000000
rdm         .TREG        0.0000000000
UE          .rdm         0.0000000000
UE          .UE          0.0000000000
UE          .USA         0.0000000000
UE          .TREG        0.0000000000
USA         .rdm         0.0000000000
USA         .UE          0.0000000000
USA         .USA         0.0000000000
USA         .TREG        0.0000000000
TREG        .rdm         0.0000000000
TREG        .UE          0.0000000000
TREG        .USA         0.0000000000
TREG        .TREG        0.0000000000
/;



$onlisting
Parameter TRNGH(H,RRTOT) /
$offlisting
rich        .rdm         0.0000000000
rich        .UE          0.0000000000
rich        .USA         0.0000000000
rich        .TREG        0.0000000000
poor        .rdm         0.0000000000
poor        .UE          0.0000000000
poor        .USA         0.0000000000
poor        .TREG        0.0000000000
/;


$onlisting
Parameter TRNSPS(I,RRTOT2,RRTOT) /
$offlisting
wheat       .rdm         .rdm         399.4575200000
wheat       .rdm         .UE          24.2160040000
wheat       .rdm         .USA         16.0793460000
wheat       .rdm         .TREG        0.0000000000
wheat       .UE          .rdm         70.1525900000
wheat       .UE          .UE          136.4531200000
wheat       .UE          .USA         0.0209945150
wheat       .UE          .TREG        0.0000000000
wheat       .USA         .rdm         226.4414100000
wheat       .USA         .UE          10.5208440000
wheat       .USA         .USA         0.0000000000
wheat       .USA         .TREG        0.0000000000
wheat       .TREG        .rdm         0.0000000000
wheat       .TREG        .UE          0.0000000000
wheat       .TREG        .USA         0.0000000000
wheat       .TREG        .TREG        0.0000000000
oilseeds    .rdm         .rdm         341.3305600000
oilseeds    .rdm         .UE          268.4448200000
oilseeds    .rdm         .USA         21.4990850000
oilseeds    .rdm         .TREG        0.0000000000
oilseeds    .UE          .rdm         22.1061550000
oilseeds    .UE          .UE          37.6410000000
oilseeds    .UE          .USA         0.4118413900
oilseeds    .UE          .TREG        0.0000000000
oilseeds    .USA         .rdm         476.7241200000
oilseeds    .USA         .UE          230.6159700000
oilseeds    .USA         .USA         0.0000000000
oilseeds    .USA         .TREG        0.0000000000
oilseeds    .TREG        .rdm         0.0000000000
oilseeds    .TREG        .UE          0.0000000000
oilseeds    .TREG        .USA         0.0000000000
oilseeds    .TREG        .TREG        0.0000000000
sugar       .rdm         .rdm         0.9779492000
sugar       .rdm         .UE          0.0153188700
sugar       .rdm         .USA         0.3009953500
sugar       .rdm         .TREG        0.0000000000
sugar       .UE          .rdm         0.0629999700
sugar       .UE          .UE          1.1025143000
sugar       .UE          .USA         0.0000000000
sugar       .UE          .TREG        0.0000000000
sugar       .USA         .rdm         0.0199947660
sugar       .USA         .UE          0.0000000000
sugar       .USA         .USA         0.0000000000
sugar       .USA         .TREG        0.0000000000
sugar       .TREG        .rdm         0.0000000000
sugar       .TREG        .UE          0.0000000000
sugar       .TREG        .USA         0.0000000000
sugar       .TREG        .TREG        0.0000000000
lvstock     .rdm         .rdm         52.1301300000
lvstock     .rdm         .UE          28.2027900000
lvstock     .rdm         .USA         19.1293900000
lvstock     .rdm         .TREG        0.0000000000
lvstock     .UE          .rdm         22.6934510000
lvstock     .UE          .UE          42.5046400000
lvstock     .UE          .USA         9.0697640000
lvstock     .UE          .TREG        0.0000000000
lvstock     .USA         .rdm         13.8237300000
lvstock     .USA         .UE          8.1366730000
lvstock     .USA         .USA         0.0000000000
lvstock     .USA         .TREG        0.0000000000
lvstock     .TREG        .rdm         0.0000000000
lvstock     .TREG        .UE          0.0000000000
lvstock     .TREG        .USA         0.0000000000
lvstock     .TREG        .TREG        0.0000000000
milk        .rdm         .rdm         0.0000000000
milk        .rdm         .UE          0.0000000000
milk        .rdm         .USA         0.0000000000
milk        .rdm         .TREG        0.0000000000
milk        .UE          .rdm         0.0000000000
milk        .UE          .UE          0.0000000000
milk        .UE          .USA         0.0000000000
milk        .UE          .TREG        0.0000000000
milk        .USA         .rdm         0.0000000000
milk        .USA         .UE          0.0000000000
milk        .USA         .USA         0.0000000000
milk        .USA         .TREG        0.0000000000
milk        .TREG        .rdm         0.0000000000
milk        .TREG        .UE          0.0000000000
milk        .TREG        .USA         0.0000000000
milk        .TREG        .TREG        0.0000000000
forest      .rdm         .rdm         694.0063500000
forest      .rdm         .UE          228.6143800000
forest      .rdm         .USA         18.3883660000
forest      .rdm         .TREG        0.0000000000
forest      .UE          .rdm         41.9726560000
forest      .UE          .UE          65.8256900000
forest      .UE          .USA         3.1740875000
forest      .UE          .TREG        0.0000000000
forest      .USA         .rdm         333.9687500000
forest      .USA         .UE          23.2727670000
forest      .USA         .USA         0.0000000000
forest      .USA         .TREG        0.0000000000
forest      .TREG        .rdm         0.0000000000
forest      .TREG        .UE          0.0000000000
forest      .TREG        .USA         0.0000000000
forest      .TREG        .TREG        0.0000000000
ressource   .rdm         .rdm         14047.2810000000
ressource   .rdm         .UE          7000.7031000000
ressource   .rdm         .USA         4014.1250000000
ressource   .rdm         .TREG        0.0000000000
ressource   .UE          .rdm         390.4819300000
ressource   .UE          .UE          1080.9296000000
ressource   .UE          .USA         145.4846200000
ressource   .UE          .TREG        0.0000000000
ressource   .USA         .rdm         713.3496100000
ressource   .USA         .UE          399.5305200000
ressource   .USA         .USA         0.0000000000
ressource   .USA         .TREG        0.0000000000
ressource   .TREG        .rdm         0.0000000000
ressource   .TREG        .UE          0.0000000000
ressource   .TREG        .USA         0.0000000000
ressource   .TREG        .TREG        0.0000000000
foodind1    .rdm         .rdm         692.2705000000
foodind1    .rdm         .UE          292.8933100000
foodind1    .rdm         .USA         158.9533700000
foodind1    .rdm         .TREG        0.0000000000
foodind1    .UE          .rdm         350.0449200000
foodind1    .UE          .UE          296.4004000000
foodind1    .UE          .USA         12.1574100000
foodind1    .UE          .TREG        0.0000000000
foodind1    .USA         .rdm         590.1948300000
foodind1    .USA         .UE          17.0858150000
foodind1    .USA         .USA         0.0000000000
foodind1    .USA         .TREG        0.0000000000
foodind1    .TREG        .rdm         0.0000000000
foodind1    .TREG        .UE          0.0000000000
foodind1    .TREG        .USA         0.0000000000
foodind1    .TREG        .TREG        0.0000000000
foodind2    .rdm         .rdm         507.0415000000
foodind2    .rdm         .UE          52.2122800000
foodind2    .rdm         .USA         24.4582830000
foodind2    .rdm         .TREG        0.0000000000
foodind2    .UE          .rdm         499.8383800000
foodind2    .UE          .UE          446.0830000000
foodind2    .UE          .USA         26.5128170000
foodind2    .UE          .TREG        0.0000000000
foodind2    .USA         .rdm         302.5561520000
foodind2    .USA         .UE          6.7677078000
foodind2    .USA         .USA         0.0000000000
foodind2    .USA         .TREG        0.0000000000
foodind2    .TREG        .rdm         0.0000000000
foodind2    .TREG        .UE          0.0000000000
foodind2    .TREG        .USA         0.0000000000
foodind2    .TREG        .TREG        0.0000000000
foodind3    .rdm         .rdm         448.0898500000
foodind3    .rdm         .UE          140.0947300000
foodind3    .rdm         .USA         97.4036900000
foodind3    .rdm         .TREG        0.0000000000
foodind3    .UE          .rdm         124.0546900000
foodind3    .UE          .UE          95.7202100000
foodind3    .UE          .USA         0.9257564200
foodind3    .UE          .TREG        0.0000000000
foodind3    .USA         .rdm         7.2065201000
foodind3    .USA         .UE          1.7637444000
foodind3    .USA         .USA         0.0000000000
foodind3    .USA         .TREG        0.0000000000
foodind3    .TREG        .rdm         0.0000000000
foodind3    .TREG        .UE          0.0000000000
foodind3    .TREG        .USA         0.0000000000
foodind3    .TREG        .TREG        0.0000000000
foodind4    .rdm         .rdm         4160.3945000000
foodind4    .rdm         .UE          1434.4161000000
foodind4    .rdm         .USA         760.4414000000
foodind4    .rdm         .TREG        0.0000000000
foodind4    .UE          .rdm         1773.9688000000
foodind4    .UE          .UE          1690.0000000000
foodind4    .UE          .USA         421.6074200000
foodind4    .UE          .TREG        0.0000000000
foodind4    .USA         .rdm         1130.3614000000
foodind4    .USA         .UE          307.2475600000
foodind4    .USA         .USA         0.0000000000
foodind4    .USA         .TREG        0.0000000000
foodind4    .TREG        .rdm         0.0000000000
foodind4    .TREG        .UE          0.0000000000
foodind4    .TREG        .USA         0.0000000000
foodind4    .TREG        .TREG        0.0000000000
wood        .rdm         .rdm         2638.9590000000
wood        .rdm         .UE          1273.0430000000
wood        .rdm         .USA         1162.6758000000
wood        .rdm         .TREG        0.0000000000
wood        .UE          .rdm         815.3584000000
wood        .UE          .UE          629.7930000000
wood        .UE          .USA         183.4221100000
wood        .UE          .TREG        0.0000000000
wood        .USA         .rdm         675.7417000000
wood        .USA         .UE          192.8150600000
wood        .USA         .USA         0.0000000000
wood        .USA         .TREG        0.0000000000
wood        .TREG        .rdm         0.0000000000
wood        .TREG        .UE          0.0000000000
wood        .TREG        .USA         0.0000000000
wood        .TREG        .TREG        0.0000000000
manufac     .rdm         .rdm         49166.8770000000
manufac     .rdm         .UE          18300.5000000000
manufac     .rdm         .USA         20974.1250000000
manufac     .rdm         .TREG        0.0000000000
manufac     .UE          .rdm         19057.2500000000
manufac     .UE          .UE          15463.6920000000
manufac     .UE          .USA         4315.2190000000
manufac     .UE          .TREG        0.0000000000
manufac     .USA         .rdm         11818.6250000000
manufac     .USA         .UE          3410.1870000000
manufac     .USA         .USA         0.0000000000
manufac     .USA         .TREG        0.0000000000
manufac     .TREG        .rdm         0.0000000000
manufac     .TREG        .UE          0.0000000000
manufac     .TREG        .USA         0.0000000000
manufac     .TREG        .TREG        0.0000000000
service     .rdm         .rdm         0.0000000000
service     .rdm         .UE          0.0000000000
service     .rdm         .USA         0.0000000000
service     .rdm         .TREG        0.0000000000
service     .UE          .rdm         0.0000000000
service     .UE          .UE          0.0000000000
service     .UE          .USA         0.0000000000
service     .UE          .TREG        0.0000000000
service     .USA         .rdm         0.0000000000
service     .USA         .UE          0.0000000000
service     .USA         .USA         0.0000000000
service     .USA         .TREG        0.0000000000
service     .TREG        .rdm         0.0000000000
service     .TREG        .UE          0.0000000000
service     .TREG        .USA         0.0000000000
service     .TREG        .TREG        0.0000000000
o-cereal    .rdm         .rdm         664.4921900000
o-cereal    .rdm         .UE          53.5543830000
o-cereal    .rdm         .USA         40.3652340000
o-cereal    .rdm         .TREG        0.0000000000
o-cereal    .UE          .rdm         124.6403800000
o-cereal    .UE          .UE          134.1618600000
o-cereal    .UE          .USA         9.5288582000
o-cereal    .UE          .TREG        0.0000000000
o-cereal    .USA         .rdm         1080.3593800000
o-cereal    .USA         .UE          66.5757450000
o-cereal    .USA         .USA         0.0000000000
o-cereal    .USA         .TREG        0.0000000000
o-cereal    .TREG        .rdm         0.0000000000
o-cereal    .TREG        .UE          0.0000000000
o-cereal    .TREG        .USA         0.0000000000
o-cereal    .TREG        .TREG        0.0000000000
o-culture   .rdm         .rdm         2468.8242000000
o-culture   .rdm         .UE          2228.6953000000
o-culture   .rdm         .USA         1090.4951000000
o-culture   .rdm         .TREG        0.0000000000
o-culture   .UE          .rdm         704.7329100000
o-culture   .UE          .UE          1283.6446000000
o-culture   .UE          .USA         146.3771980000
o-culture   .UE          .TREG        0.0000000000
o-culture   .USA         .rdm         811.7148400000
o-culture   .USA         .UE          169.4802200000
o-culture   .USA         .USA         0.0000000000
o-culture   .USA         .TREG        0.0000000000
o-culture   .TREG        .rdm         0.0000000000
o-culture   .TREG        .UE          0.0000000000
o-culture   .TREG        .USA         0.0000000000
o-culture   .TREG        .TREG        0.0000000000
o-animals   .rdm         .rdm         751.6806600000
o-animals   .rdm         .UE          251.1821300000
o-animals   .rdm         .USA         169.0315000000
o-animals   .rdm         .TREG        0.0000000000
o-animals   .UE          .rdm         132.1604000000
o-animals   .UE          .UE          167.2500000000
o-animals   .UE          .USA         8.4013980000
o-animals   .UE          .TREG        0.0000000000
o-animals   .USA         .rdm         159.9790000000
o-animals   .USA         .UE          25.9462280000
o-animals   .USA         .USA         0.0000000000
o-animals   .USA         .TREG        0.0000000000
o-animals   .TREG        .rdm         0.0000000000
o-animals   .TREG        .UE          0.0000000000
o-animals   .TREG        .USA         0.0000000000
o-animals   .TREG        .TREG        0.0000000000
/;

$onlisting
Parameter TARIFFS(I,RRTOT2,RRTOT) /
$offlisting
wheat       .rdm         .rdm         3448.1152300000
wheat       .rdm         .UE          296.1057740000
wheat       .rdm         .USA         10.0707731000
wheat       .rdm         .TREG        0.0000000000
wheat       .UE          .rdm         477.3773190000
wheat       .UE          .UE          0.0000000000
wheat       .UE          .USA         0.0104762735
wheat       .UE          .TREG        0.0000000000
wheat       .USA         .rdm         2621.4545900000
wheat       .USA         .UE          116.5739970000
wheat       .USA         .USA         0.0000000010
wheat       .USA         .TREG        0.0000000000
wheat       .TREG        .rdm         0.0000000000
wheat       .TREG        .UE          0.0000000000
wheat       .TREG        .USA         0.0000000000
wheat       .TREG        .TREG        0.0000000000
oilseeds    .rdm         .rdm         1836.1064500000
oilseeds    .rdm         .UE          0.0000000000
oilseeds    .rdm         .USA         72.2061691000
oilseeds    .rdm         .TREG        0.0000000000
oilseeds    .UE          .rdm         56.6793785000
oilseeds    .UE          .UE          0.0000000000
oilseeds    .UE          .USA         0.7193853860
oilseeds    .UE          .TREG        0.0000000000
oilseeds    .USA         .rdm         2793.3364300000
oilseeds    .USA         .UE          0.0000000000
oilseeds    .USA         .USA         0.0000048693
oilseeds    .USA         .TREG        0.0000000000
oilseeds    .TREG        .rdm         0.0000000000
oilseeds    .TREG        .UE          0.0000000000
oilseeds    .TREG        .USA         0.0000000000
oilseeds    .TREG        .TREG        0.0000000000
sugar       .rdm         .rdm         1.8382334700
sugar       .rdm         .UE          22.8134212000
sugar       .rdm         .USA         0.0456284881
sugar       .rdm         .TREG        0.0000000000
sugar       .UE          .rdm         1.6163963100
sugar       .UE          .UE          0.0000000000
sugar       .UE          .USA         0.0020336770
sugar       .UE          .TREG        0.0000000000
sugar       .USA         .rdm         0.0347072072
sugar       .USA         .UE          0.0000948642
sugar       .USA         .USA         0.0000000002
sugar       .USA         .TREG        0.0000000000
sugar       .TREG        .rdm         0.0000000000
sugar       .TREG        .UE          0.0000000000
sugar       .TREG        .USA         0.0000000000
sugar       .TREG        .TREG        0.0000000000
lvstock     .rdm         .rdm         300.8482060000
lvstock     .rdm         .UE          171.3565060000
lvstock     .rdm         .USA         13.4029884000
lvstock     .rdm         .TREG        0.0000000000
lvstock     .UE          .rdm         299.8950810000
lvstock     .UE          .UE          0.0000000000
lvstock     .UE          .USA         1.6028032300
lvstock     .UE          .TREG        0.0000000000
lvstock     .USA         .rdm         181.7796480000
lvstock     .USA         .UE          56.7077370000
lvstock     .USA         .USA         0.0000000082
lvstock     .USA         .TREG        0.0000000000
lvstock     .TREG        .rdm         0.0000000000
lvstock     .TREG        .UE          0.0000000000
lvstock     .TREG        .USA         0.0000000000
lvstock     .TREG        .TREG        0.0000000000
milk        .rdm         .rdm         9.9345912900
milk        .rdm         .UE          0.0000000000
milk        .rdm         .USA         0.0000000000
milk        .rdm         .TREG        0.0000000000
milk        .UE          .rdm         2.8047792900
milk        .UE          .UE          0.0000000000
milk        .UE          .USA         0.0000000000
milk        .UE          .TREG        0.0000000000
milk        .USA         .rdm         0.0245848615
milk        .USA         .UE          0.0000000000
milk        .USA         .USA         0.0000000000
milk        .USA         .TREG        0.0000000000
milk        .TREG        .rdm         0.0000000000
milk        .TREG        .UE          0.0000000000
milk        .TREG        .USA         0.0000000000
milk        .TREG        .TREG        0.0000000000
forest      .rdm         .rdm         82.2094955000
forest      .rdm         .UE          13.1115780000
forest      .rdm         .USA         1.3855605100
forest      .rdm         .TREG        0.0000000000
forest      .UE          .rdm         8.0507068600
forest      .UE          .UE          0.0000000000
forest      .UE          .USA         0.2314229010
forest      .UE          .TREG        0.0000000000
forest      .USA         .rdm         7.4523396500
forest      .USA         .UE          5.0797510100
forest      .USA         .USA         0.0000000000
forest      .USA         .TREG        0.0000000000
forest      .TREG        .rdm         0.0000000000
forest      .TREG        .UE          0.0000000000
forest      .TREG        .USA         0.0000000000
forest      .TREG        .TREG        0.0000000000
ressource   .rdm         .rdm         3123.4006300000
ressource   .rdm         .UE          0.9693897370
ressource   .rdm         .USA         169.0435940000
ressource   .rdm         .TREG        0.0000000000
ressource   .UE          .rdm         95.7240219000
ressource   .UE          .UE          0.0000000000
ressource   .UE          .USA         8.0568351700
ressource   .UE          .TREG        0.0000000000
ressource   .USA         .rdm         58.3374252000
ressource   .USA         .UE          0.0695232600
ressource   .USA         .USA         0.0000000000
ressource   .USA         .TREG        0.0000000000
ressource   .TREG        .rdm         0.0000000000
ressource   .TREG        .UE          0.0000000000
ressource   .TREG        .USA         0.0000000000
ressource   .TREG        .TREG        0.0000000000
foodind1    .rdm         .rdm         4704.9062500000
foodind1    .rdm         .UE          2456.5385700000
foodind1    .rdm         .USA         128.5751650000
foodind1    .rdm         .TREG        0.0000000000
foodind1    .UE          .rdm         3034.0913100000
foodind1    .UE          .UE          0.0000000000
foodind1    .UE          .USA         13.4863787000
foodind1    .UE          .TREG        0.0000000000
foodind1    .USA         .rdm         3052.0542000000
foodind1    .USA         .UE          169.8138580000
foodind1    .USA         .USA         0.0020040257
foodind1    .USA         .TREG        0.0000000000
foodind1    .TREG        .rdm         0.0000000000
foodind1    .TREG        .UE          0.0000000000
foodind1    .TREG        .USA         0.0000000000
foodind1    .TREG        .TREG        0.0000000000
foodind2    .rdm         .rdm         3495.0671400000
foodind2    .rdm         .UE          1052.3073700000
foodind2    .rdm         .USA         199.8898010000
foodind2    .rdm         .TREG        0.0000000000
foodind2    .UE          .rdm         3931.3217800000
foodind2    .UE          .UE          0.0000000000
foodind2    .UE          .USA         260.5729980000
foodind2    .UE          .TREG        0.0000000000
foodind2    .USA         .rdm         1052.3674300000
foodind2    .USA         .UE          41.1341782000
foodind2    .USA         .USA         0.0103608258
foodind2    .USA         .TREG        0.0000000000
foodind2    .TREG        .rdm         0.0000000000
foodind2    .TREG        .UE          0.0000000000
foodind2    .TREG        .USA         0.0000000000
foodind2    .TREG        .TREG        0.0000000000
foodind3    .rdm         .rdm         1480.3667000000
foodind3    .rdm         .UE          1118.4176000000
foodind3    .rdm         .USA         642.1972660000
foodind3    .rdm         .TREG        0.0000000000
foodind3    .UE          .rdm         358.5583500000
foodind3    .UE          .UE          0.0000000000
foodind3    .UE          .USA         5.6633682300
foodind3    .UE          .TREG        0.0000000000
foodind3    .USA         .rdm         12.4289465000
foodind3    .USA         .UE          10.3302402000
foodind3    .USA         .USA         0.0008858685
foodind3    .USA         .TREG        0.0000000000
foodind3    .TREG        .rdm         0.0000000000
foodind3    .TREG        .UE          0.0000000000
foodind3    .TREG        .USA         0.0000000000
foodind3    .TREG        .TREG        0.0000000000
foodind4    .rdm         .rdm         17448.5000000000
foodind4    .rdm         .UE          4999.3418000000
foodind4    .rdm         .USA         1573.4803500000
foodind4    .rdm         .TREG        0.0000000000
foodind4    .UE          .rdm         11958.1289000000
foodind4    .UE          .UE          0.0000000000
foodind4    .UE          .USA         381.6793210000
foodind4    .UE          .TREG        0.0000000000
foodind4    .USA         .rdm         6116.1010700000
foodind4    .USA         .UE          782.1157840000
foodind4    .USA         .USA         0.0146009419
foodind4    .USA         .TREG        0.0000000000
foodind4    .TREG        .rdm         0.0000000000
foodind4    .TREG        .UE          0.0000000000
foodind4    .TREG        .USA         0.0000000000
foodind4    .TREG        .TREG        0.0000000000
wood        .rdm         .rdm         1621.8142100000
wood        .rdm         .UE          393.7788390000
wood        .rdm         .USA         166.0500180000
wood        .rdm         .TREG        0.0000000000
wood        .UE          .rdm         1146.6886000000
wood        .UE          .UE          0.0000000000
wood        .UE          .USA         39.6448936000
wood        .UE          .TREG        0.0000000000
wood        .USA         .rdm         273.1736760000
wood        .USA         .UE          58.3018417000
wood        .USA         .USA         0.0000000000
wood        .USA         .TREG        0.0000000000
wood        .TREG        .rdm         0.0000000000
wood        .TREG        .UE          0.0000000000
wood        .TREG        .USA         0.0000000000
wood        .TREG        .TREG        0.0000000000
manufac     .rdm         .rdm         87095.4844000000
manufac     .rdm         .UE          20165.3711000000
manufac     .rdm         .USA         15548.1855000000
manufac     .rdm         .TREG        0.0000000000
manufac     .UE          .rdm         44997.3750000000
manufac     .UE          .UE          0.0000000000
manufac     .UE          .USA         4075.6989700000
manufac     .UE          .TREG        0.0000000000
manufac     .USA         .rdm         17108.8340000000
manufac     .USA         .UE          4453.4780300000
manufac     .USA         .USA         0.0000000000
manufac     .USA         .TREG        0.0000000000
manufac     .TREG        .rdm         0.0000000000
manufac     .TREG        .UE          0.0000000000
manufac     .TREG        .USA         0.0000000000
manufac     .TREG        .TREG        0.0000000000
service     .rdm         .rdm         706.4895630000
service     .rdm         .UE          0.0000000000
service     .rdm         .USA         0.0000000000
service     .rdm         .TREG        0.0000000000
service     .UE          .rdm         497.9642030000
service     .UE          .UE          0.0000000000
service     .UE          .USA         0.0000000000
service     .UE          .TREG        0.0000000000
service     .USA         .rdm         300.9554440000
service     .USA         .UE          0.0000000000
service     .USA         .USA         0.0000000000
service     .USA         .TREG        0.0000000000
service     .TREG        .rdm         0.0000000000
service     .TREG        .UE          0.0000000000
service     .TREG        .USA         0.0000000000
service     .TREG        .TREG        0.0000000000
o-cereal    .rdm         .rdm         3262.6872600000
o-cereal    .rdm         .UE          306.3927610000
o-cereal    .rdm         .USA         4.9018731100
o-cereal    .rdm         .TREG        0.0000000000
o-cereal    .UE          .rdm         313.5666500000
o-cereal    .UE          .UE          0.0000000000
o-cereal    .UE          .USA         0.3635621370
o-cereal    .UE          .TREG        0.0000000000
o-cereal    .USA         .rdm         3066.2636700000
o-cereal    .USA         .UE          199.3025970000
o-cereal    .USA         .USA         0.0000010985
o-cereal    .USA         .TREG        0.0000000000
o-cereal    .TREG        .rdm         0.0000000000
o-cereal    .TREG        .UE          0.0000000000
o-cereal    .TREG        .USA         0.0000000000
o-cereal    .TREG        .TREG        0.0000000000
o-culture   .rdm         .rdm         5794.7993200000
o-culture   .rdm         .UE          1595.1372100000
o-culture   .rdm         .USA         1654.9950000000
o-culture   .rdm         .TREG        0.0000000000
o-culture   .UE          .rdm         1719.7922400000
o-culture   .UE          .UE          0.0000000000
o-culture   .UE          .USA         109.7698290000
o-culture   .UE          .TREG        0.0000000000
o-culture   .USA         .rdm         1794.3079800000
o-culture   .USA         .UE          193.3510740000
o-culture   .USA         .USA         0.0016508589
o-culture   .USA         .TREG        0.0000000000
o-culture   .TREG        .rdm         0.0000000000
o-culture   .TREG        .UE          0.0000000000
o-culture   .TREG        .USA         0.0000000000
o-culture   .TREG        .TREG        0.0000000000
o-animals   .rdm         .rdm         590.0671390000
o-animals   .rdm         .UE          228.2575680000
o-animals   .rdm         .USA         9.8204574600
o-animals   .rdm         .TREG        0.0000000000
o-animals   .UE          .rdm         449.0075990000
o-animals   .UE          .UE          0.0000000000
o-animals   .UE          .USA         1.0918195200
o-animals   .UE          .TREG        0.0000000000
o-animals   .USA         .rdm         256.7344360000
o-animals   .USA         .UE          24.5363941000
o-animals   .USA         .USA         0.0000206446
o-animals   .USA         .TREG        0.0000000000
o-animals   .TREG        .rdm         0.0000000000
o-animals   .TREG        .UE          0.0000000000
o-animals   .TREG        .USA         0.0000000000
o-animals   .TREG        .TREG        0.0000000000
/;






$onlisting
Parameter CONG_MM(I,RRTOT) /
$offlisting
wheat       .rdm         314.9633945000
wheat       .UE          0.1581925385
wheat       .USA         6.9815594830
wheat       .TREG        0.0000000000
oilseeds    .rdm         123.3573124400
oilseeds    .UE          0.0612317547
oilseeds    .USA         19.8652346580
oilseeds    .TREG        0.0000000000
sugar       .rdm         110.2386434871
sugar       .UE          0.0276463583
sugar       .USA         0.0224722747
sugar       .TREG        0.0000000000
lvstock     .rdm         189.8399867800
lvstock     .UE          0.3121524712
lvstock     .USA         0.1841472511
lvstock     .TREG        0.0000000000
milk        .rdm         512.3066572100
milk        .UE          0.8293750294
milk        .USA         0.6423859554
milk        .TREG        0.0000000000
forest      .rdm         1417.3998427260
forest      .UE          102.9653474587
forest      .USA         21.3667007510
forest      .TREG        0.0000000000
ressource   .rdm         10964.0148319000
ressource   .UE          687.5721172000
ressource   .USA         2824.5036737200
ressource   .TREG        0.0000000000
foodind1    .rdm         1972.6579722000
foodind1    .UE          937.4034730000
foodind1    .USA         2170.0451510000
foodind1    .TREG        0.0000000000
foodind2    .rdm         646.8943944000
foodind2    .UE          237.8160400000
foodind2    .USA         3204.8699980000
foodind2    .TREG        0.0000000000
foodind3    .rdm         199.6610718000
foodind3    .UE          176.0147569000
foodind3    .USA         145.8138012000
foodind3    .TREG        0.0000000000
foodind4    .rdm         6835.3558350000
foodind4    .UE          1246.2262870000
foodind4    .USA         4481.5070840000
foodind4    .TREG        0.0000000000
wood        .rdm         1231.9721350000
wood        .UE          531.7396168000
wood        .USA         3102.6711450000
wood        .TREG        0.0000000000
manufac     .rdm         125249.7228000000
manufac     .UE          52395.8769000000
manufac     .USA         338880.5625000000
manufac     .TREG        0.0000000000
service     .rdm         1510263.4922000000
service     .UE          1432812.3448400000
service     .USA         845850.3085999999
service     .TREG        0.0000000000
o-cereal    .rdm         548.3186265000
o-cereal    .UE          0.1562890021
o-cereal    .USA         17.6783221140
o-cereal    .TREG        0.0000000000
o-culture   .rdm         1392.3783540000
o-culture   .UE          225.6629665131
o-culture   .USA         1191.2320560000
o-culture   .TREG        0.0000000000
o-animals   .rdm         329.9760107500
o-animals   .UE          63.7963068178
o-animals   .USA         239.7344036000
o-animals   .TREG        0.0000000000
/;

$onlisting
Parameter INPI_MM(I,RRTOT) /
$offlisting
wheat       .rdm         260.0451730000
wheat       .UE          0.4668580499
wheat       .USA         0.0010335265
wheat       .TREG        0.0000000000
oilseeds    .rdm         389.5679397000
oilseeds    .UE          9.0728871800
oilseeds    .USA         0.0002795626
oilseeds    .TREG        0.0000000000
sugar       .rdm         281.6412391250
sugar       .UE          8.8262337136
sugar       .USA         0.0002271669
sugar       .TREG        0.0000000000
lvstock     .rdm         1808.5643470000
lvstock     .UE          27.8351357319
lvstock     .USA         0.6391818839
lvstock     .TREG        0.0000000000
milk        .rdm         4325.8050802000
milk        .UE          102.9382701100
milk        .USA         3.4677075460
milk        .TREG        0.0000000000
forest      .rdm         3565.0024160000
forest      .UE          858.1764370000
forest      .USA         0.3632804731
forest      .TREG        0.0000000000
ressource   .rdm         474.6875878000
ressource   .UE          119.9979747000
ressource   .USA         77.0053901600
ressource   .TREG        0.0000000000
foodind1    .rdm         432.3633953000
foodind1    .UE          2.5772721800
foodind1    .USA         0.0031499895
foodind1    .TREG        0.0000000000
foodind2    .rdm         279.4419884000
foodind2    .UE          2.4307413800
foodind2    .USA         0.0012196844
foodind2    .TREG        0.0000000000
foodind3    .rdm         138.7678986000
foodind3    .UE          6.5208492300
foodind3    .USA         0.0062809740
foodind3    .TREG        0.0000000000
foodind4    .rdm         1367.7551270000
foodind4    .UE          21.5438017237
foodind4    .USA         0.0205076681
foodind4    .TREG        0.0000000000
wood        .rdm         15813.7875100000
wood        .UE          11263.5147700000
wood        .USA         35887.7280500000
wood        .TREG        0.0000000000
manufac     .rdm         2898248.0940000000
manufac     .UE          1259821.9380000000
manufac     .USA         1136563.8280000000
manufac     .TREG        0.0000000000
service     .rdm         342141.1570000000
service     .UE          136151.2143600000
service     .USA         225829.4740000000
service     .TREG        0.0000000000
o-cereal    .rdm         1168.5270980000
o-cereal    .UE          3.6537340900
o-cereal    .USA         0.0013069763
o-cereal    .TREG        0.0000000000
o-culture   .rdm         6440.7034940000
o-culture   .UE          533.3866466000
o-culture   .USA         5.2709287400
o-culture   .TREG        0.0000000000
o-animals   .rdm         5235.3786620000
o-animals   .UE          528.3284150000
o-animals   .USA         0.4283378430
o-animals   .TREG        0.0000000000
/;



$onlisting
Parameter TAR_MM(I,RRTOT) /
$offlisting
wheat       .rdm         6546.9491210500
wheat       .UE          412.6796592502
wheat       .USA         10.0811754674
wheat       .TREG        0.0000000000
oilseeds    .rdm         4686.1224132900
oilseeds    .UE          0.0001795676
oilseeds    .USA         72.9256615320
oilseeds    .TREG        0.0000000000
sugar       .rdm         3.4893353890
sugar       .UE          22.8135219836
sugar       .USA         0.0476627096
sugar       .TREG        0.0000000000
lvstock     .rdm         782.5229626800
lvstock     .UE          228.0648700080
lvstock     .USA         15.0065057442
lvstock     .TREG        0.0000000000
milk        .rdm         12.7639639176
milk        .UE          0.0000063347
milk        .USA         -0.0000002838
milk        .TREG        0.0000000000
forest      .rdm         97.7131644360
forest      .UE          18.1912077939
forest      .USA         1.6170527826
forest      .TREG        0.0000000000
ressource   .rdm         3277.4928110300
ressource   .UE          1.0411740000
ressource   .USA         177.1022475540
ressource   .TREG        0.0000000000
foodind1    .rdm         10791.0536547460
foodind1    .UE          2626.3550799386
foodind1    .USA         142.0635672661
foodind1    .TREG        0.0000000000
foodind2    .rdm         8478.7594536839
foodind2    .UE          1093.4423468312
foodind2    .USA         460.4732706324
foodind2    .TREG        0.0000000000
foodind3    .rdm         1851.3564254200
foodind3    .UE          1128.7475488058
foodind3    .USA         647.8609442861
foodind3    .TREG        0.0000000000
foodind4    .rdm         35522.7397091000
foodind4    .UE          5781.4624231337
foodind4    .USA         1955.1700563903
foodind4    .TREG        0.0000000000
wood        .rdm         3041.6839981300
wood        .UE          452.0812123500
wood        .USA         205.6924397007
wood        .TREG        0.0000000000
manufac     .rdm         149201.6812490001
manufac     .UE          24618.8146919999
manufac     .USA         19623.9770677200
manufac     .TREG        0.0000000000
service     .rdm         1505.4321340999
service     .UE          0.0254904000
service     .USA         -0.0093600600
service     .TREG        0.0000000000
o-cereal    .rdm         6642.5209602000
o-cereal    .UE          505.6946853363
o-cereal    .USA         5.2654340277
o-cereal    .TREG        0.0000000000
o-culture   .rdm         9308.9024797000
o-culture   .UE          1788.4890558531
o-culture   .USA         1764.7680250465
o-culture   .TREG        0.0000000000
o-animals   .rdm         1295.8081954130
o-animals   .UE          252.7940561058
o-animals   .USA         10.9125837245
o-animals   .TREG        0.0000000000
/;


$onlisting
Parameter INPT(I,K,RRTOT) /
$offlisting
wheat       .wheat       .rdm         -207.8050510000
wheat       .wheat       .UE          -244.5811490000
wheat       .wheat       .USA         -27.8635248000
wheat       .wheat       .TREG        0.0000000000
wheat       .oilseeds    .rdm         -0.5594226700
wheat       .oilseeds    .UE          -7.5177526750
wheat       .oilseeds    .USA         0.0000000000
wheat       .oilseeds    .TREG        0.0000000000
wheat       .sugar       .rdm         -0.0397800000
wheat       .sugar       .UE          -0.2471084000
wheat       .sugar       .USA         0.0000000000
wheat       .sugar       .TREG        0.0000000000
wheat       .lvstock     .rdm         -19.3238756000
wheat       .lvstock     .UE          -28.0825956600
wheat       .lvstock     .USA         -4.3037748000
wheat       .lvstock     .TREG        0.0000000000
wheat       .milk        .rdm         -29.6640706000
wheat       .milk        .UE          -60.5404611000
wheat       .milk        .USA         -1.1140918700
wheat       .milk        .TREG        0.0000000000
wheat       .forest      .rdm         -0.0000153000
wheat       .forest      .UE          0.0000000000
wheat       .forest      .USA         0.0000000000
wheat       .forest      .TREG        0.0000000000
wheat       .ressource   .rdm         0.0000000000
wheat       .ressource   .UE          0.0000000000
wheat       .ressource   .USA         0.0000000000
wheat       .ressource   .TREG        0.0000000000
wheat       .foodind1    .rdm         0.0000000000
wheat       .foodind1    .UE          0.0000000000
wheat       .foodind1    .USA         0.0000000000
wheat       .foodind1    .TREG        0.0000000000
wheat       .foodind2    .rdm         0.0000000000
wheat       .foodind2    .UE          0.0000000000
wheat       .foodind2    .USA         0.0000000000
wheat       .foodind2    .TREG        0.0000000000
wheat       .foodind3    .rdm         0.0000610000
wheat       .foodind3    .UE          0.0000000000
wheat       .foodind3    .USA         0.0000000000
wheat       .foodind3    .TREG        0.0000000000
wheat       .foodind4    .rdm         0.0000000000
wheat       .foodind4    .UE          0.0000000000
wheat       .foodind4    .USA         0.0000000000
wheat       .foodind4    .TREG        0.0000000000
wheat       .wood        .rdm         -0.0000019000
wheat       .wood        .UE          0.0000000000
wheat       .wood        .USA         0.0000000000
wheat       .wood        .TREG        0.0000000000
wheat       .manufac     .rdm         0.0000000000
wheat       .manufac     .UE          0.0000000000
wheat       .manufac     .USA         0.0000000000
wheat       .manufac     .TREG        0.0000000000
wheat       .service     .rdm         0.0000000000
wheat       .service     .UE          0.0000000000
wheat       .service     .USA         0.0000000000
wheat       .service     .TREG        0.0000000000
wheat       .o-cereal    .rdm         -3.0724616000
wheat       .o-cereal    .UE          -17.5523842600
wheat       .o-cereal    .USA         0.0000000000
wheat       .o-cereal    .TREG        0.0000000000
wheat       .o-culture   .rdm         -1.1564789000
wheat       .o-culture   .UE          0.0000000000
wheat       .o-culture   .USA         -0.0457550260
wheat       .o-culture   .TREG        0.0000000000
wheat       .o-animals   .rdm         -18.8732050000
wheat       .o-animals   .UE          -16.4148033200
wheat       .o-animals   .USA         -3.3719551000
wheat       .o-animals   .TREG        0.0000000000
oilseeds    .wheat       .rdm         -0.7041426000
oilseeds    .wheat       .UE          -0.7895755700
oilseeds    .wheat       .USA         0.0000000000
oilseeds    .wheat       .TREG        0.0000000000
oilseeds    .oilseeds    .rdm         -115.4163230000
oilseeds    .oilseeds    .UE          -123.3575400000
oilseeds    .oilseeds    .USA         -88.0568008000
oilseeds    .oilseeds    .TREG        0.0000000000
oilseeds    .sugar       .rdm         -0.1232547300
oilseeds    .sugar       .UE          -0.0000587329
oilseeds    .sugar       .USA         0.0000000000
oilseeds    .sugar       .TREG        0.0000000000
oilseeds    .lvstock     .rdm         -7.3975463000
oilseeds    .lvstock     .UE          -4.4511101000
oilseeds    .lvstock     .USA         -0.2870752290
oilseeds    .lvstock     .TREG        0.0000000000
oilseeds    .milk        .rdm         -3.1729958000
oilseeds    .milk        .UE          -14.5354213000
oilseeds    .milk        .USA         0.0000000000
oilseeds    .milk        .TREG        0.0000000000
oilseeds    .forest      .rdm         0.0000000000
oilseeds    .forest      .UE          0.0000000000
oilseeds    .forest      .USA         0.0000000000
oilseeds    .forest      .TREG        0.0000000000
oilseeds    .ressource   .rdm         0.0000000000
oilseeds    .ressource   .UE          0.0000000000
oilseeds    .ressource   .USA         0.0000000000
oilseeds    .ressource   .TREG        0.0000000000
oilseeds    .foodind1    .rdm         0.0000000000
oilseeds    .foodind1    .UE          0.0000000000
oilseeds    .foodind1    .USA         0.0000000000
oilseeds    .foodind1    .TREG        0.0000000000
oilseeds    .foodind2    .rdm         0.0000000000
oilseeds    .foodind2    .UE          0.0000000000
oilseeds    .foodind2    .USA         0.0000000000
oilseeds    .foodind2    .TREG        0.0000000000
oilseeds    .foodind3    .rdm         0.0000000000
oilseeds    .foodind3    .UE          0.0000000000
oilseeds    .foodind3    .USA         0.0000000000
oilseeds    .foodind3    .TREG        0.0000000000
oilseeds    .foodind4    .rdm         0.0000000000
oilseeds    .foodind4    .UE          0.0000000000
oilseeds    .foodind4    .USA         0.0000000000
oilseeds    .foodind4    .TREG        0.0000000000
oilseeds    .wood        .rdm         0.0000236000
oilseeds    .wood        .UE          0.0000000000
oilseeds    .wood        .USA         0.0000000000
oilseeds    .wood        .TREG        0.0000000000
oilseeds    .manufac     .rdm         0.0000000000
oilseeds    .manufac     .UE          0.0000000000
oilseeds    .manufac     .USA         0.0000000000
oilseeds    .manufac     .TREG        0.0000000000
oilseeds    .service     .rdm         0.0000000000
oilseeds    .service     .UE          0.0000000000
oilseeds    .service     .USA         0.0000000000
oilseeds    .service     .TREG        0.0000000000
oilseeds    .o-cereal    .rdm         -1.5007586000
oilseeds    .o-cereal    .UE          -1.1918549480
oilseeds    .o-cereal    .USA         0.0000000000
oilseeds    .o-cereal    .TREG        0.0000000000
oilseeds    .o-culture   .rdm         -0.2818320000
oilseeds    .o-culture   .UE          0.0000000000
oilseeds    .o-culture   .USA         0.0000000000
oilseeds    .o-culture   .TREG        0.0000000000
oilseeds    .o-animals   .rdm         -3.6239670000
oilseeds    .o-animals   .UE          -1.4233325000
oilseeds    .o-animals   .USA         -0.0329589800
oilseeds    .o-animals   .TREG        0.0000000000
sugar       .wheat       .rdm         -0.3467617000
sugar       .wheat       .UE          0.0000000000
sugar       .wheat       .USA         0.0000000000
sugar       .wheat       .TREG        0.0000000000
sugar       .oilseeds    .rdm         -0.0002749926
sugar       .oilseeds    .UE          -0.0217075050
sugar       .oilseeds    .USA         -0.0067975890
sugar       .oilseeds    .TREG        0.0000000000
sugar       .sugar       .rdm         -6.9838025000
sugar       .sugar       .UE          -0.1184339750
sugar       .sugar       .USA         -5.1883977856
sugar       .sugar       .TREG        0.0000000000
sugar       .lvstock     .rdm         -0.0914309963
sugar       .lvstock     .UE          -0.4711709194
sugar       .lvstock     .USA         0.0000000000
sugar       .lvstock     .TREG        0.0000000000
sugar       .milk        .rdm         -0.6647999400
sugar       .milk        .UE          -1.2794241620
sugar       .milk        .USA         0.0000000000
sugar       .milk        .TREG        0.0000000000
sugar       .forest      .rdm         0.0000000000
sugar       .forest      .UE          0.0000000000
sugar       .forest      .USA         0.0000000000
sugar       .forest      .TREG        0.0000000000
sugar       .ressource   .rdm         0.0000000000
sugar       .ressource   .UE          0.0000000000
sugar       .ressource   .USA         0.0000000000
sugar       .ressource   .TREG        0.0000000000
sugar       .foodind1    .rdm         0.0000000900
sugar       .foodind1    .UE          0.0000000000
sugar       .foodind1    .USA         0.0000000000
sugar       .foodind1    .TREG        0.0000000000
sugar       .foodind2    .rdm         0.0000000075
sugar       .foodind2    .UE          0.0000000000
sugar       .foodind2    .USA         0.0000000000
sugar       .foodind2    .TREG        0.0000000000
sugar       .foodind3    .rdm         0.0000133000
sugar       .foodind3    .UE          -0.0000019100
sugar       .foodind3    .USA         0.0000000000
sugar       .foodind3    .TREG        0.0000000000
sugar       .foodind4    .rdm         0.0000009600
sugar       .foodind4    .UE          0.0000004800
sugar       .foodind4    .USA         0.0000000000
sugar       .foodind4    .TREG        0.0000000000
sugar       .wood        .rdm         -0.0000076000
sugar       .wood        .UE          0.0000000000
sugar       .wood        .USA         0.0000000000
sugar       .wood        .TREG        0.0000000000
sugar       .manufac     .rdm         0.0000002400
sugar       .manufac     .UE          0.0000000000
sugar       .manufac     .USA         0.0000000000
sugar       .manufac     .TREG        0.0000000000
sugar       .service     .rdm         0.0000005900
sugar       .service     .UE          0.0001227200
sugar       .service     .USA         0.0000000000
sugar       .service     .TREG        0.0000000000
sugar       .o-cereal    .rdm         -2.2595393480
sugar       .o-cereal    .UE          -0.0130573060
sugar       .o-cereal    .USA         -0.0108758960
sugar       .o-cereal    .TREG        0.0000000000
sugar       .o-culture   .rdm         -0.2349882300
sugar       .o-culture   .UE          0.0000000000
sugar       .o-culture   .USA         0.0000000000
sugar       .o-culture   .TREG        0.0000000000
sugar       .o-animals   .rdm         -0.4403099850
sugar       .o-animals   .UE          -0.0795592960
sugar       .o-animals   .USA         0.0000000000
sugar       .o-animals   .TREG        0.0000000000
lvstock     .wheat       .rdm         -4.2038121300
lvstock     .wheat       .UE          -34.7463418300
lvstock     .wheat       .USA         0.0000000000
lvstock     .wheat       .TREG        0.0000000000
lvstock     .oilseeds    .rdm         -0.6469084200
lvstock     .oilseeds    .UE          -17.5987127600
lvstock     .oilseeds    .USA         0.0000000000
lvstock     .oilseeds    .TREG        0.0000000000
lvstock     .sugar       .rdm         -0.8176198900
lvstock     .sugar       .UE          -0.3427655780
lvstock     .sugar       .USA         0.0000000000
lvstock     .sugar       .TREG        0.0000000000
lvstock     .lvstock     .rdm         -50.5747710000
lvstock     .lvstock     .UE          -69.3352730000
lvstock     .lvstock     .USA         -355.2235080000
lvstock     .lvstock     .TREG        0.0000000000
lvstock     .milk        .rdm         -2.7496416000
lvstock     .milk        .UE          -38.5192798000
lvstock     .milk        .USA         0.0000000000
lvstock     .milk        .TREG        0.0000000000
lvstock     .forest      .rdm         0.0000000000
lvstock     .forest      .UE          0.0000000000
lvstock     .forest      .USA         0.0000000000
lvstock     .forest      .TREG        0.0000000000
lvstock     .ressource   .rdm         0.0000000000
lvstock     .ressource   .UE          0.0000000000
lvstock     .ressource   .USA         0.0000000000
lvstock     .ressource   .TREG        0.0000000000
lvstock     .foodind1    .rdm         0.0000000000
lvstock     .foodind1    .UE          0.0000000000
lvstock     .foodind1    .USA         0.0000000000
lvstock     .foodind1    .TREG        0.0000000000
lvstock     .foodind2    .rdm         0.0000000000
lvstock     .foodind2    .UE          0.0000000000
lvstock     .foodind2    .USA         0.0000000000
lvstock     .foodind2    .TREG        0.0000000000
lvstock     .foodind3    .rdm         0.0000019000
lvstock     .foodind3    .UE          0.0000000000
lvstock     .foodind3    .USA         0.0000000000
lvstock     .foodind3    .TREG        0.0000000000
lvstock     .foodind4    .rdm         0.0000000000
lvstock     .foodind4    .UE          0.0000000000
lvstock     .foodind4    .USA         0.0000000000
lvstock     .foodind4    .TREG        0.0000000000
lvstock     .wood        .rdm         0.0000000000
lvstock     .wood        .UE          0.0000000000
lvstock     .wood        .USA         0.0000000000
lvstock     .wood        .TREG        0.0000000000
lvstock     .manufac     .rdm         -0.0000300000
lvstock     .manufac     .UE          0.0000000000
lvstock     .manufac     .USA         0.0000000000
lvstock     .manufac     .TREG        0.0000000000
lvstock     .service     .rdm         0.0000000000
lvstock     .service     .UE          0.0000000000
lvstock     .service     .USA         0.0000000000
lvstock     .service     .TREG        0.0000000000
lvstock     .o-cereal    .rdm         -10.1488041000
lvstock     .o-cereal    .UE          -23.4585829000
lvstock     .o-cereal    .USA         0.0000000000
lvstock     .o-cereal    .TREG        0.0000000000
lvstock     .o-culture   .rdm         -0.1015133000
lvstock     .o-culture   .UE          0.0000000000
lvstock     .o-culture   .USA         0.0000000000
lvstock     .o-culture   .TREG        0.0000000000
lvstock     .o-animals   .rdm         -1.1993938000
lvstock     .o-animals   .UE          -3.9582286000
lvstock     .o-animals   .USA         0.0000000000
lvstock     .o-animals   .TREG        0.0000000000
milk        .wheat       .rdm         -11.5650030000
milk        .wheat       .UE          -3.5531521460
milk        .wheat       .USA         0.0000000000
milk        .wheat       .TREG        0.0000000000
milk        .oilseeds    .rdm         -2.4119270000
milk        .oilseeds    .UE          -1.0531199206
milk        .oilseeds    .USA         0.0000000000
milk        .oilseeds    .TREG        0.0000000000
milk        .sugar       .rdm         -1.3853460000
milk        .sugar       .UE          -0.0423860600
milk        .sugar       .USA         0.0000000000
milk        .sugar       .TREG        0.0000000000
milk        .lvstock     .rdm         -50.5023196040
milk        .lvstock     .UE          -134.5315860930
milk        .lvstock     .USA         -5.5762490000
milk        .lvstock     .TREG        0.0000000000
milk        .milk        .rdm         -59.8362529700
milk        .milk        .UE          -105.2914478000
milk        .milk        .USA         -0.0346736900
milk        .milk        .TREG        0.0000000000
milk        .forest      .rdm         0.0000000000
milk        .forest      .UE          0.0000000000
milk        .forest      .USA         0.0000000000
milk        .forest      .TREG        0.0000000000
milk        .ressource   .rdm         0.0000000000
milk        .ressource   .UE          0.0000000000
milk        .ressource   .USA         0.0000000000
milk        .ressource   .TREG        0.0000000000
milk        .foodind1    .rdm         0.0000002400
milk        .foodind1    .UE          0.0000000000
milk        .foodind1    .USA         0.0000000000
milk        .foodind1    .TREG        0.0000000000
milk        .foodind2    .rdm         0.0009890000
milk        .foodind2    .UE          0.0000000000
milk        .foodind2    .USA         0.0000000000
milk        .foodind2    .TREG        0.0000000000
milk        .foodind3    .rdm         0.0000545980
milk        .foodind3    .UE          0.0000000000
milk        .foodind3    .USA         0.0000000000
milk        .foodind3    .TREG        0.0000000000
milk        .foodind4    .rdm         0.0002350900
milk        .foodind4    .UE          0.0000124000
milk        .foodind4    .USA         0.0000000000
milk        .foodind4    .TREG        0.0000000000
milk        .wood        .rdm         0.0000080000
milk        .wood        .UE          0.0000000000
milk        .wood        .USA         0.0000000000
milk        .wood        .TREG        0.0000000000
milk        .manufac     .rdm         0.0000345700
milk        .manufac     .UE          0.0000000000
milk        .manufac     .USA         0.0000000000
milk        .manufac     .TREG        0.0000000000
milk        .service     .rdm         0.0003987000
milk        .service     .UE          -0.0000610000
milk        .service     .USA         0.0000000000
milk        .service     .TREG        0.0000000000
milk        .o-cereal    .rdm         -15.5065898210
milk        .o-cereal    .UE          -2.1213770092
milk        .o-cereal    .USA         0.0000000000
milk        .o-cereal    .TREG        0.0000000000
milk        .o-culture   .rdm         -0.0258778540
milk        .o-culture   .UE          0.0000000000
milk        .o-culture   .USA         0.0000000000
milk        .o-culture   .TREG        0.0000000000
milk        .o-animals   .rdm         -1.9078705100
milk        .o-animals   .UE          -5.9118064250
milk        .o-animals   .USA         0.0000000000
milk        .o-animals   .TREG        0.0000000000
forest      .wheat       .rdm         -1.5182073000
forest      .wheat       .UE          -0.0356727840
forest      .wheat       .USA         0.0000000000
forest      .wheat       .TREG        0.0000000000
forest      .oilseeds    .rdm         -0.6886892200
forest      .oilseeds    .UE          -0.0552985970
forest      .oilseeds    .USA         0.0000000000
forest      .oilseeds    .TREG        0.0000000000
forest      .sugar       .rdm         -0.1563424040
forest      .sugar       .UE          0.0000000000
forest      .sugar       .USA         0.0000000000
forest      .sugar       .TREG        0.0000000000
forest      .lvstock     .rdm         -0.6977342700
forest      .lvstock     .UE          -0.0445303770
forest      .lvstock     .USA         0.0000000000
forest      .lvstock     .TREG        0.0000000000
forest      .milk        .rdm         -0.4533961300
forest      .milk        .UE          -0.0453525820
forest      .milk        .USA         0.0000000000
forest      .milk        .TREG        0.0000000000
forest      .forest      .rdm         0.0000000000
forest      .forest      .UE          0.0000000000
forest      .forest      .USA         0.0000000000
forest      .forest      .TREG        0.0000000000
forest      .ressource   .rdm         0.0000000000
forest      .ressource   .UE          0.0000000000
forest      .ressource   .USA         0.0000000000
forest      .ressource   .TREG        0.0000000000
forest      .foodind1    .rdm         0.0000000000
forest      .foodind1    .UE          0.0000000000
forest      .foodind1    .USA         0.0000000000
forest      .foodind1    .TREG        0.0000000000
forest      .foodind2    .rdm         0.0000000000
forest      .foodind2    .UE          0.0000000000
forest      .foodind2    .USA         0.0000000000
forest      .foodind2    .TREG        0.0000000000
forest      .foodind3    .rdm         0.0000000000
forest      .foodind3    .UE          0.0000000000
forest      .foodind3    .USA         0.0000000000
forest      .foodind3    .TREG        0.0000000000
forest      .foodind4    .rdm         -0.0001200000
forest      .foodind4    .UE          0.0000000000
forest      .foodind4    .USA         0.0000000000
forest      .foodind4    .TREG        0.0000000000
forest      .wood        .rdm         0.0000000000
forest      .wood        .UE          0.0000000000
forest      .wood        .USA         0.0000000000
forest      .wood        .TREG        0.0000000000
forest      .manufac     .rdm         -0.0001200000
forest      .manufac     .UE          0.0000000000
forest      .manufac     .USA         0.0000000000
forest      .manufac     .TREG        0.0000000000
forest      .service     .rdm         0.0000000000
forest      .service     .UE          0.0000000000
forest      .service     .USA         0.0000000000
forest      .service     .TREG        0.0000000000
forest      .o-cereal    .rdm         -5.0995376300
forest      .o-cereal    .UE          -0.0658704981
forest      .o-cereal    .USA         0.0000000000
forest      .o-cereal    .TREG        0.0000000000
forest      .o-culture   .rdm         -0.7758542000
forest      .o-culture   .UE          0.0000000000
forest      .o-culture   .USA         0.0000000000
forest      .o-culture   .TREG        0.0000000000
forest      .o-animals   .rdm         -0.2802498000
forest      .o-animals   .UE          -0.0087967000
forest      .o-animals   .USA         0.0000000000
forest      .o-animals   .TREG        0.0000000000
ressource   .wheat       .rdm         6.8657049000
ressource   .wheat       .UE          -1.0683120000
ressource   .wheat       .USA         -6.4364887200
ressource   .wheat       .TREG        0.0000000000
ressource   .oilseeds    .rdm         0.7329369000
ressource   .oilseeds    .UE          -20.0714079700
ressource   .oilseeds    .USA         -10.0751502200
ressource   .oilseeds    .TREG        0.0000000000
ressource   .sugar       .rdm         12.4496887100
ressource   .sugar       .UE          3.0131046900
ressource   .sugar       .USA         -1.9299569200
ressource   .sugar       .TREG        0.0000000000
ressource   .lvstock     .rdm         30.1786118000
ressource   .lvstock     .UE          5.2896191000
ressource   .lvstock     .USA         -1.6770000000
ressource   .lvstock     .TREG        0.0000000000
ressource   .milk        .rdm         47.7698360000
ressource   .milk        .UE          3.9877695000
ressource   .milk        .USA         -0.8631758000
ressource   .milk        .TREG        0.0000000000
ressource   .forest      .rdm         11.9282540000
ressource   .forest      .UE          2.2917610000
ressource   .forest      .USA         0.0000000000
ressource   .forest      .TREG        0.0000000000
ressource   .ressource   .rdm         3662.0508000000
ressource   .ressource   .UE          1237.4395000000
ressource   .ressource   .USA         -0.0156000000
ressource   .ressource   .TREG        0.0000000000
ressource   .foodind1    .rdm         72.5461658000
ressource   .foodind1    .UE          47.7622980000
ressource   .foodind1    .USA         -0.0001200000
ressource   .foodind1    .TREG        0.0000000000
ressource   .foodind2    .rdm         44.9121548000
ressource   .foodind2    .UE          51.0712361000
ressource   .foodind2    .USA         0.0000000000
ressource   .foodind2    .TREG        0.0000000000
ressource   .foodind3    .rdm         84.9863012000
ressource   .foodind3    .UE          6.4903024000
ressource   .foodind3    .USA         0.0000000000
ressource   .foodind3    .TREG        0.0000000000
ressource   .foodind4    .rdm         493.2960860000
ressource   .foodind4    .UE          298.6660730000
ressource   .foodind4    .USA         0.0000000000
ressource   .foodind4    .TREG        0.0000000000
ressource   .wood        .rdm         428.6915170000
ressource   .wood        .UE          71.7248330000
ressource   .wood        .USA         0.0000000000
ressource   .wood        .TREG        0.0000000000
ressource   .manufac     .rdm         6115.2190000000
ressource   .manufac     .UE          4348.6876000000
ressource   .manufac     .USA         0.0150000000
ressource   .manufac     .TREG        0.0000000000
ressource   .service     .rdm         3571.9369600000
ressource   .service     .UE          2616.2032100000
ressource   .service     .USA         0.0000000000
ressource   .service     .TREG        0.0000000000
ressource   .o-cereal    .rdm         19.1183906000
ressource   .o-cereal    .UE          -17.4182401000
ressource   .o-cereal    .USA         -29.4336656000
ressource   .o-cereal    .TREG        0.0000000000
ressource   .o-culture   .rdm         147.6434960000
ressource   .o-culture   .UE          76.2543300000
ressource   .o-culture   .USA         0.0004900000
ressource   .o-culture   .TREG        0.0000000000
ressource   .o-animals   .rdm         43.3493580000
ressource   .o-animals   .UE          39.8519920000
ressource   .o-animals   .USA         -0.8979500000
ressource   .o-animals   .TREG        0.0000000000
foodind1    .wheat       .rdm         -0.0516755600
foodind1    .wheat       .UE          0.0000000000
foodind1    .wheat       .USA         0.0000000000
foodind1    .wheat       .TREG        0.0000000000
foodind1    .oilseeds    .rdm         -0.0087830460
foodind1    .oilseeds    .UE          0.0000000000
foodind1    .oilseeds    .USA         0.0000000000
foodind1    .oilseeds    .TREG        0.0000000000
foodind1    .sugar       .rdm         -0.0045331790
foodind1    .sugar       .UE          0.0000000000
foodind1    .sugar       .USA         0.0000000000
foodind1    .sugar       .TREG        0.0000000000
foodind1    .lvstock     .rdm         -1.0637286800
foodind1    .lvstock     .UE          -0.2808028910
foodind1    .lvstock     .USA         -1.7223877300
foodind1    .lvstock     .TREG        0.0000000000
foodind1    .milk        .rdm         -0.2876349000
foodind1    .milk        .UE          -1.1672882800
foodind1    .milk        .USA         0.0000000000
foodind1    .milk        .TREG        0.0000000000
foodind1    .forest      .rdm         0.0000000000
foodind1    .forest      .UE          0.0000000000
foodind1    .forest      .USA         0.0000000000
foodind1    .forest      .TREG        0.0000000000
foodind1    .ressource   .rdm         0.0000038000
foodind1    .ressource   .UE          0.0000038000
foodind1    .ressource   .USA         0.0000000000
foodind1    .ressource   .TREG        0.0000000000
foodind1    .foodind1    .rdm         0.0000000000
foodind1    .foodind1    .UE          0.0010000000
foodind1    .foodind1    .USA         0.0000000000
foodind1    .foodind1    .TREG        0.0000000000
foodind1    .foodind2    .rdm         0.0000000000
foodind1    .foodind2    .UE          0.0000000000
foodind1    .foodind2    .USA         0.0000000000
foodind1    .foodind2    .TREG        0.0000000000
foodind1    .foodind3    .rdm         -0.0000033200
foodind1    .foodind3    .UE          0.0000000000
foodind1    .foodind3    .USA         0.0000000000
foodind1    .foodind3    .TREG        0.0000000000
foodind1    .foodind4    .rdm         0.0006100000
foodind1    .foodind4    .UE          0.0000000000
foodind1    .foodind4    .USA         -0.0002400000
foodind1    .foodind4    .TREG        0.0000000000
foodind1    .wood        .rdm         0.0000000000
foodind1    .wood        .UE          0.0000000000
foodind1    .wood        .USA         0.0000000000
foodind1    .wood        .TREG        0.0000000000
foodind1    .manufac     .rdm         0.0010000000
foodind1    .manufac     .UE          0.0004900000
foodind1    .manufac     .USA         0.0000000000
foodind1    .manufac     .TREG        0.0000000000
foodind1    .service     .rdm         0.0048800000
foodind1    .service     .UE          0.0000000000
foodind1    .service     .USA         0.0020000000
foodind1    .service     .TREG        0.0000000000
foodind1    .o-cereal    .rdm         -0.0424544600
foodind1    .o-cereal    .UE          0.0000000000
foodind1    .o-cereal    .USA         0.0000000000
foodind1    .o-cereal    .TREG        0.0000000000
foodind1    .o-culture   .rdm         -0.0619125000
foodind1    .o-culture   .UE          0.0000002400
foodind1    .o-culture   .USA         -0.0887876850
foodind1    .o-culture   .TREG        0.0000000000
foodind1    .o-animals   .rdm         -9.9570257000
foodind1    .o-animals   .UE          -0.2663492000
foodind1    .o-animals   .USA         -6.5439351000
foodind1    .o-animals   .TREG        0.0000000000
foodind2    .wheat       .rdm         -2.0517065200
foodind2    .wheat       .UE          0.0000000000
foodind2    .wheat       .USA         0.0000000000
foodind2    .wheat       .TREG        0.0000000000
foodind2    .oilseeds    .rdm         -0.2909376590
foodind2    .oilseeds    .UE          0.0000000000
foodind2    .oilseeds    .USA         0.0000000000
foodind2    .oilseeds    .TREG        0.0000000000
foodind2    .sugar       .rdm         -0.3129877869
foodind2    .sugar       .UE          0.0000000000
foodind2    .sugar       .USA         0.0000000000
foodind2    .sugar       .TREG        0.0000000000
foodind2    .lvstock     .rdm         -8.0349579000
foodind2    .lvstock     .UE          -22.9231880000
foodind2    .lvstock     .USA         -0.0024809982
foodind2    .lvstock     .TREG        0.0000000000
foodind2    .milk        .rdm         -0.5644337000
foodind2    .milk        .UE          -7.4296378000
foodind2    .milk        .USA         0.0000000000
foodind2    .milk        .TREG        0.0000000000
foodind2    .forest      .rdm         0.0000000000
foodind2    .forest      .UE          -0.0000000010
foodind2    .forest      .USA         0.0000000000
foodind2    .forest      .TREG        0.0000000000
foodind2    .ressource   .rdm         -0.0001281000
foodind2    .ressource   .UE          0.0000000000
foodind2    .ressource   .USA         0.0000000000
foodind2    .ressource   .TREG        0.0000000000
foodind2    .foodind1    .rdm         0.0000000000
foodind2    .foodind1    .UE          0.0000000000
foodind2    .foodind1    .USA         0.0000000000
foodind2    .foodind1    .TREG        0.0000000000
foodind2    .foodind2    .rdm         -0.0007200000
foodind2    .foodind2    .UE          0.0000000000
foodind2    .foodind2    .USA         0.0000000000
foodind2    .foodind2    .TREG        0.0000000000
foodind2    .foodind3    .rdm         0.0000000000
foodind2    .foodind3    .UE          0.0000000000
foodind2    .foodind3    .USA         0.0000000000
foodind2    .foodind3    .TREG        0.0000000000
foodind2    .foodind4    .rdm         -0.0009700000
foodind2    .foodind4    .UE          0.0000000000
foodind2    .foodind4    .USA         0.0000000000
foodind2    .foodind4    .TREG        0.0000000000
foodind2    .wood        .rdm         0.0000004800
foodind2    .wood        .UE          0.0000000000
foodind2    .wood        .USA         0.0000000000
foodind2    .wood        .TREG        0.0000000000
foodind2    .manufac     .rdm         0.0000000000
foodind2    .manufac     .UE          0.0000000000
foodind2    .manufac     .USA         0.0000000000
foodind2    .manufac     .TREG        0.0000000000
foodind2    .service     .rdm         0.0000000000
foodind2    .service     .UE          0.0000000000
foodind2    .service     .USA         0.0000000000
foodind2    .service     .TREG        0.0000000000
foodind2    .o-cereal    .rdm         -2.1916864000
foodind2    .o-cereal    .UE          0.0000000000
foodind2    .o-cereal    .USA         0.0000000000
foodind2    .o-cereal    .TREG        0.0000000000
foodind2    .o-culture   .rdm         -0.0242352000
foodind2    .o-culture   .UE          0.0000000000
foodind2    .o-culture   .USA         0.0000000000
foodind2    .o-culture   .TREG        0.0000000000
foodind2    .o-animals   .rdm         -3.8528503000
foodind2    .o-animals   .UE          -0.3588084000
foodind2    .o-animals   .USA         -0.3383805070
foodind2    .o-animals   .TREG        0.0000000000
foodind3    .wheat       .rdm         -0.0525741700
foodind3    .wheat       .UE          -0.0111047700
foodind3    .wheat       .USA         0.0000000000
foodind3    .wheat       .TREG        0.0000000000
foodind3    .oilseeds    .rdm         -0.0191621400
foodind3    .oilseeds    .UE          -0.0182008632
foodind3    .oilseeds    .USA         0.0000000000
foodind3    .oilseeds    .TREG        0.0000000000
foodind3    .sugar       .rdm         -0.0097511600
foodind3    .sugar       .UE          -0.0008841455
foodind3    .sugar       .USA         0.0000000000
foodind3    .sugar       .TREG        0.0000000000
foodind3    .lvstock     .rdm         -0.5329361000
foodind3    .lvstock     .UE          -2.1043235400
foodind3    .lvstock     .USA         -2.6742687000
foodind3    .lvstock     .TREG        0.0000000000
foodind3    .milk        .rdm         -6.7025153000
foodind3    .milk        .UE          -6.2660290000
foodind3    .milk        .USA         -1.3509349000
foodind3    .milk        .TREG        0.0000000000
foodind3    .forest      .rdm         0.0000000000
foodind3    .forest      .UE          -0.0000001200
foodind3    .forest      .USA         0.0000000000
foodind3    .forest      .TREG        0.0000000000
foodind3    .ressource   .rdm         0.0000019000
foodind3    .ressource   .UE          0.0000000000
foodind3    .ressource   .USA         0.0000000000
foodind3    .ressource   .TREG        0.0000000000
foodind3    .foodind1    .rdm         0.0000019000
foodind3    .foodind1    .UE          0.0000000000
foodind3    .foodind1    .USA         0.0000000000
foodind3    .foodind1    .TREG        0.0000000000
foodind3    .foodind2    .rdm         0.0000000000
foodind3    .foodind2    .UE          0.0000000000
foodind3    .foodind2    .USA         0.0000000000
foodind3    .foodind2    .TREG        0.0000000000
foodind3    .foodind3    .rdm         -0.0001200000
foodind3    .foodind3    .UE          0.0000000000
foodind3    .foodind3    .USA         0.0000000000
foodind3    .foodind3    .TREG        0.0000000000
foodind3    .foodind4    .rdm         0.0001200000
foodind3    .foodind4    .UE          0.0000000000
foodind3    .foodind4    .USA         0.0000000000
foodind3    .foodind4    .TREG        0.0000000000
foodind3    .wood        .rdm         0.0000001200
foodind3    .wood        .UE          0.0000002400
foodind3    .wood        .USA         0.0000000000
foodind3    .wood        .TREG        0.0000000000
foodind3    .manufac     .rdm         0.0000000000
foodind3    .manufac     .UE          0.0000000000
foodind3    .manufac     .USA         0.0000000000
foodind3    .manufac     .TREG        0.0000000000
foodind3    .service     .rdm         -0.0002400000
foodind3    .service     .UE          0.0000160000
foodind3    .service     .USA         0.0000000000
foodind3    .service     .TREG        0.0000000000
foodind3    .o-cereal    .rdm         -0.0400933000
foodind3    .o-cereal    .UE          -0.0093766750
foodind3    .o-cereal    .USA         0.0000000000
foodind3    .o-cereal    .TREG        0.0000000000
foodind3    .o-culture   .rdm         -0.3630295000
foodind3    .o-culture   .UE          0.0000000000
foodind3    .o-culture   .USA         0.0000000000
foodind3    .o-culture   .TREG        0.0000000000
foodind3    .o-animals   .rdm         -1.1879880000
foodind3    .o-animals   .UE          -0.9859998000
foodind3    .o-animals   .USA         -0.2603848700
foodind3    .o-animals   .TREG        0.0000000000
foodind4    .wheat       .rdm         -9.5666504000
foodind4    .wheat       .UE          -46.4637367000
foodind4    .wheat       .USA         0.0000000000
foodind4    .wheat       .TREG        0.0000000000
foodind4    .oilseeds    .rdm         -0.4262156000
foodind4    .oilseeds    .UE          -9.6256390400
foodind4    .oilseeds    .USA         0.0000000000
foodind4    .oilseeds    .TREG        0.0000000000
foodind4    .sugar       .rdm         -1.2208777000
foodind4    .sugar       .UE          -0.5186193500
foodind4    .sugar       .USA         0.0000000000
foodind4    .sugar       .TREG        0.0000000000
foodind4    .lvstock     .rdm         -77.1634480000
foodind4    .lvstock     .UE          -186.6751180000
foodind4    .lvstock     .USA         -156.5004250000
foodind4    .lvstock     .TREG        0.0000000000
foodind4    .milk        .rdm         -173.1485560000
foodind4    .milk        .UE          -467.7348600000
foodind4    .milk        .USA         -85.3642260000
foodind4    .milk        .TREG        0.0000000000
foodind4    .forest      .rdm         0.0000000000
foodind4    .forest      .UE          0.0000150000
foodind4    .forest      .USA         0.0000000000
foodind4    .forest      .TREG        0.0000000000
foodind4    .ressource   .rdm         0.0013970000
foodind4    .ressource   .UE          0.0000000000
foodind4    .ressource   .USA         0.0000000000
foodind4    .ressource   .TREG        0.0000000000
foodind4    .foodind1    .rdm         -0.0002400000
foodind4    .foodind1    .UE          -0.0002500000
foodind4    .foodind1    .USA         -0.0000610000
foodind4    .foodind1    .TREG        0.0000000000
foodind4    .foodind2    .rdm         0.0004900000
foodind4    .foodind2    .UE          0.0000000000
foodind4    .foodind2    .USA         0.0000000000
foodind4    .foodind2    .TREG        0.0000000000
foodind4    .foodind3    .rdm         -0.0000610000
foodind4    .foodind3    .UE          0.0000000000
foodind4    .foodind3    .USA         0.0000000000
foodind4    .foodind3    .TREG        0.0000000000
foodind4    .foodind4    .rdm         0.0037000000
foodind4    .foodind4    .UE          0.0000000000
foodind4    .foodind4    .USA         0.0000000000
foodind4    .foodind4    .TREG        0.0000000000
foodind4    .wood        .rdm         -0.0000039000
foodind4    .wood        .UE          0.0000038000
foodind4    .wood        .USA         0.0000000000
foodind4    .wood        .TREG        0.0000000000
foodind4    .manufac     .rdm         0.0000000000
foodind4    .manufac     .UE          -0.0009700000
foodind4    .manufac     .USA         0.0002400000
foodind4    .manufac     .TREG        0.0000000000
foodind4    .service     .rdm         0.0157000000
foodind4    .service     .UE          0.0000000000
foodind4    .service     .USA         0.0078000000
foodind4    .service     .TREG        0.0000000000
foodind4    .o-cereal    .rdm         -35.3068140000
foodind4    .o-cereal    .UE          -32.7031058000
foodind4    .o-cereal    .USA         -0.0000000300
foodind4    .o-cereal    .TREG        0.0000000000
foodind4    .o-culture   .rdm         -4.7118570000
foodind4    .o-culture   .UE          -0.0000610000
foodind4    .o-culture   .USA         -2.7621681000
foodind4    .o-culture   .TREG        0.0000000000
foodind4    .o-animals   .rdm         -132.2149200000
foodind4    .o-animals   .UE          -92.1520600000
foodind4    .o-animals   .USA         -205.0075040000
foodind4    .o-animals   .TREG        0.0000000000
wood        .wheat       .rdm         -1.2732810400
wood        .wheat       .UE          -9.5103627000
wood        .wheat       .USA         -0.3536503330
wood        .wheat       .TREG        0.0000000000
wood        .oilseeds    .rdm         -0.1924004900
wood        .oilseeds    .UE          -4.2848992200
wood        .oilseeds    .USA         -0.3531186650
wood        .oilseeds    .TREG        0.0000000000
wood        .sugar       .rdm         -0.3179070600
wood        .sugar       .UE          -0.2380700100
wood        .sugar       .USA         -0.1867690740
wood        .sugar       .TREG        0.0000000000
wood        .lvstock     .rdm         -0.8280621000
wood        .lvstock     .UE          -1.5679722000
wood        .lvstock     .USA         -0.0453472100
wood        .lvstock     .TREG        0.0000000000
wood        .milk        .rdm         -2.6256829000
wood        .milk        .UE          -4.6302261000
wood        .milk        .USA         -0.7534882900
wood        .milk        .TREG        0.0000000000
wood        .forest      .rdm         0.0000000000
wood        .forest      .UE          0.0000000000
wood        .forest      .USA         0.0000000000
wood        .forest      .TREG        0.0000000000
wood        .ressource   .rdm         0.0013360000
wood        .ressource   .UE          0.0000000000
wood        .ressource   .USA         0.0000000000
wood        .ressource   .TREG        0.0000000000
wood        .foodind1    .rdm         0.0000000000
wood        .foodind1    .UE          0.0000000000
wood        .foodind1    .USA         0.0000000000
wood        .foodind1    .TREG        0.0000000000
wood        .foodind2    .rdm         0.0000000000
wood        .foodind2    .UE          0.0000000000
wood        .foodind2    .USA         0.0000000000
wood        .foodind2    .TREG        0.0000000000
wood        .foodind3    .rdm         0.0000000000
wood        .foodind3    .UE          0.0000000000
wood        .foodind3    .USA         0.0000000000
wood        .foodind3    .TREG        0.0000000000
wood        .foodind4    .rdm         0.0000000000
wood        .foodind4    .UE          0.0000000000
wood        .foodind4    .USA         0.0000000000
wood        .foodind4    .TREG        0.0000000000
wood        .wood        .rdm         -0.0019000000
wood        .wood        .UE          0.0000000000
wood        .wood        .USA         0.0000000000
wood        .wood        .TREG        0.0000000000
wood        .manufac     .rdm         -0.0020000000
wood        .manufac     .UE          0.0000000000
wood        .manufac     .USA         0.0000000000
wood        .manufac     .TREG        0.0000000000
wood        .service     .rdm         -0.0004900000
wood        .service     .UE          0.0000000000
wood        .service     .USA         0.0000000000
wood        .service     .TREG        0.0000000000
wood        .o-cereal    .rdm         -1.3901964000
wood        .o-cereal    .UE          -12.7332687000
wood        .o-cereal    .USA         -0.0866289100
wood        .o-cereal    .TREG        0.0000000000
wood        .o-culture   .rdm         -0.6277310000
wood        .o-culture   .UE          0.0000000000
wood        .o-culture   .USA         0.0000000000
wood        .o-culture   .TREG        0.0000000000
wood        .o-animals   .rdm         -0.4575041000
wood        .o-animals   .UE          -0.1830926000
wood        .o-animals   .USA         -0.0214389600
wood        .o-animals   .TREG        0.0000000000
manufac     .wheat       .rdm         131.4253000000
manufac     .wheat       .UE          -511.9134400000
manufac     .wheat       .USA         -93.7281670000
manufac     .wheat       .TREG        0.0000000000
manufac     .oilseeds    .rdm         68.1734600000
manufac     .oilseeds    .UE          -242.8394720000
manufac     .oilseeds    .USA         -141.9035320000
manufac     .oilseeds    .TREG        0.0000000000
manufac     .sugar       .rdm         43.2321150000
manufac     .sugar       .UE          63.9213820000
manufac     .sugar       .USA         -21.2552375000
manufac     .sugar       .TREG        0.0000000000
manufac     .lvstock     .rdm         161.1728400000
manufac     .lvstock     .UE          505.2412100000
manufac     .lvstock     .USA         -54.1254900000
manufac     .lvstock     .TREG        0.0000000000
manufac     .milk        .rdm         190.2957700000
manufac     .milk        .UE          441.9476400000
manufac     .milk        .USA         -16.7669752000
manufac     .milk        .TREG        0.0000000000
manufac     .forest      .rdm         403.4705900000
manufac     .forest      .UE          187.0795940000
manufac     .forest      .USA         0.0000000000
manufac     .forest      .TREG        0.0000000000
manufac     .ressource   .rdm         2543.3668000000
manufac     .ressource   .UE          814.2266000000
manufac     .ressource   .USA         0.0000000000
manufac     .ressource   .TREG        0.0000000000
manufac     .foodind1    .rdm         75.0039200000
manufac     .foodind1    .UE          258.2946800000
manufac     .foodind1    .USA         0.0000000000
manufac     .foodind1    .TREG        0.0000000000
manufac     .foodind2    .rdm         94.4923100000
manufac     .foodind2    .UE          236.9137000000
manufac     .foodind2    .USA         0.0000000000
manufac     .foodind2    .TREG        0.0000000000
manufac     .foodind3    .rdm         104.1447800000
manufac     .foodind3    .UE          78.3840310000
manufac     .foodind3    .USA         0.0000000000
manufac     .foodind3    .TREG        0.0000000000
manufac     .foodind4    .rdm         880.7539000000
manufac     .foodind4    .UE          1394.4101000000
manufac     .foodind4    .USA         0.0040000000
manufac     .foodind4    .TREG        0.0000000000
manufac     .wood        .rdm         505.4824400000
manufac     .wood        .UE          573.7127900000
manufac     .wood        .USA         0.0000000000
manufac     .wood        .TREG        0.0000000000
manufac     .manufac     .rdm         28769.3799999999
manufac     .manufac     .UE          47318.3700000001
manufac     .manufac     .USA         0.1200000001
manufac     .manufac     .TREG        0.0000000000
manufac     .service     .rdm         41730.2340000000
manufac     .service     .UE          97977.4839999999
manufac     .service     .USA         0.0000000000
manufac     .service     .TREG        0.0000000000
manufac     .o-cereal    .rdm         206.7314400000
manufac     .o-cereal    .UE          -835.1506400000
manufac     .o-cereal    .USA         -480.2176500000
manufac     .o-cereal    .TREG        0.0000000000
manufac     .o-culture   .rdm         1719.9942000000
manufac     .o-culture   .UE          1802.4281800000
manufac     .o-culture   .USA         -0.3719470000
manufac     .o-culture   .TREG        0.0000000000
manufac     .o-animals   .rdm         2162.2680300000
manufac     .o-animals   .UE          1708.2179000000
manufac     .o-animals   .USA         -29.1338960000
manufac     .o-animals   .TREG        0.0000000000
service     .wheat       .rdm         -157.7276820000
service     .wheat       .UE          -389.7715939000
service     .wheat       .USA         -125.2048960000
service     .wheat       .TREG        0.0000000000
service     .oilseeds    .rdm         -27.1822513000
service     .oilseeds    .UE          -369.1811295000
service     .oilseeds    .USA         -185.1072626000
service     .oilseeds    .TREG        0.0000000000
service     .sugar       .rdm         -29.1635385000
service     .sugar       .UE          -9.5104109000
service     .sugar       .USA         -22.0088954100
service     .sugar       .TREG        0.0000000000
service     .lvstock     .rdm         -76.9792500000
service     .lvstock     .UE          -179.8163750000
service     .lvstock     .USA         -245.4185490000
service     .lvstock     .TREG        0.0000000000
service     .milk        .rdm         -219.2174090000
service     .milk        .UE          -392.9319190000
service     .milk        .USA         -118.1829810000
service     .milk        .TREG        0.0000000000
service     .forest      .rdm         0.0002140000
service     .forest      .UE          0.0000000000
service     .forest      .USA         0.0000000000
service     .forest      .TREG        0.0000000000
service     .ressource   .rdm         0.1060000000
service     .ressource   .UE          0.0000000000
service     .ressource   .USA         0.0000000000
service     .ressource   .TREG        0.0000000000
service     .foodind1    .rdm         -0.0017800000
service     .foodind1    .UE          0.0020000000
service     .foodind1    .USA         -0.0009700000
service     .foodind1    .TREG        0.0000000000
service     .foodind2    .rdm         0.0001830000
service     .foodind2    .UE          0.0000000000
service     .foodind2    .USA         0.0000000000
service     .foodind2    .TREG        0.0000000000
service     .foodind3    .rdm         0.0008240000
service     .foodind3    .UE          0.0000000000
service     .foodind3    .USA         0.0000000000
service     .foodind3    .TREG        0.0000000000
service     .foodind4    .rdm         0.0198800000
service     .foodind4    .UE          0.0078000000
service     .foodind4    .USA         0.0000000000
service     .foodind4    .TREG        0.0000000000
service     .wood        .rdm         0.0007300000
service     .wood        .UE          0.0000000000
service     .wood        .USA         0.0000000000
service     .wood        .TREG        0.0000000000
service     .manufac     .rdm         0.5752999999
service     .manufac     .UE          -0.0620000000
service     .manufac     .USA         0.0630000000
service     .manufac     .TREG        0.0000000000
service     .service     .rdm         0.1090000000
service     .service     .UE          0.0620000000
service     .service     .USA         0.2500000000
service     .service     .TREG        0.0000000000
service     .o-cereal    .rdm         -406.4645610000
service     .o-cereal    .UE          -574.3221790000
service     .o-cereal    .USA         -510.7718360000
service     .o-cereal    .TREG        0.0000000000
service     .o-culture   .rdm         -65.5864100000
service     .o-culture   .UE          0.0010000000
service     .o-culture   .USA         -1.3969160000
service     .o-culture   .TREG        0.0000000000
service     .o-animals   .rdm         -52.9784300000
service     .o-animals   .UE          -36.7199250000
service     .o-animals   .USA         -103.4662590000
service     .o-animals   .TREG        0.0000000000
o-cereal    .wheat       .rdm         -4.9888035000
o-cereal    .wheat       .UE          -12.0454981900
o-cereal    .wheat       .USA         0.0000000000
o-cereal    .wheat       .TREG        0.0000000000
o-cereal    .oilseeds    .rdm         -2.3089737000
o-cereal    .oilseeds    .UE          -3.8995647500
o-cereal    .oilseeds    .USA         0.0000000000
o-cereal    .oilseeds    .TREG        0.0000000000
o-cereal    .sugar       .rdm         -0.0282190900
o-cereal    .sugar       .UE          -0.1058479180
o-cereal    .sugar       .USA         0.0000000000
o-cereal    .sugar       .TREG        0.0000000000
o-cereal    .lvstock     .rdm         -117.8497300000
o-cereal    .lvstock     .UE          -39.5991432000
o-cereal    .lvstock     .USA         -389.9252640000
o-cereal    .lvstock     .TREG        0.0000000000
o-cereal    .milk        .rdm         -153.0456470000
o-cereal    .milk        .UE          -104.3052881000
o-cereal    .milk        .USA         -209.6020470000
o-cereal    .milk        .TREG        0.0000000000
o-cereal    .forest      .rdm         0.0000000000
o-cereal    .forest      .UE          0.0000000000
o-cereal    .forest      .USA         0.0000000000
o-cereal    .forest      .TREG        0.0000000000
o-cereal    .ressource   .rdm         0.0000188000
o-cereal    .ressource   .UE          0.0000000000
o-cereal    .ressource   .USA         0.0000000000
o-cereal    .ressource   .TREG        0.0000000000
o-cereal    .foodind1    .rdm         0.0000610000
o-cereal    .foodind1    .UE          0.0000000000
o-cereal    .foodind1    .USA         0.0000000000
o-cereal    .foodind1    .TREG        0.0000000000
o-cereal    .foodind2    .rdm         -0.0000234000
o-cereal    .foodind2    .UE          0.0000000000
o-cereal    .foodind2    .USA         0.0000000000
o-cereal    .foodind2    .TREG        0.0000000000
o-cereal    .foodind3    .rdm         0.0023780000
o-cereal    .foodind3    .UE          0.0000000000
o-cereal    .foodind3    .USA         0.0000000000
o-cereal    .foodind3    .TREG        0.0000000000
o-cereal    .foodind4    .rdm         0.0383000000
o-cereal    .foodind4    .UE          0.0000000000
o-cereal    .foodind4    .USA         0.0009800000
o-cereal    .foodind4    .TREG        0.0000000000
o-cereal    .wood        .rdm         0.0000000000
o-cereal    .wood        .UE          0.0000000000
o-cereal    .wood        .USA         0.0000000000
o-cereal    .wood        .TREG        0.0000000000
o-cereal    .manufac     .rdm         0.0007960000
o-cereal    .manufac     .UE          0.0000150000
o-cereal    .manufac     .USA         0.0000000000
o-cereal    .manufac     .TREG        0.0000000000
o-cereal    .service     .rdm         0.0000000000
o-cereal    .service     .UE          0.0000150000
o-cereal    .service     .USA         0.0000000000
o-cereal    .service     .TREG        0.0000000000
o-cereal    .o-cereal    .rdm         -76.6720930000
o-cereal    .o-cereal    .UE          -280.4976800000
o-cereal    .o-cereal    .USA         -36.0090632000
o-cereal    .o-cereal    .TREG        0.0000000000
o-cereal    .o-culture   .rdm         -1.6499290000
o-cereal    .o-culture   .UE          0.0000038000
o-cereal    .o-culture   .USA         -0.2908296210
o-cereal    .o-culture   .TREG        0.0000000000
o-cereal    .o-animals   .rdm         -56.8252760000
o-cereal    .o-animals   .UE          -25.8304433000
o-cereal    .o-animals   .USA         -22.0250448000
o-cereal    .o-animals   .TREG        0.0000000000
o-culture   .wheat       .rdm         -19.7604366000
o-culture   .wheat       .UE          -12.4151306000
o-culture   .wheat       .USA         0.0000000000
o-culture   .wheat       .TREG        0.0000000000
o-culture   .oilseeds    .rdm         -1.9625477000
o-culture   .oilseeds    .UE          -5.5691872000
o-culture   .oilseeds    .USA         0.0000000000
o-culture   .oilseeds    .TREG        0.0000000000
o-culture   .sugar       .rdm         -2.9486277000
o-culture   .sugar       .UE          -0.0695152300
o-culture   .sugar       .USA         0.0000000000
o-culture   .sugar       .TREG        0.0000000000
o-culture   .lvstock     .rdm         -82.4024310000
o-culture   .lvstock     .UE          -21.3503120000
o-culture   .lvstock     .USA         -0.3578150200
o-culture   .lvstock     .TREG        0.0000000000
o-culture   .milk        .rdm         -222.9597660000
o-culture   .milk        .UE          -49.3991250000
o-culture   .milk        .USA         0.0000000000
o-culture   .milk        .TREG        0.0000000000
o-culture   .forest      .rdm         0.0000000000
o-culture   .forest      .UE          0.0000000000
o-culture   .forest      .USA         0.0000000000
o-culture   .forest      .TREG        0.0000000000
o-culture   .ressource   .rdm         0.0000150000
o-culture   .ressource   .UE          0.0000000000
o-culture   .ressource   .USA         0.0000076000
o-culture   .ressource   .TREG        0.0000000000
o-culture   .foodind1    .rdm         -0.0002400000
o-culture   .foodind1    .UE          0.0000000000
o-culture   .foodind1    .USA         0.0000000000
o-culture   .foodind1    .TREG        0.0000000000
o-culture   .foodind2    .rdm         -0.0001200000
o-culture   .foodind2    .UE          0.0000000000
o-culture   .foodind2    .USA         0.0000000000
o-culture   .foodind2    .TREG        0.0000000000
o-culture   .foodind3    .rdm         0.0004900000
o-culture   .foodind3    .UE          0.0000000000
o-culture   .foodind3    .USA         0.0000000000
o-culture   .foodind3    .TREG        0.0000000000
o-culture   .foodind4    .rdm         0.0010000000
o-culture   .foodind4    .UE          0.0020000000
o-culture   .foodind4    .USA         -0.0010000000
o-culture   .foodind4    .TREG        0.0000000000
o-culture   .wood        .rdm         0.0000080000
o-culture   .wood        .UE          0.0000000000
o-culture   .wood        .USA         0.0000000000
o-culture   .wood        .TREG        0.0000000000
o-culture   .manufac     .rdm         0.0127800000
o-culture   .manufac     .UE          0.0000000000
o-culture   .manufac     .USA         -0.0009800000
o-culture   .manufac     .TREG        0.0000000000
o-culture   .service     .rdm         0.0000000000
o-culture   .service     .UE          0.0006100000
o-culture   .service     .USA         0.0000000000
o-culture   .service     .TREG        0.0000000000
o-culture   .o-cereal    .rdm         -116.0839200000
o-culture   .o-cereal    .UE          -7.3672255580
o-culture   .o-cereal    .USA         -20.2320250000
o-culture   .o-cereal    .TREG        0.0000000000
o-culture   .o-culture   .rdm         -6.1801900000
o-culture   .o-culture   .UE          -0.0001200000
o-culture   .o-culture   .USA         -0.0968030000
o-culture   .o-culture   .TREG        0.0000000000
o-culture   .o-animals   .rdm         -55.2216860000
o-culture   .o-animals   .UE          -6.5750400000
o-culture   .o-animals   .USA         -0.0851320000
o-culture   .o-animals   .TREG        0.0000000000
o-animals   .wheat       .rdm         -8.7295412600
o-animals   .wheat       .UE          -12.1093054100
o-animals   .wheat       .USA         -0.0951324700
o-animals   .wheat       .TREG        0.0000000000
o-animals   .oilseeds    .rdm         -1.6461314400
o-animals   .oilseeds    .UE          -4.1047284700
o-animals   .oilseeds    .USA         -0.1050955994
o-animals   .oilseeds    .TREG        0.0000000000
o-animals   .sugar       .rdm         -1.2104465500
o-animals   .sugar       .UE          -0.1383385480
o-animals   .sugar       .USA         0.0000000000
o-animals   .sugar       .TREG        0.0000000000
o-animals   .lvstock     .rdm         -2.9790131000
o-animals   .lvstock     .UE          -8.4011348000
o-animals   .lvstock     .USA         0.0000000000
o-animals   .lvstock     .TREG        0.0000000000
o-animals   .milk        .rdm         -10.0416412000
o-animals   .milk        .UE          -9.2703284000
o-animals   .milk        .USA         0.0000000000
o-animals   .milk        .TREG        0.0000000000
o-animals   .forest      .rdm         0.0000000000
o-animals   .forest      .UE          0.0000000000
o-animals   .forest      .USA         0.0000000000
o-animals   .forest      .TREG        0.0000000000
o-animals   .ressource   .rdm         0.0000038000
o-animals   .ressource   .UE          0.0000004800
o-animals   .ressource   .USA         0.0000000000
o-animals   .ressource   .TREG        0.0000000000
o-animals   .foodind1    .rdm         -0.0039000000
o-animals   .foodind1    .UE          0.0000000000
o-animals   .foodind1    .USA         -0.0010000000
o-animals   .foodind1    .TREG        0.0000000000
o-animals   .foodind2    .rdm         0.0000000000
o-animals   .foodind2    .UE          0.0000000000
o-animals   .foodind2    .USA         0.0000000000
o-animals   .foodind2    .TREG        0.0000000000
o-animals   .foodind3    .rdm         0.0001221000
o-animals   .foodind3    .UE          0.0000000000
o-animals   .foodind3    .USA         0.0000000000
o-animals   .foodind3    .TREG        0.0000000000
o-animals   .foodind4    .rdm         -0.0004800000
o-animals   .foodind4    .UE          0.0000000000
o-animals   .foodind4    .USA         0.0001300000
o-animals   .foodind4    .TREG        0.0000000000
o-animals   .wood        .rdm         0.0000000000
o-animals   .wood        .UE          0.0000000000
o-animals   .wood        .USA         0.0000000000
o-animals   .wood        .TREG        0.0000000000
o-animals   .manufac     .rdm         0.0009800000
o-animals   .manufac     .UE          0.0000000000
o-animals   .manufac     .USA         0.0000610000
o-animals   .manufac     .TREG        0.0000000000
o-animals   .service     .rdm         0.0024200000
o-animals   .service     .UE          -0.0004900000
o-animals   .service     .USA         -0.0001200000
o-animals   .service     .TREG        0.0000000000
o-animals   .o-cereal    .rdm         -9.7887077000
o-animals   .o-cereal    .UE          -8.0651412800
o-animals   .o-cereal    .USA         -0.0046302982
o-animals   .o-cereal    .TREG        0.0000000000
o-animals   .o-culture   .rdm         -3.1922600000
o-animals   .o-culture   .UE          -0.0000160000
o-animals   .o-culture   .USA         0.0000000000
o-animals   .o-culture   .TREG        0.0000000000
o-animals   .o-animals   .rdm         -7.5868240000
o-animals   .o-animals   .UE          -6.7758800000
o-animals   .o-animals   .USA         -5.5437893000
o-animals   .o-animals   .TREG        0.0000000000
/;

$onlisting
Parameter CONT(I,H,RRTOT) /
$offlisting
wheat       .rich        .rdm         -349.2907207880
wheat       .rich        .UE          1.3932040817
wheat       .rich        .USA         0.0000000000
wheat       .rich        .TREG        0.0000000000
wheat       .poor        .rdm         -282.3144492120
wheat       .poor        .UE          1.0587918183
wheat       .poor        .USA         0.0000000000
wheat       .poor        .TREG        0.0000000000
oilseeds    .rich        .rdm         42.2422081536
oilseeds    .rich        .UE          56.1102825138
oilseeds    .rich        .USA         0.0000000000
oilseeds    .rich        .TREG        0.0000000000
oilseeds    .poor        .rdm         34.1422918464
oilseeds    .poor        .UE          42.6420714862
oilseeds    .poor        .USA         0.0000000000
oilseeds    .poor        .TREG        0.0000000000
sugar       .rich        .rdm         32.9811531019
sugar       .rich        .UE          19.4184768124
sugar       .rich        .USA         0.0000000000
sugar       .rich        .TREG        0.0000000000
sugar       .poor        .rdm         26.6570381581
sugar       .poor        .UE          14.7574390876
sugar       .poor        .USA         0.0000000000
sugar       .poor        .TREG        0.0000000000
lvstock     .rich        .rdm         131.8388333476
lvstock     .rich        .UE          171.8171056724
lvstock     .rich        .USA         0.0000000000
lvstock     .rich        .TREG        0.0000000000
lvstock     .poor        .rdm         106.5588216524
lvstock     .poor        .UE          130.5756623276
lvstock     .poor        .USA         0.0000000000
lvstock     .poor        .TREG        0.0000000000
milk        .rich        .rdm         115.9142205555
milk        .rich        .UE          217.9632876959
milk        .rich        .USA         0.0000000000
milk        .rich        .TREG        0.0000000000
milk        .poor        .rdm         93.6877431445
milk        .poor        .UE          165.6453270041
milk        .poor        .USA         0.0000000000
milk        .poor        .TREG        0.0000000000
forest      .rich        .rdm         148.5258192689
forest      .rich        .UE          122.9790276651
forest      .rich        .USA         0.0000000000
forest      .rich        .TREG        0.0000000000
forest      .poor        .rdm         120.0460887311
forest      .poor        .UE          93.4602403349
forest      .poor        .USA         0.0000000000
forest      .poor        .TREG        0.0000000000
ressource   .rich        .rdm         5346.7563716634
ressource   .rich        .UE          16310.5892241454
ressource   .rich        .USA         0.0000000000
ressource   .rich        .TREG        0.0000000000
ressource   .poor        .rdm         4321.5192683366
ressource   .poor        .UE          12395.5410758546
ressource   .poor        .USA         0.0000000000
ressource   .poor        .TREG        0.0000000000
foodind1    .rich        .rdm         4445.3152758206
foodind1    .rich        .UE          4216.4750549431
foodind1    .rich        .USA         0.0000000000
foodind1    .rich        .TREG        0.0000000000
foodind1    .poor        .rdm         3592.9289241794
foodind1    .poor        .UE          3204.3900450569
foodind1    .poor        .USA         0.0000000000
foodind1    .poor        .TREG        0.0000000000
foodind2    .rich        .rdm         2021.5924251470
foodind2    .rich        .UE          2983.4244821041
foodind2    .rich        .USA         0.0000000000
foodind2    .rich        .TREG        0.0000000000
foodind2    .poor        .rdm         1633.9533748530
foodind2    .poor        .UE          2267.3099178959
foodind2    .poor        .USA         0.0000000000
foodind2    .poor        .TREG        0.0000000000
foodind3    .rich        .rdm         769.4186623944
foodind3    .rich        .UE          304.1717522466
foodind3    .rich        .USA         0.0000000000
foodind3    .rich        .TREG        0.0000000000
foodind3    .poor        .rdm         621.8831276056
foodind3    .poor        .UE          231.1610817534
foodind3    .poor        .USA         0.0000000000
foodind3    .poor        .TREG        0.0000000000
foodind4    .rich        .rdm         29846.5776567752
foodind4    .rich        .UE          10000.7315346337
foodind4    .rich        .USA         0.0000000000
foodind4    .rich        .TREG        0.0000000000
foodind4    .poor        .rdm         24123.5155432249
foodind4    .poor        .UE          7600.2452653663
foodind4    .poor        .USA         0.0000000000
foodind4    .poor        .TREG        0.0000000000
wood        .rich        .rdm         1731.4840254006
wood        .rich        .UE          2455.8461351094
wood        .rich        .USA         0.0000000000
wood        .rich        .TREG        0.0000000000
wood        .poor        .rdm         1399.4730745994
wood        .poor        .UE          1866.3667648906
wood        .poor        .USA         0.0000000000
wood        .poor        .TREG        0.0000000000
manufac     .rich        .rdm         88116.0688273947
manufac     .rich        .UE          110876.8685811972
manufac     .rich        .USA         -16.0065030907
manufac     .rich        .TREG        0.0000000000
manufac     .poor        .rdm         71219.8691726052
manufac     .poor        .UE          84262.9754188028
manufac     .poor        .USA         -13.8374969093
manufac     .poor        .TREG        0.0000000000
service     .rich        .rdm         53261.4477106955
service     .rich        .UE          98983.3745442850
service     .rich        .USA         0.0000000000
service     .rich        .TREG        0.0000000000
service     .poor        .rdm         43048.5992893045
service     .poor        .UE          75224.2894557149
service     .poor        .USA         0.0000000000
service     .poor        .TREG        0.0000000000
o-cereal    .rich        .rdm         122.7745119410
o-cereal    .rich        .UE          19.4624265086
o-cereal    .rich        .USA         0.0000000000
o-cereal    .rich        .TREG        0.0000000000
o-cereal    .poor        .rdm         99.2325780590
o-cereal    .poor        .UE          14.7908394914
o-cereal    .poor        .USA         0.0000000000
o-cereal    .poor        .TREG        0.0000000000
o-culture   .rich        .rdm         2034.5110988427
o-culture   .rich        .UE          2459.2275584352
o-culture   .rich        .USA         0.0000000000
o-culture   .rich        .TREG        0.0000000000
o-culture   .poor        .rdm         1644.3949011573
o-culture   .poor        .UE          1868.9365415647
o-culture   .poor        .USA         0.0000000000
o-culture   .poor        .TREG        0.0000000000
o-animals   .rich        .rdm         527.1633246103
o-animals   .rich        .UE          491.3626167993
o-animals   .rich        .USA         0.0000000000
o-animals   .rich        .TREG        0.0000000000
o-animals   .poor        .rdm         426.0800953897
o-animals   .poor        .UE          373.4203232007
o-animals   .poor        .USA         0.0000000000
o-animals   .poor        .TREG        0.0000000000
/;

$onlisting
Parameter CONGT(I,RRTOT) /
$offlisting
wheat       .rdm         0.0194700000
wheat       .UE          0.0000000000
wheat       .USA         0.0000000000
wheat       .TREG        0.0000000000
oilseeds    .rdm         0.0663994400
oilseeds    .UE          0.0000000000
oilseeds    .USA         0.0000000000
oilseeds    .TREG        0.0000000000
sugar       .rdm         0.0342607681
sugar       .UE          0.0000000000
sugar       .USA         0.0000000000
sugar       .TREG        0.0000000000
lvstock     .rdm         0.0079585700
lvstock     .UE          0.0000000000
lvstock     .USA         0.0000000000
lvstock     .TREG        0.0000000000
milk        .rdm         0.1443470800
milk        .UE          0.0000000000
milk        .USA         0.0000000000
milk        .TREG        0.0000000000
forest      .rdm         3.2655000000
forest      .UE          0.0000000000
forest      .USA         0.0000000000
forest      .TREG        0.0000000000
ressource   .rdm         29.4974582000
ressource   .UE          0.0000000000
ressource   .USA         0.0000000000
ressource   .TREG        0.0000000000
foodind1    .rdm         56.0275570000
foodind1    .UE          0.0000000000
foodind1    .USA         0.0000000000
foodind1    .TREG        0.0000000000
foodind2    .rdm         4.1884529000
foodind2    .UE          0.0000000000
foodind2    .USA         0.0000000000
foodind2    .TREG        0.0000000000
foodind3    .rdm         1.2482261000
foodind3    .UE          0.0000000000
foodind3    .USA         0.0000000000
foodind3    .TREG        0.0000000000
foodind4    .rdm         156.9251110000
foodind4    .UE          0.0000000000
foodind4    .USA         0.0000000000
foodind4    .TREG        0.0000000000
wood        .rdm         3.4155770000
wood        .UE          0.0000000000
wood        .USA         0.0000000000
wood        .TREG        0.0000000000
manufac     .rdm         682.5330000000
manufac     .UE          0.0000000000
manufac     .USA         0.0000000000
manufac     .TREG        0.0000000000
service     .rdm         5304.7734000000
service     .UE          0.0000000000
service     .USA         0.0000000000
service     .TREG        0.0000000000
o-cereal    .rdm         0.0114140000
o-cereal    .UE          0.0000000000
o-cereal    .USA         0.0000000000
o-cereal    .TREG        0.0000000000
o-culture   .rdm         0.5856960000
o-culture   .UE          0.0000000000
o-culture   .USA         0.0000000000
o-culture   .TREG        0.0000000000
o-animals   .rdm         1.5113926400
o-animals   .UE          0.0000000000
o-animals   .USA         0.0000000000
o-animals   .TREG        0.0000000000
/;

$onlisting
Parameter INPIT_MM(I,RRTOT) /
$offlisting
wheat       .rdm         0.8505260000
wheat       .UE          0.0000000000
wheat       .USA         0.0000000000
wheat       .TREG        0.0000000000
oilseeds    .rdm         -0.0195460000
oilseeds    .UE          0.0000000000
oilseeds    .USA         0.0000000000
oilseeds    .TREG        0.0000000000
sugar       .rdm         -0.3310563380
sugar       .UE          0.3150672900
sugar       .USA         0.0000000000
sugar       .TREG        0.0000000000
lvstock     .rdm         1.7385430000
lvstock     .UE          0.6370926000
lvstock     .USA         0.0000000000
lvstock     .TREG        0.0000000000
milk        .rdm         20.4576384000
milk        .UE          1.9123343880
milk        .USA         0.0000000000
milk        .TREG        0.0000000000
forest      .rdm         0.6624140000
forest      .UE          66.4636690000
forest      .USA         0.0000000000
forest      .TREG        0.0000000000
ressource   .rdm         1.7793580000
ressource   .UE          7.5218563600
ressource   .USA         0.0000000000
ressource   .TREG        0.0000000000
foodind1    .rdm         1.8938065000
foodind1    .UE          0.0000000000
foodind1    .USA         0.0000000000
foodind1    .TREG        0.0000000000
foodind2    .rdm         0.3220708000
foodind2    .UE          0.0000000000
foodind2    .USA         0.0000000000
foodind2    .TREG        0.0000000000
foodind3    .rdm         1.0332947000
foodind3    .UE          0.4195327700
foodind3    .USA         0.0000000000
foodind3    .TREG        0.0000000000
foodind4    .rdm         5.9342650000
foodind4    .UE          0.9006538000
foodind4    .USA         0.0000000000
foodind4    .TREG        0.0000000000
wood        .rdm         548.5846900000
wood        .UE          536.2885800000
wood        .USA         0.0000000000
wood        .TREG        0.0000000000
manufac     .rdm         72720.6560000000
manufac     .UE          69924.6920000000
manufac     .USA         0.0000000000
manufac     .TREG        0.0000000000
service     .rdm         4883.1721000000
service     .UE          7465.2169100000
service     .USA         0.0000000000
service     .TREG        0.0000000000
o-cereal    .rdm         42.6896430000
o-cereal    .UE          0.0000000000
o-cereal    .USA         0.0000000000
o-cereal    .TREG        0.0000000000
o-culture   .rdm         41.4227890000
o-culture   .UE          31.1783786000
o-culture   .USA         0.0000000000
o-culture   .TREG        0.0000000000
o-animals   .rdm         10.3989920000
o-animals   .UE          30.3723600000
o-animals   .USA         0.0000000000
o-animals   .TREG        0.0000000000
/;

$onlisting
Parameter TAXC_MM(I,RRTOT) /
$offlisting
wheat       .rdm         -1740.0272990230
wheat       .UE          -594.5677758071
wheat       .USA         -813.6417186446
wheat       .TREG        0.0000000000
oilseeds    .rdm         -49.1866467730
oilseeds    .UE          -74.2306883883
oilseeds    .USA         -1029.4003334334
oilseeds    .TREG        0.0000000000
sugar       .rdm         -203.0429953228
sugar       .UE          3.6507777109
sugar       .USA         -23.4217218211
sugar       .TREG        0.0000000000
lvstock     .rdm         194.3479875428
lvstock     .UE          -35.0352465058
lvstock     .USA         -746.1268004963
lvstock     .TREG        0.0000000000
milk        .rdm         -978.3012447080
milk        .UE          -81.1293141544
milk        .USA         -164.0075392895
milk        .TREG        0.0000000000
forest      .rdm         1608.8817278506
forest      .UE          -248.5620006506
forest      .USA         -0.0005114440
forest      .TREG        0.0000000000
ressource   .rdm         61552.4706006479
ressource   .UE          53244.5369875505
ressource   .USA         -51.2946431457
ressource   .TREG        0.0000000000
foodind1    .rdm         8375.5512812380
foodind1    .UE          6841.5152556702
foodind1    .USA         -9.2890685211
foodind1    .TREG        0.0000000000
foodind2    .rdm         2626.4537507658
foodind2    .UE          3870.4648118498
foodind2    .USA         -132.7551989816
foodind2    .TREG        0.0000000000
foodind3    .rdm         2387.3320137570
foodind3    .UE          -376.2706175833
foodind3    .USA         -4.2828206441
foodind3    .TREG        0.0000000000
foodind4    .rdm         127943.2476987198
foodind4    .UE          31351.3218616700
foodind4    .USA         -449.6205649293
foodind4    .TREG        0.0000000000
wood        .rdm         7729.3626816713
wood        .UE          5728.9206298790
wood        .USA         -1.7759474917
wood        .TREG        0.0000000000
manufac     .rdm         595662.0130001509
manufac     .UE          417925.9908982631
manufac     .USA         -867.3961184438
manufac     .TREG        0.0000000000
service     .rdm         467632.1704746120
service     .UE          318273.7458560894
service     .USA         -1312.0613596847
service     .TREG        0.0000000000
o-cereal    .rdm         -883.9767941570
o-cereal    .UE          -764.8277177451
o-cereal    .USA         -3565.3528721604
o-cereal    .TREG        0.0000000000
o-culture   .rdm         6216.4431896651
o-culture   .UE          4227.5548081687
o-culture   .USA         -23.5126883591
o-culture   .TREG        0.0000000000
o-animals   .rdm         4080.4392526330
o-animals   .UE          -705.1516403720
o-animals   .USA         -174.8432423996
o-animals   .TREG        0.0000000000
/;



$onlisting
Parameter TAXY_MM(F,RRTOT) /
$offlisting
Land        .rdm         2876.8901142449
Land        .UE          1673.3256355889
Land        .USA         4105.1747677295
Land        .TREG        0.0000000000
Capital     .rdm         62333.2432858167
Capital     .UE          270069.2060576492
Capital     .USA         445032.1273532768
Capital     .TREG        0.0000000000
labunsk     .rdm         51370.2138971774
labunsk     .UE          203252.9099512657
labunsk     .USA         429042.2672046053
labunsk     .TREG        0.0000000000
labskil     .rdm         24725.2108874788
labskil     .UE          135185.5662898392
labskil     .USA         304588.0604981415
labskil     .TREG        0.0000000000
nat-ress    .rdm         2040.0668446774
nat-ress    .UE          1719.3313031633
nat-ress    .USA         3666.1893775236
nat-ress    .TREG        0.0000000000
/;











$onlisting
Parameter CWB(RRTOT) /
$offlisting
rdm         0.0000000000
UE          0.0000000000
USA         0.0000000000
TREG        0.0000000000
/;

$onlisting
Parameter WPB(RRTOT) /
$offlisting
rdm         40344472.0000000000
UE          23652846.0000000000
USA         18169864.0000000000
TREG        0.0000000000
/;

$onlisting
Parameter WGB(rrtot,rrtot2) /
$offlisting
rdm         .rdm         0.0000000000
rdm         .UE          0.0000000000
rdm         .USA         0.0000000000
rdm         .TREG        0.0000000000
UE          .rdm         0.0000000000
UE          .UE          0.0000000000
UE          .USA         0.0000000000
UE          .TREG        0.0000000000
USA         .rdm         0.0000000000
USA         .UE          0.0000000000
USA         .USA         0.0000000000
USA         .TREG        0.0000000000
TREG        .rdm         0.0000000000
TREG        .UE          0.0000000000
TREG        .USA         0.0000000000
TREG        .TREG        0.0000000000
/;


$onlisting
Parameter CGE(rrtot) /
$offlisting
rdm         0.0000000000
UE          0.0000000000
USA         0.0000000000
TREG        0.0000000000
/;

$onlisting
Parameter CWE(RRTOT) /
$offlisting
rdm         0.0000000000
UE          0.0000000000
USA         0.0000000000
TREG        0.0000000000
/;

$onlisting
Parameter CPE(RRTOT) /
$offlisting
rdm         42091345.6554841900
UE          24194260.4658215000
USA         18841437.7388821900
TREG        0.0000000000
/;

$onlisting
Parameter WPE(RRTOT) /
$offlisting
rdm         42149019.4160069000
UE          24287021.5561468900
USA         18691002.8880340900
TREG        0.0000000000
/;

$onlisting
Parameter WGE(rrtot) /
$offlisting
rdm         0.0000000000
UE          0.0000000000
USA         0.0000000000
TREG        0.0000000000
/;

$onlisting
Parameter WWE(RRTOT,RRTOT2) /
$offlisting
rdm         .rdm         0.0000000000
rdm         .UE          -67522.8247776400
rdm         .USA         147940.2666176712
rdm         .TREG        -22743.6813173224
UE          .rdm         67522.8247776400
UE          .UE          0.0000000000
UE          .USA         -11521.5844743319
UE          .TREG        36759.8500220888
USA         .rdm         -147940.2666176712
USA         .UE          11521.5844743319
USA         .USA         0.0000000000
USA         .TREG        -14016.1687047664
TREG        .rdm         22743.6813173224
TREG        .UE          -36759.8500220888
TREG        .USA         14016.1687047664
TREG        .TREG        0.0000000000
/;

$onlisting
Parameter TRNGH_MM(H,RRTOT) /
$offlisting
rich        .rdm         0.0000000000
rich        .UE          0.0000000000
rich        .USA         0.0000000000
rich        .TREG        0.0000000000
poor        .rdm         0.0000000000
poor        .UE          0.0000000000
poor        .USA         0.0000000000
poor        .TREG        0.0000000000
/;
* --- end base98-17x3bis.gms
*=============  data file assignement,parameters ansd initial data computation
pinp(i,r)=1;
* recall : pinp(i,r)     Input prices
pexp(i,r)=1;
* recall : pexp , expected prices
pfactor0(f,i,r)=zz("pfactor0",i)    ;
* copied from SAM data
lambda0(f,i,r)=  0  ;
* recall : lambda = shadow price of factor when factor price exogenous
* Not in use presently
*  initialisation of a parameter which will given another value latter on
ert_1(r)= 1;
* recall : ert_1 =  Exchange rates  previous year

rhoc(i,r)     = (1/zz("rhoc",i))$(zz("rhoc",i) ne 0) - 1 ;
*recall : rhoc(i,r)     Armington function exponent
* zz : table of miscellanous coefficients

rhoco(i,r)=  (1/zz("rhoco",i))$(zz("rhoco",i) ne 0) - 1;
rhop(i,r)=  (1/zz("rhop",i))$(zz("rhoc",i) ne 0)-1;
rhoc(asec,r)     = (1/(3.5*zz("rhoc",asec)))$(zz("rhoc",asec) ne 0) - 1 ;

*recall: asec(i)    agricultural sectors
rhoco(asec,r)=  (1/(3.5*zz("rhoco",asec)))$(zz("rhoco",asec) ne 0) - 1;

rhoprod(i,r)=  (1/zz("rhoprod",i))$(zz("rhoprod",i) ne 0)-1;
* these are production and armington function elasticity of substitution
* parameters , from table zz, miscellaneous coefficients

pd0(i,r)  = zz("pd0",i);
p0(i,r) = 1;
pm0(i,r) =1 ;
pva0(i,r) =1;
* initial prices set to one
savt_1(h,r)=0;
sava(h,r)=0;
* no savings last yr.

*risk coefficient
parameter riskrat(f,i,r)  share of profit attributable to risk bearing ;
riskrat(f,i,r)=0;
*  initial value

* ==========================  Policies

parameter
out_Q(i,j,r)  Total output taxes value as displayed in the original SAM
prim_Q(f,i,r) From factor incomes in case no quotas
inp_Q(i,j,r)  current inputs in production under quotas
out_hQ(i,j,r) Total production value as dispayed in the original SAM
prim_hQ(f,i,r) From factor incomes in case of quotas
inp_hQ(i,j,r)  current inputs for production under quotas

 ;
parameter cofquot(i,r)   shares of production under quotas  ;
cofquot("sugar","UE") = 0.9;
cofquot("milk","UE") = 0.99;

to(i,r)= sum(j,outt(i,j,r))/sum(j,out(i,j,r));
* recall :  to(i,r)       Output tax rates
*           out: Total output  value as displayed in the original SAM
*           outt: corresponding value of taxes
*
pd0(i,r)$pgarant(i,r) = pd0(i,r)*(1+to(i,r));
* recall : pd0 = domestic price
pitvn(i,r)$pinterv(i,r) = pd0(i,r)*(1+to(i,r));
* recall : pitvn(i,r)=Intervention price for minimum guaranteed price commodity
* pinterv is "yes" when intervention takes place
display pitvn,to;
parameter interv0(i,r);
interv0(i,r)$pinterv(i,r)=to(i,r);
* same computation for yr 0
display interv0;
out_hq(i,j,r)$(iq(i,r)) = (1-cofquot(i,r))*out(i,j,r);
out_Q(i,j,r)$(iq(i,r)) =  cofquot(i,r)*out(i,j,r);
prim_hq(f,i,r)$(iq(i,r)) = (1-cofquot(i,r))*prim(f,i,r);
* prim: share of factor incomes derived from quotas rent
* Notice  prim is defined in $ include file
prim_Q(f,i,r)$(iq(i,r)) = cofquot(i,r)*prim(f,i,r);
inp_hq(j,i,r)$(iq(i,r)) = (1-cofquot(i,r))*inp(j,i,r);
inp_Q(j,i,r)$(iq(i,r)) =  cofquot(i,r)*inp(j,i,r);

* as a result of policy rules
* Recall inp_q and inp-hq are current inputs in the case of under quotas
* productions

display pd0,out_Q,inp_Q,prim_Q,out_hQ,inp_hQ,prim_hQ;
xd0(i,r)  = sum(j,out(i,j,r))/pd0(i,r);
xd0(i,r)$pgarant(i,r) = sum(j,out(i,j,r) + Outt(i,j,r))/pd0(i,r);
xd0_Q(i,r)$(iq(i,r))  = sum(j,out_Q(i,j,r))/pd0(i,r);
xd0(i,r)$(iq(i,r))= sum(j,out_hq(i,j,r))/pd0(i,r);
Parameter quota(i,r), P_Q(i,r);
quota(i,r) = xd0_Q(i,r);
* quotas set to production initial value

te(i,r,rr)$(exp(i,rr,r) ne 0)= expt(i,rr,r)/exp(i,rr,r);
* recall : te(i,r,rr) =Export duty rates region r from region rr
* expt defined in $include file = export from rr to r tax included
* exp : id, tax not included
Tmarg(i,r,rr)$(wimp(i,rr,r) ne 0 )=trnsps(i,rr,r)/wimp(i,rr,r);
*trnsps : transportation cost    defined in $include file
* wimp also defined in $include file; world imports
* recall : Tmarg(i,r,rr) = Transportation cost index  for commodity i
* from rr to r

Parameter revquota(f,i,r) income from existing quotas (= rent) ;

revquota(f,i,r) = 0;
revquota("capital", i,r)= prim_Q("capital",i,r)*riskrat("capital",i,r);
revquota("land", i,r)= prim_Q("land",i,r)*riskrat("land",i,r);
revquota("nat-ress", i,r)= prim_Q("nat-ress",i,r)*riskrat("nat-ress",i,r);

parameter txrevquot(i,r);
 txrevquot(i,r)$iq(i,r) =revquota("capital", i,r)/sum(j, out_Q(i,j,r));
display txrevquot;


* ===============================================   Structural parameters

Parameter txrisk(i,r);
txrisk(i,r) =0;
txrisk(asec,r) = 0.4*(prim("capital",asec,r)
                            - 0.04*stcapal(r,asec))/prim("capital",asec,r);
* means that 40% of capital income as displayed in SAM is in fact risk profit
*recall: asec(i)    agricultural sectors
*riskrat("capital",i,r)$(not pgarant(i,r))=txrisk(i,r) ;
riskrat("capital",i,r) =txrisk(i,r) ;

display riskrat;

Parameter Primrisque(i,r) Risk premium for commodity i ;
parameter revrisk(f,i,r) Income from risk premium ;

revrisk(f,i,r) = 0;
* initial value

revrisk("capital", i,r)$(not iq(i,r))=
                             prim("capital",i,r)*riskrat("capital",i,r);
revrisk("land", i,r)$(not iq(i,r))=
                             prim("land",i,r)*riskrat("land",i,r);
revrisk("nat-ress", i,r)$(not iq(i,r))=
                             prim("nat-ress",i,r)*riskrat("nat-ress",i,r);
revrisk("capital", i,r)$(iq(i,r))=
                             prim_HQ("capital",i,r)*riskrat("capital",i,r);
revrisk("land", i,r)$(iq(i,r))=
                             prim_HQ("land",i,r)*riskrat("land",i,r);
revrisk("nat-ress", i,r)$(iq(i,r))=
                             prim_HQ("nat-ress",i,r)*riskrat("nat-ress",i,r);

primrisque(i,r)= sum(f,revrisk(f,i,r))/sum(j,out(i,j,r));
primrisque(i,r)$(iq(i,r))= sum(f,revrisk(f,i,r))/sum(j,out_hq(i,j,r));

* recall: primrisque = risk premium
* Initial value of  risk premium is proportional to factor
display primrisque;

varp(i,r) = 5*(Primrisque(i,r));
* recall: varp =  variance of price; arbitrary initial value: 5* risk premium
revrisk(f,i,r)$(pgarant(i,r) or pinterv(i,r))=0;
* no risk premium with guaranteed or intervention price
parameter varp0(i,r) initial value of price variance ;
varp0(i,r)=varp(i,r);
* set to varp
varp0(i,r)$(pgarant(i,r) or pinterv(i,r))=0.1*varp(i,r);
* residual variance in case of guaranteed or intervention price
display varp;

*=============================
* Risk aversion determination (for alternativre model only ; Not in use
* in present model ):

parameter st0(r)
/
UE       10
USA      10
RDM      10
/  ;

st(r)=st0(r)/2;
* recall :  st(r) = Ratio stock of capital over capital services flow by sector
* ==============================end of endogenous computation of risk aversion


tm(i,r,rr)$(wimp(i,rr,r) ne 0)=tariffs(i,rr,r)/(wimp(i,rr,r) + trnsps(i,rr,r));
* recall:  tm(i,r,rr)    Tax on import by origin
* wimp also defined in $ inlude file; world imports
* tm is computed from original SAM data
to(i,r)$(xd0(i,r) ne 0)= sum(j,outt(i,j,r))/(xd0(i,r)+xd0_Q(i,r));
* reacall:  to(i,r)  =  Output tax rates

ti(i,j,r)$(inp(j,i,r) ne 0)=inpt(j,i,r)/(inp(j,i,r));
* recall ti(i,j,r) = Input tax rates
tc(i,r)$(sum(h,con(i,h,r)) ne 0) =sum(h,cont(i,h,r))/sum(h,con(i,h,r));
* recall: tc(i,r) = consumption taxes
*         con(i,h,r) = value of consumption in SAM;
*         cont(i,h,r) = value of consumption taxes in SAM
tcg(i,r)$(sum(j,cong(j,r)) ne 0)=congt(i,r)/cong(i,r);
* recall: tcg(i,r) = gov. consumption tax
inte0(i,r) =sum(jj,inp(jj,i,r));
* recall:  inte0= Aggregate input demand by prod. i in r yr 0 (No Quot.)
inte0_Q(i,r) =sum(jj,inp_Q(jj,i,r));
* recall : inte_Q=Aggregate input demand by prod. i in r yr 0 (Quot.)
inte0(i,r)$(iq(i,r)) =sum(jj,inp_hQ(jj,i,r));
* just to check; not for any  practical use
io(i,j,r)$(sum(jj,inp(jj,i,r)) ne 0) = inp(j,i,r)/sum(jj,inp(jj,i,r));
* recall : io(i,j,r) : input /output coefficient
cint0(i,j,r) = io(i,j,r)*(inte0(i,r) + inte0_Q(i,r));
* recall:  cint0(i,j,r)= Quantity of commodity i used by activity j
* in country r year 0
pint0(i,r) = sum(j, io(i,j,r)*p0(j,r)*(1+ti(i,j,r)));
* recall : pint0 = initial price of intermediate commodity
parameter verifcint(i,j,r) auxiliary to check cint  ;
verifcint(i,j, r) =  cint0(i,j,r) - io(i,j,r)*( inte0(i,r) + inte0_Q(i,r));
* should be zero if everything correct in reading SAM and computing parameters
display io, cint0, inte0,verifcint;

factor0(f,i,r)= prim(f,i,r)/pfactor0(f,i,r);
* initial factors volume
* prim id defined in $include  file ; recall: share of factor income
* ascribable to quotas rent
xfactor (f,i,r)= prim(f,i,r)/pfactor0(f,i,r);

factor0_Q(f,i,r)$(iq(i,r)) = prim_Q(f,i,r)/pfactor0(f,i,r);
factor0(f,i,r)$(iq(i,r)) = prim_hQ(f,i,r)/pfactor0(f,i,r);
xfactor (f,i,r)$(iq(i,r))= (prim_hq(f,i,r)+prim_Q(f,i,r))/pfactor0(f,i,r);
* volume of factors available

display factor0;
*
pfactor0(f,i,r)=1;
pfactor0('capital',i,r)= pfactor0("capital",i,r)*(1-riskrat("capital",i,r));
* initial value of factor price net of risk premium

display pfactor0;

parameter tfac(f,i,r) tax on factor (notice t instead of  T)  ;
tfac(f,i,r)$((factor0(f,i,r) +factor0_Q(f,i,r)) ne 0) =
           primt(f,i,r)/(pfactor0(f,i,r)*(factor0(f,i,r) +factor0_Q(f,i,r)));
tfac(f,i,r)$(prim(f,i,r) ne 0) = primt(f,i,r)/prim(f,i,r);
* tf and taxy  defined by $ include files ?
tf(f,r)=taxy(f,r)/sum(i,pfactor0(f,i,r)*(factor0(f,i,r) +factor0_Q(f,i,r)));
tf(f,r)=taxy(f,r)/sum(i,prim(f,i,r));
parameter veritax(r), veritax2(i,r) for auxilliary checking  ;
veritax(r) =
             sum((i,f), prim(f,i,r)) - sum(f, taxy(f,r))
             - sum((i,h), con(i,h,r) + cont(i,h,r))
             - sum(h,dephh(h,r)+savp(h,r));
veritax2(i,r) = sum(j, inp(j,i,r) +inpt(j,i,r) )
                   + sum(f, prim(f,i,r) + primt(f,i,r))
                    - sum(j,out(i,j,r) +outt(i,j,r));
veritax2(i,r) = sum(jj,out(i,jj,r)+ outt(i,jj,r))
                    - sum(j,inpt(j,i,r)+ inp(j,i,r))
                         -sum(f,prim(f,i,r)+primt(f,i,r));
veritax2(i,r) = sum(jj,outt(i,jj,r))
                 + sum(f,primt(f,i,r))
                     + sum(jj,inpt(i,jj,r));
* check of government revenue

display veritax, veritax2, tfac, tf;


display tf;

va0(i,r) = sum(f,pfactor0(f,i,r)*(1+tfac(f,i,r))*factor0(f,i,r));
va0_Q(i,r) = sum(f,pfactor0(f,i,r)*(1+tfac(f,i,r)) *factor0_Q(f,i,r));
* recall : va0 initila value for variable VA, added value.
*
deltap(i,r) = pint0(i,r)/pva0(i,r)*(inte0(i,r)/va0(i,r))
     **(1+rhoprod(i,r)) ;
deltap(i,r) = deltap(i,r)/(1+deltap(i,r)) ;
* implicit determination of armington  function parameter deltap
display deltap, inte0, rhoprod, va0;


app(i,r) = xd0(i,r)/((deltap(i,r)*(inte0(i,r)**(-rhoprod(i,r))) +
(1-deltap(i,r))*(va0(i,r)**(-rhoprod(i,r))))**(-1/rhoprod(i,r)));
* recall : app=CES production function shift parameter
display app;

pmo0(i,r,rr) =pd0(i,rr)*(1 + te(i,rr,r))*ert_1(rr)*(1+Tmarg(i,r,rr))   ;
m0(i,r,rr)= (wimp(i,rr,r)+tariffs(i,rr,r)+trnsps(i,rr,r))
             /(pmo0(i,r,rr)*(1 + tm(i,r,rr))*ert_1(r));
* recall : pmo and m are price and quantity of imports
*          tm(i,r,rr)  =  Tax on import by origin
m0(i,'USA','USA')$(wimp(i,'usa','usa') le 0.001) = 0;

xm0(i,r)= sum(rr,wimp(i,rr,r)+tariffs(i,rr,r)+trnsps(i,rr,r))/pm0(i,r);
* recall: Variable XM is imports; xm0 is initial value
display xm0;
xxd0(i,r) = xd0(i,r) +xd0_Q(i,r)- sum(rr, m0(i,rr,r));
* recall:  variable XXD(i,r)= Vol. of domestic sales of commodity i in r
* xxd0 = initial value
display xxd0,xd0;

display P0;
* prices; should be one

hhsav0(h,r)=savp(h,r) + dephh(h,r) ;
* recall: dephh = depreciation of capital that GTAP ascribes to households
* prevents investments larger than savings

parameters ratexp0(i,r), exp0(i,r);
exp0(i,rr)=sum(r,m0(i,r,rr));
ratexp0(i,r)=exp0(i,r)/(pd0(i,r)*xd0(i,r))*(1+to(i,r));
display exp0,ratexp0 ;
* for checking. Not in use anymore

gles(i,r)$(sum(j,cong(j,r)) ne 0)=
                     (cong(i,r)+congt(i,r))/sum(j,cong(j,r)+congt(j,r));
* recall :    gles(i,r) = Government consumption shares
Parameter somgles(r);
somgles(r) = sum(i,gles(i,r));
* recall :  gles(i,r)      Government consumption shares
* to check it sums to one
display gles,somgles;

gles('service',r) = 1- sum(i$(ord(i) lt 17), gles(i,r));
gr0(r)=sum(i, cong(i,r)+ congt(i,r));
*recall:  gles(i,r)      Government consumption shares
endow(f,h,r)$(sum(hh,pretinc(hh,f,r)) ne 0)=
                                  pretinc(h,f,r)/sum(hh,pretinc(hh,f,r));
* recall: endow is household factors endowment

hhdem0(h,i,r)=(con(i,h,r)+cont(i,h,r))/(p0(i,r)*(1+tc(i,r)));
* recall : variable HHDEM = demand from households
*          tc(i,r) = consumption taxes
display endow;

govdem0(i,r)=(cong(i,r)+congt(i,r))/(p0(i,r)*(1+tcg(i,r)))  ;
* variable GOVDEM = government demand



tradbal0(r) = sum(rr,sum(i,(1+te(i,r,rr))*m0(i,rr,r)*pd0(i,r)))
                    -sum(rr,sum(i, ert_1(r)*m0(i,r,rr)*pmo0(i,r,rr)))   ;
* recall : variable TRADBAL is trade balance of region  r = export-import
* notice m(i,rr,r) is export from r to rr,
* while m(i,r,rr) is import to r from rr
tariff0(r) = sum(i, sum(rr, tm(i,r,rr)*m0(i,r,rr)*pmo0(i,r,rr)*ert_1(r))) ;
* initial tariff derived from SAM
*  tm(i,r,rr)    Tax on import by origin

duty0(r) = sum((i,rr), te(i,r,rr)*m0(i,rr,r)*pd0(i,r)) ;
* initial duties; notice te(i,r,rr) is export taxes
govsav0(r)=gr0(r)- sum(i, p0(i,r)*govdem0(i,r)*(1+tcg(i,r)))  ;
* initial government savings from SAM ; tcg = taxes on gov expenses

saving0(r)= sum(h,hhsav0(h,r))+ govsav0(r);
* initial savings at region level

alph(r)= exp("service","treg",r)/sum(rr,exp("service","treg",rr));
* recall:   alph(r)= Transport margin distribution
* transportation margins are proportional to transport cost, and
* distributed between  entrepreneurs along fixed shares


imat(i,r)=inpi(i,r)/sum(j,inpi(j,r))   ;
* recall : imat(i,r) = Capital composition matrix

depr(i,r)=0.04;
tinv(i,r)$(inpi(i,r) ne 0)=inpit(i,r)/ inpi(i,r)   ;

* inpi defined by $ include files as the investment SAM submatrix
* ===================== initialization of parameters for time dimension storage

Tfactor("capital",i,r,"t0")= 1 ;
Tfactor_Q("capital",i,r,"t0")= 1 ;


Tpd(i,r,"t0")=1.3 ;
Tp(i,r,"t0")=1 ;
Rintcons(i,r,"t0")= sum(j, io(i,j,r)*p0(j,r)*(1+ti(i,j,r))) *(inte0(i,r)+inte0_Q(i,r)) ;
Rfactcost(i,r,"t0")=sum(pf_ex, ((pfactor0(pf_ex,i,r)+lambda0(pf_ex,i,r)*(1+tfac(pf_ex,i,r))   ))
             *(factor0(pf_ex,i,r)+ factor0_Q(pf_ex,i,r)))
             +pfactor0("labskil",i,r)*(1+tfac("labskil",i,r))
                          *( factor0("labskil",i,r)+ factor0_Q("labskil",i,r) )
             +  pfactor0("labunsk",i,r)*(1+tfac("labunsk",i,r))
                            *(factor0("labunsk",i,r)+ factor0_Q("labunsk",i,r))
             +  pfactor0("land",i,r)* (1+tfac("land",i,r))
                                   *(factor0("land",i,r)+factor0_Q("land",i,r))
             +  pfactor0("nat-ress",i,r)*(1+tfac("nat-ress",i,r))
                          *(factor0("nat-ress",i,r)+ factor0_Q("nat-ress",i,r))
      ;


*=====================================initialization of lagged parameters
xdt_1(i,r)=xd0(i,r) ;
xdt_Qt_1(i,r)=  xd0_Q(i,r)

parameter transrisk(f,h,r);
transrisk("capital",h,r)=
       ( endow("capital",h,r)  )
       *sum(i$nonpgarant(i,r),revrisk("capital",i,r)+revquota("capital",i,r));
* recall: endow is household factors endowment
transrisk("land",h,r)=
       ( endow("land",h,r) )
       *sum(i$nonpgarant(i,r),revrisk("land",i,r)+revquota("land",i,r));
transrisk("nat-ress",h,r)=
       ( endow("nat-ress",h,r)  )
       *sum(i$nonpgarant(i,r),revrisk("nat-ress",i,r)
                                            +revquota("nat-ress",i,r));
* recall: endow is household factors endowment
display transrisk;

yft_1(pf_en,h,r)=( sum(i, pfactor0(pf_en,i,r)
                   *( factor0(pf_en,i,r)+ factor0_Q(pf_en,i,r)))
                               *(1-tf(pf_en,r))*endow(pf_en,h,r))
                   +(transrisk(pf_en,h,r)*(1-tf(pf_en,r)));
* recall :  yft_1(f,h,r) = Income from capital rental rate previous year
*           pf_en: set of factors with endogenous prices
*           endow : household factors endowment

yft_1(pf_ex,h,r) = endow(pf_ex,h,r)
             *(1-tf(pf_ex,r))*sum(i,(pfactor0(pf_ex,i,r)+lambda0(pf_ex,i,r))
             *(factor0(pf_ex,i,r)+factor0_Q(pf_ex,i,r)))
                       +(transrisk(pf_ex,h,r)*(1-tf(pf_ex,r)));
* pf_ex : set of factors with exogenous prices
* endow : household factors endowment

display yft_1;

parameter yft_10(f,h,r);
yft_10(f,h,r)= yft_1(f,h,r)  ;
* recall :  yft_1(f,h,r)=Income from capital rental rate previous year
perminc(h,r)=0.9*sum(f,yft_10(f,h,r)) ;
* recall : perminc(h,r) = Permanent income
invt_1(i,r)=inpi(i,r) ;
* inpi defined by $ include files as the investment SAM submatrix
inves0(r)=sum(i,inpi(i,r));
* total investment year 0

parameter budget(r) government budget ;
budget(r) = sum((i,rr), tariffs(i,rr,r) +expt(i,rr,r) )
                              + sum((i,h),cont(i,h,r))
                              + sum(i,congt(i,r))
                              + sum(i,inpit(i,r))
                              + sum((i,j), inpt(i,j,r))
                              - sum(i,congt(i,r))
                              - sum(i,cong(i,r))
                              + sum(f,taxy(f,r));
display budget;


*==========================initialization of  parameters using lagged parameters
Y0(h,r)= sum(pf_ex$pfnonlag(pf_ex), endow(pf_ex,h,r)
           *(1-tf(pf_ex,r))*sum(i,pfactor0(pf_ex,i,r)
           *(factor0(pf_ex,i,r)+ factor0_Q(pf_ex,i,r) )))
        + sum(pf_en$pfnonlag(pf_en), endow(pf_en,h,r)
          *(1-tf(pf_en,r))*sum(i,pfactor0(pf_en,i,r)
          *(factor0(pf_en,i,r)+factor0_Q(pf_en,i,r))))
          + sum(pf_lag, yft_1(pf_lag,h,r))

;
* Recall : Y0 = initial GDP
*             = value of initial factors endowments  at initial prices
* pf_en : set of factors with endogenous prices
* pf_ex : set of factors with exogenous prices
* endow : household factors endowment


mps(h,r)=hhsav0(h,r)/Y0(h,r);
* Re call : mps = marginal propensity to save

x0(i,r) =
   sum(j,cint0(j,i,r))
     + sum(h,hhdem0(h,i,r))
        + govdem0(i,r)+ invt_1(i,r)
          + (alph(r)*sum((j,rr,rr2),M0(j,rr,rr2)
              *tmarg(j,rr,rr2)*pmo0(j,rr,rr2)/(1+tmarg(j,rr,rr2))))
                 $(ord(i) eq 17);
* recall : x0 = initial domestic demand (households+ government)
*        alph(r) =  Transport margin distribution
*        tmarg =  unit transportation cost between rr and rr2 (defined in SAM)

tradbal0(r) = sum(rr,sum(i,(1+te(i,r,rr))*m0(i,rr,r)*pd0(i,r)))
                    -sum(rr,sum(i, ert_1(r)*m0(i,r,rr)*pmo0(i,r,rr)))
+ (alph(r)*sum((j,rr,rr2),M0(j,rr,rr2)*tmarg(j,rr,rr2)*pmo0(j,rr,rr2)
              /(1+tmarg(j,rr,rr2))))
 ;
* Recall : trabbal = trade balance
*  alph(r)       Transport margin distribution
* tmarg =  unit transportation cost between rr and rr2 (defined in SAM)

display inte0,hhdem0, govdem0, invt_1,x0;

* =================================computation of parameters for module 1

* get A, deltao from costmin2, aco from absorption
* recall :  A(i,r,rr)= Ratio of Armington share parameter
A(i,r,"UE") = 1;
A(i,r,rr)$(ord(rr) gt 1 and M0(i,r,"UE") ne 0) =
      (M0(i,r,rr)/M0(i,r,"UE"))** (1+rhoco(i,r))*
                          (Pmo0(i,r,rr)*ert_1(r)*(1+tm(i,r,rr)))
                                /(Pmo0(i,r,"UE")*ert_1(r)*(1+tm(i,r,"UE")));
*verification to check if A is compatible with previous definition of M
*                  (= imports)  and delta
*  tm(i,r,rr)    Tax on import by origin
deltao(i,r,"UE") =
           ( 1/(1+sum(rr$(ord(rr) gt 1),A(i,r,rr))))*(M0(i,r,"UE") ne 0);
deltao(i,r,rr)$(ord(rr) gt 1 and M0(i,r,"UE") ne 0) =
                                           deltao(i,r,"UE")*A(i,r,rr);

parameter
verM(i,r,rr) verifies  M
verdelta(i,r)  verifies delta
;
verdelta(i,r) =sum(rr,deltao(i,r,rr));

deltao(i,r,rr)=( deltao(i,r,rr)**(1/(1+rhoco(i,r))))*(deltao(i,r,rr) ne 0)  ;

display deltao;
aco(i,r)$(sum(rr,M0(i,r,rr)) ne 0 ) = (1/pm0(i,r))*
          (sum(rr, deltao(i,r,rr)
          *((Pmo0(i,r,rr)*ert_1(r)*(1+tm(i,r,rr)))**
           (rhoco(i,r)/(1 + rhoco(i,r)))) )
                       **((1+rhoco(i,r))/rhoco(i,r)));
*  tm(i,r,rr)    Tax on import by origin
*  pmo0 : initial FOB price of imports
*  aco, rhoco, deltao : parameters of CES aggregation function: see comment of
*  equation armington2 below


verM(i,r,rr) = aco(i,r)**(-rhoco(i,r)/(1 + rhoco(i,r)))
              *(Pm0(i,r)/(Pmo0(i,r,rr)*ert_1(r)*(1+tm(i,r,rr))))**
            (1/(1 + rhoco(i,r)))*deltao(i,r,rr)*xm0(i,r);



verM(i,r,rr) = verM(i,r,rr)-M0(i,r,rr);
verm(i,r,rr) = verM(i,r,rr)*(verM(i,r,rr) gt 0.000000001)
display verM,aco,verdelta, deltao,tc;

xxd0(i,r) = - pm0(i,r)*xm0(i,r) + p0(i,r)*x0(i,r);
xxd0(i,r)=xxd0(i,r)/pd0(i,r);

parameter verequil(i,r);
verequil(i,r) =
xdt_1(i,r) +xdt_Qt_1(i,r) -xxd0(i,r)-sum(rr,m0(i,rr,r));
parameter stock0(i,r);
stock0(i,r)=verequil(i,r);
display verequil;
*display xxd0,xd0;
* get delta from costmin, x0 from absorption , ac from armington
delta(i,r)$(xxd0(i,r) ne 0) = pm0(i,r)/pd0(i,r)*(xm0(i,r)/xxd0(i,r))
     **(1+rhoc(i,r)) ;
* recall: rhoc(i,r)     Armington function exponent
delta(i,r) = delta(i,r)/(1+delta(i,r)) ;

ac(i,r) =(1/p0(i,r))*
                (((1-delta(i,r))**(1/(1+rhoc(i,r)))
                *(pd0(i,r)**(rhoc(i,r)/(1+rhoc(i,r))))
                 + delta(i,r)**(1/(1+rhoc(i,r)))
                *(Pm0(i,r)**(rhoc(i,r)/(1+rhoc(i,r)))))
                           **((1+rhoc(i,r))/rhoc(i,r)));
* recall :  ac(i,r) = Armington function shift parameter
*           rhoc(i,r) Armington function exponent
*           delta(i,r) Armington intensity parameter

parameter
 compx0(i,r) Initial x0 less production function ( should be zero )
 comcapital(i,r) To check capital income
;
compx0(i,r)    = ac(i,r)*(delta(i,r)*xm0(i,r)**(-rhoc(i,r))
              + (1-delta(i,r))*xxd0(i,r)**(-rhoc(i,r)))**(-1/rhoc(i,r)) ;
compx0(i,r)=compx0(i,r)-x0(i,r);
* recall: rhoc(i,r)     Armington function exponent
*         delta : Armington intensity parameter
*         ac: Armington shift parameter
*         compx0 : composite consumtion good year zero; should equates x0;
display compx0;
* should be zero
*=======================================risk  and  expectations
* entrepreneur wealth to transform relative into absolute risk aversion
w(i,r)= st(r)*xfactor("capital",i,r) ;
* recall :   st(r)=Ratio stock of capital over capital services flow by sector
*           w(i,r)= Average wealth of firm producing i in region r
*           by definition
*           xfactor : available quatity of factors

avprod(asec,r)$(varp(asec,r) ne 0) =
                   w(asec,r)*Primrisque(asec,r) / (varp(asec,r)*xd0(asec,r));
* avprod is the absolute risk aversion ; must be defined here this way,
* to get a closed SAM
* asec(i)    agricultural sectors

varp(i,r)$(pgarant(i,r)or pinterv(i,r)) = 0;

* price variance is zero if price is guaranteed

 pt_1(i,r)$(ord(i) le 9) =
         (pint0(i,r)*((inte0(i,r)/xd0(i,r))**(rhoprod(i,r) + 1))
             *(1/deltap(i,r))*(app(i,r)**rhoprod(i,r))
                   + avprod(i,r)*(1/w(i,r))*varp(i,r)*xd0(i,r))/(1+to(i,r))           ;

pt_1(i,r)$((ord(i) le 9)and (pgarant(i,r)or pinterv(i,r))) =
       (pint0(i,r)*((inte0(i,r)/xd0(i,r))**(rhoprod(i,r) + 1))
                          *(1/deltap(i,r))*(app(i,r)**rhoprod(i,r))
                            + avprod(i,r)*(1/w(i,r))*varp(i,r)*xd0(i,r))  ;

 pd0(i,r)$(ord(i) gt 9) =
             (pint0(i,r)*((inte0(i,r)/xd0(i,r))**(rhoprod(i,r) + 1))
                  *(1/deltap(i,r))*(app(i,r)**rhoprod(i,r)))/(1+to(i,r));

* the problem here is to define these parameters in such a way as to keep
* the SAM closed.

P_Q(i,r)$(iq(i,r))=pt_1(i,r)*(1 + to(i,r))   ;
lambda_Q0(i,r)$(iq(i,r))=avprod(i,r)*(1/w(i,r))*varp(i,r)*xd0(i,r)   ;
* recall : lambda_Q0(i,r)= Shadow price for quota for commodity i year 0

display pd0, interv0, to,xd0;
P_Q(i,r)$(iq(i,r))=pd0(i,r)*(1 + to(i,r))   ;
lambda_Q0(i,r)$(iq(i,r))=avprod(i,r)*(1/w(i,r))*varp(i,r)*xd0(i,r)   ;
 P_Q(i,r)$(iq(i,r))=(P_Q(i,r)) ;
* recall: lambda_Q0(i,r) = Shadow price for quota for commodity i year 0
display lambda_q0;

* ==============================================     miscellaneous

ygovt_1(r)=  gr0(r) - (
             tariff0(r) + duty0(r)+sum(i,tcg(i,r)*p0(i,r)*govdem0(i,r))
 + sum((h,i), p0(i,r)*tc(i,r)*hhdem0(h,i,r))
 + sum( pf_ex$pfnonlag(pf_ex), tf(pf_ex,r)
       *sum(i,pfactor0(pf_ex,i,r)*( factor0(pf_ex,i,r)+factor0_Q(pf_ex,i,r))))
 + sum( pf_en$pfnonlag(pf_en), tf(pf_en,r)
* pf_en : set of factors with endogenous prices
       *sum(i,pfactor0(pf_en,i,r)*(factor0(pf_en,i,r)+factor0_Q(pf_en,i,r))))
 + sum(i,sum(j, io(i,j,r)*p0(j,r)*ti(i,j,r)*(inte0(i,r)+ inte0_Q(i,r))))
 - sum(i$ (not pgarant(i,r) and not pinterv(i,r))  ,Pd0(i,r)*to(i,r)*(xd0(i,r)+XD0_Q(i,r)))
- sum(i$(iq(i,r)), (P_Q(i,r) - pd0(i,r))*xd0_Q(i,r))
   - sum(i$(pgarant(i,r)),stock0(i,r)*pd0(i,r))
* stock0 ; inititial level of stocks
* pgarant : set of commodity with guaranteed prices
 - sum(i$(pinterv(i,r)),interv0(i,r)*xd0(i,r)) )
 - sum(pf_ex,
* pf_ex : set of factors with exogenous  prices
           sum(i,(pfactor0(pf_ex,i,r))*tfac(pf_ex,i,r) *(
                            factor0(pf_ex,i,r)+ factor0_Q(pf_ex,i,r))))
   - sum(pf_en$(ord(pf_en) ne 3), sum(i,(pfactor0(pf_en,i,r))* tfac(pf_en,i,r)
                        *(factor0(pf_en,i,r)+factor0_Q(pf_en,i,r) )))
  ;

* recall : ygovt = government income from various taxes
*         pf_en : set of factors with endogenous prices

parameter ygovt_10(r);
ygovt_10(r)= ygovt_1(r);



display pd0, pt_1, P_Q;
ap(i,f,r)$ (factor0(f,i,r) eq 0)  = 0 ;
* recall : ap(i,f,r) = CES added value function shift parameter
*         Apr(f,i,r)    Ratio of production share parameter
Apr("labunsk",i,r) = 1;
Apr(f,i,r)$(ord(f) gt 1 and factor0('labunsk',i,r) ne 0) =
((factor0(f,i,r)/factor0('labunsk',i,r))**(1+rhop(i,r)))
                   *( pfactor0(f,i,r)   *(1+tfac(f,i,r))  )
                           /(pfactor0("labunsk",i,r) *(1+tfac("labunsk",i,r)));
ap(i,'labunsk',r) = 1/(1+sum(f$(ord(f) gt 1), Apr(f,i,r)));
ap(i,f,r)$(ord(f) gt 1) =ap(i,'labunsk',r)*Apr(f,i,r);
ad(i,r) =
       (1/pva0(i,r))*(sum(f$(factor0(f,i,r) ne 0),
                                   (ap(i,f,r)**(1/(1+rhop(i,r))))*
    ((pfactor0(f,i,r)*(1+tfac(f,i,r)))**(rhop(i,r)
                           /(1+rhop(i,r))))))**((1+rhop(i,r))/rhop(i,r));
* recall :  ad(i,r) = Production function shift parameter

display ap,ad;

*=============================== definition of elasticities

Table INCPAR(i,h,r)  income elasticities of demand
                     RDM         UE          USA
wheat    .rich       0.313       0.132       0.244
wheat    .poor       0.9         0.2         0.244
o-cereal .rich       0.5         0.2         0.2
o-cereal .poor       0.9         0.7         0.7
oilseeds .rich       0.8         0.6         0.6
oilseeds .poor       1.1         1.          1.1
sugar    .rich       0.6         0.6         0.6
sugar    .poor       0.7         0.6         0.6
o-culture.rich       0.7         0.3         0.3
o-culture.poor       0.9         0.7         0.7
lvstock  .rich       0.8         0.7         0.7
lvstock  .poor       1.2         0.9         0.7
o-animals.rich       0.795       0.5         0.5
o-animals.poor       1.2         1.          1.
milk     .rich       0.5         0.5         0.5
milk     .poor       0.9         0.8         0.8
forest   .rich       1.3         1.078       1.044
forest   .poor       1.3         1.078       1.044
ressource.rich       0.912       0.941       0.824
ressource.poor       1.2         0.941       0.824
foodind1 .rich       0.7         0.7         0.7
foodind1 .poor       1.2         1.2         1.
foodind2 .rich       1.          0.9         0.9
foodind2 .poor       1.2         1.2         1.2
foodind3 .rich       0.7         0.7         0.7
foodind3 .poor       1.2         1.2         1.
foodind4 .rich       0.90        0.9         0.9
foodind4 .poor       1.2         1.2         1.
wood     .rich       1.195       1.073       1.044
wood     .poor       1.195       1.073       1.044
manufac  .rich       2.064       2.045       1.05
manufac  .poor       1.064       1.045       1.0
service  .rich       2.148       2.114       2.049
service  .poor       1.148       1.114       1.049

;
* remark : originally, INCPAR table was copied from GTAP; It appeared soon
* that these GTAP elasticities were much too low for the kind of
* recursive model used here. They were replaced by elasticities about
* 5 time larger.

parameter tc(i,r) consumption taxes;
parameter p0(i,r) equilibrium price ;
p0(i,r)=1 ;
tc(i,r)$(con(i,"rich",r) ne 0) =cont(i,"rich",r)/con(i,"rich",r);
* recall: tc(i,r) = consumption taxes
display tc;
tc(i,r)$(con(i,"poor",r) ne 0) =cont(i,"poor",r)/con(i,"poor",r);
display tc;

parameter wc(i,h,r) wealth of household h invested in  commodity i production ;
Parameter Yc(h,r) household consumption expenses  ;
Parameter mino(h,r) minimum household consumption over all commodity   ;
Parameter sumin(h,r) sum of consumption expenses for h ;
Parameter consmin(h,i,r) minimum household h  consuption of commodity i in r  ;
Yc(h,r) = sum(i,con(i,h,r)+cont(i,h,r));
* by definition
Parameter zero2(h,r);
zero2(h,r) = yc(h,r) - ((1-mps(h,r))*Y0(h,r));
* should be zero if yc and mps conformable with SAM
display zero2;
wc(i,h,r)= (con(i,h,r)+cont(i,h,r)) /sum(j,con(j,h,r)+cont(j,h,r));
* recall: wc = share of i in total consumption by h
incpar("service",h,r)=
        (1-sum(i$(ord(i) le 16),wc(i,h,r)*incpar(i,h,r)))/wc("service",h,r);
* wc must sum to one
display incpar;
parameter un(h,r);
* should be one
un(h,r)=sum(i,incpar(i,h,r)*wc(i,h,r));
* total income elasticity must be one
parameter conspar(h,i,r);
conspar(h,i,r)=incpar(i,h,r)*((con(i,h,r)+cont(i,h,r))/Yc(h,r));
mino("rich",r)=0.25*Yc("rich",r);
mino("poor",r)=0.25*Yc("poor",r);
* arbitrary cofficient
consmin(h,i,r)=(con(i,h,r)+cont(i,h,r))/(p0(i,r)*(1+tc(i,r)))
     -conspar(h,i,r)*(Yc(h,r)-mino(h,r))/(p0(i,r)*(1+tc(i,r)));

sumin(h,r)=sum(i,consmin(h,i,r)*(p0(i,r)*(1+tc(i,r))))
                                        /sum(i,cont(i,h,r)+con(i,h,r));
* for taking account of unemployement
*xfactor("labskil",i,r)=1.1*(factor0("labskil",i,r)+factor0_Q("labskil",i,r));
parameter Town(h,i,r,t) own price elasticity for each year  ;
parameter own(h,i,r) own price elasticity current year  ;
own(h,i,r)=  (((1-conspar(h,i,r))*consmin(h,i,r)) /hhdem0(h,i,r))-1;
display own;
scalar valprod0 total world production value year zero;
valprod0=sum(r,(sum(i,pd0(i,r)*xd0(i,r))));
display valprod0;
parameter pind0 price of aggregate  intermediate input yr zero ;
parameter valsec0(i,r) share of sectors in pruduction value ;
valsec0(i,r)=(pd0(i,r)*xd0(i,r)*ert_1(r))/sum((j,rr),pd0(j,rr)*xd0(j,rr)*ert_1(rr));


parameter Money    Quantity of money ;
Money=valprod0;


* ===================================model definition - variables for module 1

variables
   TARIFF(r)       Tariff revenue
   DUTY(r)         Export duty revenue
   TRADBAL(r)      External trade balance

      ;

positive Variables
   STOCK(i,r)      Stock of i in r country
   INTERV(i,r)     Intervention level on i (for minimum price commodities)
   TMVAR(i,r)      Tariff rates in region r on aggregate import of i
*prices block
   PFACTOR(f,i,r)   Price of production factor f in region r
   LAMBDA (f,i,r)   Shadow price of factor f
   PSHARE(f,as,r)   Share of factor f allocated to as in region r
* recall : as = agricultural commodities
   LAMBSHARE(f,as,r)
   PCAPITAL(i,r)    Price of capital allocated to i in region r
   PLABUNSK(i,r)
   PLABSKIL(i,r)    Price of skilled labour allocated to i in region r
   PD(i,r)          Price of domestic commodity i  region r
*            price indexes
   WINV             World investment
   PM(i,r)          Price of aggregate imports i from  all origin
   PMO(i,r,rr)      FOB price of imports of i  in r  from rr
   P(i,r)           Pice of composite consumption good i in r
   PINT(i,r)        Price of aggregate input demand  for producing i
   PVA(i,r)         Value added price by sector
   LAMBDA_Q(i,r)
*   pw(i,r)         world market price of good i produced in region r

*production block
   X(i,r)          Composite goods demand
   XD(i,r)         Domestic output of commodity i without quotas in r
   XD_Q(i,r)       Domestic output of commodity i under quotas in r
   XXD(i,r)        Domestic sales of commodity i in r
   XM(i,r)         Aggregate imports of commoidity i from all origins
   M(i,r,rr)       Imports of i in region r from country of origin rr
   VA(i,r)         Volume of added value by sector  ( no quotas )
   VA_Q(i,r)       Volume of added value by sector (quotas)
* factors block
   FACTOR(f,i,r)      Production factor   (no quotas )
   FACTOR_Q(f, i,r)   Production factor   (quotas )

*demand block
   INT(i,r)     Intermediates uses (total)
   INT_Q(i,r)   Intermediate use (production under quotas)
   CINT(i,j,r)  Intermediate demand of sector i to sector j
   HHDEM(h,i,r) Final demand of i for private consumption by household h
   GOVDEM(i,r)  Final demand of i for government consumption region r
   Y(h,r)       Private gdp of household h region r
   GR(r)        Government revenue region r
   HHSAV(h,r)   Total household h  savings  region r
   GOVSAV(r)    Government savings region r
   SAVINGS(r)   Total savings region r

**greenhouse effect : not presently active. For subsequent use
T_GES(r)        Tax on emmission or price of emission permit in country r
;

* ================================ Initial bounds on variables

   PD.lo(i,r)  =0.0001;
   PM.lo(i,r)  =0.0001;
   P.lo(i,r)   =0.0001;
   PINT.lo(i,r)=0.0001;
   PVA.lo(i,r )=0.0001;
   X.lo(i,r)   =0.001 ;
   XD.lo(i,r)  =0.0001;
   XD_Q.lo(i,r)=0.001;
   XXD.lo(i,r) =0.001;
   XM.lo(i,r)  =0.0001;
   M.lo(i,r,rr)=0.0001;
   VA.lo(i,r)  =0.001;
   VA_Q.lo(i,r)=0.001;
   INT.lo(i,r) =0.001;
   M.lo(i,r,rr)=0.01;
   INT_Q.lo(i,r)=0.001;

   CINT.lo(i,j,r)= 0.001;

   HHDEM.lo(h,i,r)=0.001;

   GOVDEM.lo(i,r)=0.001;
   FACTOR.lo(f,i,r)=0.001;
   FACTOR_Q.lo(f, i,r)=0.001;
   PFACTOR.lo(f,i,r)=0.0001;


*===================            end initial bounds

Parameter stockt_1(i,r);
stockt_1(i,r) = 0;


* initial and fixed values
  INTERV.l(i,r)=interv0(i,r);
  TMVAR.fx(i,r) = 0;
  STOCK.fx(i,r)$nonpgarant(i,r) = 0;
  STOCK.l(i,r)$pgarant(i,r) = verequil(i,r);
   TARIFF.l(r)=tariff0(r) ;
   DUTY.l(r)  = duty0(r) ;
   TRADBAL.l(r)= tradbal0(r) ;
   PFACTOR.l(f,i,r)=pfactor0(f,i,r) ;
   LAMBDA.fx (pf_en,i,r)=lambda0(pf_en,i,r);
* recall: pf_en : set of factors with endogenous prices
   LAMBDA.l (pf_ex,i,r) =lambda0(pf_ex,i,r);
* recall : pf_ex : set of factors with exogenous  prices
   LAMBDA_Q.l(i,r)$(iq(i,r)) = lambda_Q0(i,r);
   LAMBDA_Q.fx(i,r)$(not iq(i,r)) = 0;
   PSHARE.l(pf_en,as,r)$share(pf_en,as) = 1;
*   pf_en : set of factors with endogenous prices
   PCAPITAL.l(i,r) = pfactor0("capital",i,r);
   PLABUNSK.l(i,r) = pfactor0("labunsk",i,r);
   PD.l(i,r)= pd0(i,r);
   PM.l(i,r)=pm0(i,r) ;
   PMO.l(i,r,rr)=pmo0(i,r,rr) ;
   P.l(i,r)=p0(i,r) ;
   PVA.l(i,r)=pva0(i,r) ;
   X.l(i,r) =1  ;
   XD.l(i,r)=1  ;
   XD_Q.l(i,r)$(iq(i,r))=1  ;
   XD_Q.fx(i,r)$(not iq(i,r))=0  ;
   XXD.l(i,r)=1 ;
   XM.l(i,r)= 1 ;
   M.l(i,r,rr)=1 ;
   VA.l(i,r)  =1 ;
   VA_Q.l(i,r)$(iq(i,r))  =1 ;
   VA_Q.fx(i,r)$(not iq(i,r))  =0 ;
   PINT.l(i,r) = pint0(i,r);
   CINT.l(i,j,r) = cint0(i,j,r);
   FACTOR.l(f,i,r)=1;
   FACTOR_Q.l(f,i,r)$(iq(i,r))=1;
   FACTOR_Q.fx(f,i,r)$(not iq(i,r))=0;
   INT.l(i,r)= 1 ;
   INT_Q.l(i,r)$(iq(i,r))= 1 ;
   INT_Q.fx(i,r)$(not iq(i,r))= 0 ;
   HHDEM.l(h,i,r)=1 ;
   GOVDEM.l(i,r) = 1;
   Y.l(h,r)=1 ;
   GR.l(r)= 1 ;
   HHSAV.l(h,r)=1 ;
   GOVSAV.l(r) = govsav0(r);
   SAVINGS.l(r)=1;
   display Y.l,HHSAV.l,mps;
*model definition - variables for module 2
positive variables
        ASSET(k,r)      sectoral stocks
        LANDA(r)        shadow price of liquidity for investment

;
variable
        OMEGA               objective ;


*model definition - equations module 1


 Equations
*price block
   pedef(i,r,rr)    Definition of domestic export prices
   absorption(i,r)  Value of domestic sales
   eqprofit(i,r)    Definition of activity prices
*output block
   activity(i,r)    Production function (except if quotas)
   inteq(i,r)       Total intermediate uses
   vaeq(i,r)        Added value definition (if no quotas )
   pinteq(i,r)      Price of intermediate commodities if no quotas
   profitmax(f,i,r) First order condition for profit maximum
   VA_price(i,r)    Value added price in sector i

   eqprofit_Q(i,r)  Definition of activity prices
   activity_Q(i,r)  Production function (under quota productions)
   inteq_Q(i,r)     Total intermediate uses
   vaeq_Q(i,r)      Added value definition (if  quotas )
   pinteq_Q(i,r)    Price of intermediate commodities if quotas
   pfmxq(f,i,r)     First order condition for  maximum  profit

   VA_price_Q(i,r)  Value added price in sector i  if quotas
   quotaeq(i,r)     Quota  level (if quotas)
   armington(i,r)   Composite good aggregation function
   costmin(i,r)     First order condition for cost minimization of composite good
   armington2(i,r)  Composite good aggregation function by country of  origin
   costmin2(i,r,rr) First order condition for imports by country of origin
   facsupen(pf_en,i,r)    Availability of factor with endogenous price
   facsupex(pf_ex,i,r)    Availability of factor with exogenous price
   pshareeq(f,as,r)       Determination of quantity of factor allocated to as
* recall : as = agricultural commodities
*demand block

   cinteq(i,j,r)    Intermediate demand of sector i to sector j
   cdeq(h,i,r)      Private consumption behavior
   income(h,r)      Households incomes  determination
   greq(r)          Government revenue   determination
   tariffdef(r)     Tariff revenue determination
   dutydef(r)       Export duties determination
   agg_dem(i,r)     Aggregate composite demand

*savings-investment block

   hhsaveq(h,r)     Household savings   determination
   gruse(r)         Government savings  determination
   gdeq(i,r)        Government demand   determination
   totsav(r)        Total savings   determination

* Market clearing

equildom(i,r)        Equilibrium of domestic markets

* international market
extbal(r)            External balance

*equation module 2

equation eqliquid(r) Liquidity constraint                 ;
equation eqlmgr      Annual growth of capital by sector;
equation obj         Objective definition
;

*model definition - price block

pedef(i,rr,r)$(m0(i,rr,r) ne 0)..
* linked with PMO

   PMO(i,rr,r)=e=((PD(i,r))*(1 + te(i,r,rr))*ert_1(r)*(1+Tmarg(i,rr,r)))  ;

* PD is the domestic price in region r ; PMO, the domestic price in region rr
* they are related by :
*            - rate of exchange ert_1 (always 1 here)
*            - transportation cost Tmarg and:
*            - export duty rate in country of origin, te
* the equation is written only if mO  is not zero; Otherwise :

PMO.fx(i,rr,r)$((M0(i,rr,r) eq 0) )= 1;
* in case SAM entry is void

 absorption(i,r)..
*linked with XM
       (PD(i,r))*XXD(i,r)*xxd0(i,r)
                      + (PM(i,r)*(1+TMVAR(i,r))*XM(i,r)*xm0(i,r))
          =e=
        P(i,r)*X(i,r)*x0(i,r) ;
* The value of domestic production, augmented with the value of imports
* equals  the value of aggregate  national demand in each region ;
* PD is the domestic price and XXD domestic production;
* PM is FOB price, which must be increased by import duties (tmvar)
* X is domestic demand  with price P
* Notice X and XXD are indexes, to be multiplied by xm0 and x0 to get quantities


*output and factors of production block

activity(i,r)..
*linked with XD
XD(i,r)*xd0(i,r) =e=
         app(i,r) * (deltap(i,r)*(INT(i,r)*inte0(i,r))**(-rhoprod(i,r))
            +(1-deltap(i,r))
                   *(VA(i,r)*va0(i,r))**(-rhoprod(i,r)))**(-1/rhoprod(i,r));

* This is a standard CES production function with output XD from two  inputs,
*  INT and VA ; INT is an index of intermediate inputs; VA an index of added
* value. They must be multiplied by int0 and va0 to get quantities
* deltap is an intensity parameter, app a scaling parameter, rhoprod is the
* elasticity of substitution parameter, with elasticity of substitution sigma =
* 1/(1+rhoprod) .

inteq(i,r)..
*linked with INT

    INT(i,r)*inte0(i,r)*(PINT(i,r)**(1/(1+rhoprod(i,r))))
     =e=
       ((pt_1(i,r)*(1 + to(i,r))-T_GES(r)*em(i,r)
              - avprod(i,r)*(1/w(i,r))*varp(i,r)*XD(i,r)*xd0(i,r))
                        $((ord(i) le 9) and nonpgarant(i,r)and nonpinterv(i,r))
        + ((pt_1(i,r) -T_ges(r)*em(i,r))
              - avprod(i,r)*(1/w(i,r))*varp(i,r)*XD(i,r)*xd0(i,r))
                        $((ord(i) le 9)and (pgarant(i,r) or pinterv(i,r)) )
         + (PD(i,r)*(1+to(i,r))-T_ges(r)*em(i,r))$ (ord(i) gt 9)
                               )**(1/(1+rhoprod(i,r)))*
                                   (app(i,r)**(-rhoprod(i,r)/(1+rhoprod(i,r))))
                                   *(deltap(i,r)**(1/(1+rhoprod(i,r))))
                                                          * XD(i,r)*xd0(i,r) ;
* First order conditions for maximizing certainty equivalent of profit
* from production function 'activity', for aggregate intermediate input INT  .
* Notice the expected price  for output is is pt_1 (not an equilibrium price)
*  with expected variance  varp,  while  input price is equilibrium price PINT,
* assumed known with certainty  .
* Notice also the risk premium may be different for commodities submitted to
* quotas or other non market regimes .
* Variable T_GES(r) (a taxe on green house gas emissions) is  here for
* completness, but is fixed at zero exogeneously.
* w is the wealth of entrepreneurs, and serves to convert relative risk aversion
* avprod into an absolute risk aversion coefficient.
* to(i,r) is the output tax rate. app, deltap and rhoprod are the parameters of
* the  CES function (see 'activity' above).

vaeq(i,r)..
* linked with VA
                    VA(i,r)*va0(i,r)*(PVA(i,r)**(1/(1+rhoprod(i,r))))
                    =e=
                     ((pt_1(i,r)*(1 + to(i,r))-T_GES(r)*em(i,r)
                           - avprod(i,r)*(1/w(i,r))*varp(i,r)*xd(i,r)*xd0(i,r))
                         $((ord(i) le 9) and nonpgarant(i,r)and nonpinterv(i,r))
                     + ((pt_1(i,r) -T_GES(r)*em(i,r))
                            - avprod(i,r)*(1/w(i,r))*varp(i,r)*XD(i,r)*xd0(i,r))
                         $((ord(i) le 9)and (pgarant(i,r) or pinterv(i,r)) )
                     + (PD(i,r)*(1+to(i,r))-T_GES(r)*em(i,r))$ (ord(i) gt 9)
                                                      )**(1/(1+rhoprod(i,r)))*
                                    (app(i,r)**(-rhoprod(i,r)/(1+rhoprod(i,r))))
                   *((1-deltap(i,r))**(1/(1+rhoprod(i,r))))* XD(i,r)*xd0(i,r) ;
* This equation is the complement of inteq: the firt order condition for
* maximizing the certainty equivalent of profit with repect to the aggregate
* added value representing a blend of factors.
* The same comments apply here.

pinteq(i,r)..
*linked with PINT

PINT(i,r) =e= sum(j,io(i,j,r)*P(j,r)*(1+ti(i,j,r)));

* Here, the price PINT of the aggregate INT is computed directly as a linear
* combination of the prices of intermediate commodities. In effect, the
* production function for INT is Leontief, and does not need any other
* complication . ti is the a flat tax rate .
*  Notice however that the original coefficients io are  made use of throughout
* time.


profitmax(f,i,r)$(factor0(f,i,r) ne 0)..
*linked with FACTOR
     FACTOR(f,i,r)*factor0(f,i,r)*PVA(i,r)**(-1/(1+rhop(i,r)))
                   =e=
                    ((ap(i,f,r)/(ad(i,r)**rhop(i,r)))**(1/(1+rhop(i,r))))
                                     *VA(i,r)*va0(i,r)*(  (PFACTOR(f,i,r)
                                      + LAMBDA(f,i,r))*(1+tfac(f,i,r))    )
                                      **(-1/(1+rhop(i,r))) ;

* Profitmax determines the mix of factors aggregated into VA, the added value
* More specifically it states the first order condition for cost minimisation
* of VA, subject to a CES production function with parameters rhop, ap and
* ad;
* Notice some factors are shiftable from one production to another
* In that case, FACTOR is the volume of the corresponding factor allocated
* to i. It is determined through pshareeq and pfactoreq below.
* LAMBDA is the shadow price associated with the scarcity of the corresponding
* factor  It is not in use here, and is active only when factor prices are
* exogenouly fixed
* PVA is the 'price'  of  added value.


FACTOR.fx(f,i,r)$(factor0(f,i,r) eq 0) =0;
* to avoid difficulties with zero entries in the Social Account Matrix


VA_PRICE(i,r)..
*linked with PVA
(1/ad(i,r))* (sum(f$(factor0(f,i,r) ne 0),
         (ap(i,f,r)**(1/(1+rhop(i,r))))* ( ((PFACTOR(f,i,r)+ LAMBDA(f,i,r))
        *(1+tfac(f,i,r)))**(rhop(i,r)/(1+rhop(i,r))))))
                                        **((1+rhop(i,r))/rhop(i,r))
        =e=
         PVA(i,r)
     ;
* Defines the price of the value added, that is, a CES mix of factors.
* In fact, first order condition for cost minimization of factor usage

activity_Q(i,r)$(iq(i,r))..
*linked with XD_Q

      XD_Q(i,r)*xd0_Q(i,r)
      =e=
      app(i,r)*
       (deltap(i,r)*(INT_Q(i,r)*inte0_Q(i,r))**(-rhoprod(i,r))
       +(1-deltap(i,r))*(VA_Q(i,r)*va0_Q(i,r))**(-rhoprod(i,r))
                                                    )**(-1/rhoprod(i,r));
    ;
* " with  quota" version of activity equation
* same comments as for activity apply


inteq_Q(i,r)$(iq(i,r))..
*linked with INT_Q
       INT_Q(i,r)*inte0_Q(i,r)*(PINT(i,r)**(1/(1+rhoprod(i,r))))
       =e=
      (P_Q(i,r) - LAMBDA_Q(i,r)-T_GES(r)*em(i,r))**(1/(1+rhoprod(i,r)))*
         (app(i,r)**(-rhoprod(i,r)/(1+rhoprod(i,r))))*(deltap(i,r)
                       **(1/(1+rhoprod(i,r))))* XD_Q(i,r)*xd0_Q(i,r) ;

* " with  quota" version of inteq  equation
* same comments as for inteq  apply

vaeq_Q(i,r)$(iq(i,r))..
*linked with VA_Q
      VA_Q(i,r)*va0_Q(i,r)*(PVA(i,r)**(1/(1+rhoprod(i,r))))
          =e=
      (P_Q(i,r)
          - LAMBDA_Q(i,r)-T_GES(r)*em(i,r))**(1/(1+rhoprod(i,r)))
         *(app(i,r)**(-rhoprod(i,r)/(1+rhoprod(i,r))))
             *((1-deltap(i,r))**(1/(1+rhoprod(i,r))))
                  * XD_Q(i,r)*xd0_Q(i,r) ;

* " with  quota" version of vaeq equation
* same comments as for vaeq apply


pfmxq(f,i,r)$(factor0_Q(f,i,r) ne 0 and iq(i,r))..
* linked with FACTOR_Q
   FACTOR_Q(f,i,r)*factor0_Q(f,i,r)*PVA(i,r)**(-1/(1+rhop(i,r)))
   =e=
((ap(i,f,r)/(ad(i,r)**rhop(i,r)))**(1/(1+rhop(i,r))))
                         *VA_Q(i,r)*va0_Q(i,r)
                         *((PFACTOR(f,i,r)+ lambda(f,i,r))  *(1+tfac(f,i,r))
                             )**(-1/(1+rhop(i,r))) ;

* "with qotas " version of profitmax
* same comments apply

factor_Q.fx(f,i,r)$(factor0_Q(f,i,r) eq 0) =0;
* in case SAM entry is void;


Quotaeq(i,r)$(iq(i,r))..
* Linked with LAMBDA_Q
Quota(i,r)=G= xd_Q(i,r)*xd0_Q(i,r) ;

* defines production quotas

Equation Em_quotaeq(r);
EM_Quotaeq(r)..
           EM_QUOTA(r)*sum(i,xd0(i,r)+xd0_Q(i,r))
           =G=
           sum(i,Em(i,r)*(xd(i,r)*xd0(i,r) +xd_Q(i,r)*xd0_Q(i,r))) ;

***Greenhouse effect emission quotas  (prsently inactive )
* endogenous tax situation

T_GES.fx(r) = 0;
***Greenhouse effect emission quotas  (prsently inactive )
* exogenous tax situation

Armington(i,r)..
* linked with P
         P(i,r)
         =e=
         (((1/ac(i,r))*((delta(i,r)**(1/(1+rhoc(i,r))))
         *((PM(i,r)*(1+TMVAR(i,r)))**(rhoc(i,r)/(1+rhoc(i,r))))
         + ((1-delta(i,r))**(1/(1+rhoc(i,r))))
         *( PD(i,r)**(rhoc(i,r)/(1+rhoc(i,r)))) )
         **((1+rhoc(i,r))/rhoc(i,r)))$(((xdt_1(i,r)+xdt_Qt_1(i,r)) ne 0)))
              +( (PM(i,r)*(1+TMVAR(i,r)))$((xdt_1(i,r)+xdt_Qt_1(i,r)) eq 0)) ;

* Armington states the price P of composite good (mix of domestic and foreign
*  commodity) is a CES  aggregate of foreign and domestic commodity
* Notice aggregation of foreign commodity is made in two steps:
* step 1 defines a "consumption commodity" (price P) from a mix of foreign
* (price PM) and domestic (Price PD)  production
* Step 2 defines foreign commodity (price PM) from a mix of productions from
* various origins (price PD, in region of origin, but for taxes and
* transportation costs )
* Here, we are concerned by step 1.
* Recall :    TMVAR(i,r)= tariff rates in region r on aggregate import of i
*             rhoc(i,r)=  Armington function exponent
*             ac(i,r) = Armington function shift parameter
*             delta(i,r) = Armington intensity parameter


costmin(i,r)..
* linked with XXD
        XXD(i,r)*xxd0(i,r)
              =e=
       ((XM(i,r)*xm0(i,r)
           *((PD(i,r)/(PM(i,r)*(1+TMVAR(i,r)))*delta(i,r)/(1-delta(i,r)))
            **(-1/(1 + rhoc(i,r))) )
                                      )*((xdt_1(i,r)+xdt_Qt_1(i,r)) ne 0)) ;
* Costmin states the first order condition for cost minimisation of
* aggregate commodity i, subject to Armington   equation
* recall:   XXD(i,r) = domestic sales , price P
*           XM(i,r) = aggregate imported commodity i in region r , price PM
* Domestic production is a parameter (xdt_1), because it comes from last year
* delta, rhoc : Armington function parameters
*


armington2(i,r)..
* linked with PM
                  PM(i,r)
                  =e=
                 (1/aco(i,r))*
                              (sum (rr, deltao(i,r,rr)
                              *((PMO(i,r,rr)*ert_1(r)*(1+tm(i,r,rr)))**
                              (rhoco(i,r)/(1 + rhoco(i,r)))) )
                               **((1+rhoco(i,r))/rhoco(i,r)));
* Armington2 defines PM as a CES  aggregate  of different origins for
* commodity i (step 2 in Armington equation comment above)
* PM(i,r) is the price of aggregate imported commodity i ;
* PMO is the FOB price of i in the country of origin
* rhoco, deltao, are parameters of the aggregation function.
* tm stands for import taxes, which modify FOB price PMO


costmin2(i,r,rr)$((M0(i,r,rr) ne 0) )..
*   linked with M
          M(i,r,rr)*m0(i,r,rr)
          =e=
         (aco(i,r)**(-rhoco(i,r)/(1 + rhoco(i,r)))
              *(PM(i,r)/(PMO(i,r,rr)*ert_1(r)*(1+tm(i,r,rr))))**
            (1/(1 + rhoco(i,r)))*deltao(i,r,rr)*XM(i,r)*xm0(i,r))
              *(m0(i,r,rr) ne 0)   ;

* costmin2 is the equivalent in step 2 of costmin for  step 1 of aggregation
* same comments apply
* Notice M is the volume of import index  for commodity i produced in rr,
* and consumed in r;
* PM is the price of the foreign i commodity aggregate over origins
* XM is the voume index of this aggregate
* PMO is the FOB price of i produced in rr and delivered in r (volume M)
* rhoco, deltao, and aco are parameters of Armington function


M.fx(i,r,rr)$((m0(i,r,rr) eq 0))= 0.0;
* if no entry in original SAM matrix

pshareeq(pf_en,as,r)$(share(pf_en,as))..
* linked with PSHARE
  sum(asec, xfactor(pf_en,asec,r))$(ord(as) eq 1)
     + sum(i$(ord(i) ge 11 and ord(i) le 14),xfactor(pf_en,i,r))$(ord(as) eq 3)
                                  + xfactor(pf_en,"wood",r)$(ord(as) eq 4)
                                  + xfactor(pf_en,"manufac",r)$(ord(as) eq 5)
                                  + xfactor(pf_en,"ressource",r)$(ord(as) eq 6)
                                  + xfactor(pf_en,"service",r)$(ord(as) eq 7)
                      =e=
  sum(asec, FACTOR_Q(pf_en,asec,r)*factor0_Q(pf_en,asec,r)
    + FACTOR(pf_en,asec,r)*factor0(pf_en,asec,r))$(ord(as) eq 1)
    + sum(i$(ord(i) ge 11 and ord(i) le 14),
                      (FACTOR(pf_en,i,r)*factor0(pf_en,i,r)))$(ord(as) eq 3)
    +(FACTOR(pf_en,"wood",r)*factor0(pf_en,"wood",r))$(ord(as) eq 4)
    +(FACTOR(pf_en,"manufac",r)*factor0(pf_en,"manufac",r))$(ord(as) eq 5)
    +(FACTOR(pf_en,"ressource",r)*factor0(pf_en,"ressource",r))$(ord(as) eq 6)
    +(FACTOR(pf_en,"service",r)*factor0(pf_en,"service",r))$(ord(as) eq 7)
;

* computation of   endogenous  factor shares , generated for endogenous
*  price factors only
* recall: asec(i)    agricultural sectors
* xfactor is the parameter giving the quantity of factor available
* states that factor use must be less than factor availability
* and determines FACTOR when a factor can be shifted from one use to another

PSHARE.fx(f,as,r)$(not share(f,as)) = 0;


equation pfactoreq(pf_en,i,r)     ;


pfactoreq(pf_en,i,r)$(xfactor(pf_en,i,r) ne 0)..
* linked with PFACTOR
      PFACTOR(pf_en,i,r)
      =e=
      PLABSKIL(i,r)$(ord(pf_en) eq 2)
      + PCAPITAL(i,r)$(ord(pf_en) eq 3)
      +  PSHARE(pf_en,"agr",r)$((ord(pf_en) eq 1)and (ord(i) le  9))
      + PSHARE(pf_en,"indalim",r)
                      $((ord(pf_en) eq 1)and (ord(i) ge 11 and ord(i) le 14 ))
      + PSHARE(pf_en,"bois",r)$((ord(pf_en) eq 1)and (ord(i) eq 15 ))
      + PSHARE(pf_en,"man",r)$((ord(pf_en) eq 1)and (ord(i) eq 16 ))
      + PSHARE(pf_en,"enr",r)$((ord(pf_en) eq 1)and (ord(i) eq  10))
      + PSHARE(pf_en,"serv",r)$((ord(pf_en) eq 1)and (ord(i) eq  17))
      + PSHARE(pf_en,"agr",r)$((ord(pf_en) eq 4)and (ord(i) le  9))
      + PSHARE(pf_en,"agr",r)$((ord(i) le  9) and  (ord(pf_en) eq 5))
      + PSHARE(pf_en,"enr",r)$((ord(i) eq  10) and  (ord(pf_en) eq 5))
      ;
* pfactoreq determines the price of the aggregate FACTOR variable
* as used to produce commodity i
* recall equations profitmax and pshareq above require this aggregate
*
PFACTOR.fx(pf_en,i,r)$(xfactor(pf_en,i,r) eq 0)=0  ;
PFACTOR.fx(pf_ex,i,r)=1  ;
PSHARE.fx(f,as,r)$(not share(f,as)) = 0;
LAMBDA.fx(pf_en,i,r) = 0;
LAMBDA.fx(pf_ex,i,r)$(xfactor(pf_ex,i,r) eq 0) = 0;


Equation pcapitaleq(i,r);

pcapitaleq(i,r)..
* linked with PCAPITAL
       xfactor("capital",i,r)
                      =e=
       FACTOR("capital",i,r)*factor0("capital",i,r)
       + FACTOR_Q("capital",i,r)*factor0_Q("capital",i,r);

* pcapitaleq states that capital use must not exceed capital availability
* Necessary to take account of the fact that some production under quotas may
* be produced in excess of quotas, although at a different price

Equation plabskileq(i,r);

plabskileq(i,r)..

*Linked with PLABSKIL
           xfactor("labskil",i,r)
                      =e=
           FACTOR("labskil",i,r)*factor0("labskil",i,r)
           +   FACTOR_Q("labskil",i,r)*factor0_Q("labskil",i,r);
* same remark as for pcapital above


*demand block
 cinteq(i,j,r)..
* linked with CINT
 CINT(i,j,r) =e= io(i,j,r)*(INT_Q(i,r)*inte0_Q(i,r) + INT(i,r)*inte0(i,r));
* definition of CINT (Quantity of commodity i used by activity j in country r),
* for the sum of under quota and out of quotas productions

 cdeq(h,i,r)..
* Linked with HHDEM
 HHDEM(h,i,r)*hhdem0(h,i,r) =e=  consmin(h,i,r) +
        (conspar(h,i,r)/(P(i,r)*(1+tc(i,r))))*((1-mps(h,r))*Y(h,r)*y0(h,r)
         - sum(j,P(j,r)*(1+tc(j,r))*consmin(h,j,r))) ;
* First order condition for households optimality  under LES utility function;
* consmin is minimum consumption; mps = marginal propensity to save
* conspar = utility function intensity parameter (= maginal shares of i in
*                         household h region r  consumption)
* tc: consumption tax rate ; Y = index of income; y0 : initial income

 income(h,r)..
* linked with Y
 Y(h,r)*y0(h,r)
    =e=
  sum(pf_ex$pfnonlag(pf_ex),
     endow(pf_ex,h,r)*(1-tf(pf_ex,r))
               *sum(i,(PFACTOR(pf_ex,i,r)+LAMBDA(pf_ex,i,r))
                     *(         FACTOR_Q(pf_ex,i,r)*factor0_Q(pf_ex,i,r)
                              + FACTOR(pf_ex,i,r)*factor0(pf_ex,i,r))))
  + sum(pf_en$pfnonlag(pf_en),
     endow(pf_en,h,r)*(1-tf(pf_en,r))
               *sum(i,(pfactor(pf_en,i,r))
                     *(         FACTOR(pf_en,i,r)*factor0(pf_en,i,r)
                              + FACTOR_Q(pf_en,i,r)*factor0_Q(pf_en,i,r))))
  + sum(pf_lag, yft_1(pf_lag,h,r))+savt_1(h,r);

* Determination of household income;
* Income is the sum of revenue from factors (endogenous and exogenous),
* augmented by what remains from previous year
* recall: endow is household factors endowment

 hhsaveq(h,r)..
* linked with HHSAV
         HHSAV(h,r)*hhsav0(h,r) =e= mps(h,r)*Y(h,r)*y0(h,r) ;
* Determination of savings: income time marginal propensity to save (mps)

 greq(r)..
* linked with GR
 GR(r)*gr0(r)
          =e=
 TARIFF(r)+DUTY(r)+ygovt_1(r)
   +sum(i,tcg(i,r)*P(i,r)*GOVDEM(i,r)*govdem0(i,r))
   +sum((h,i), P(i,r)*tc(i,r)*HHDEM(h,i,r)*hhdem0(h,i,r))
   + sum(pf_ex$pfnonlag(pf_ex), tf(pf_ex,r)
             *sum(i,(PFACTOR(pf_ex,i,r)+LAMBDA(pf_ex,i,r))
                                 *(FACTOR(pf_ex,i,r)*factor0(pf_ex,i,r)
                                       + FACTOR_Q(pf_ex,i,r)
                                                  *factor0_Q(pf_ex,i,r))))
   + sum(pf_en$pfnonlag(pf_en), tf(pf_en,r)
             *sum(i,(PFACTOR(pf_en,i,r))
                        *(FACTOR(pf_en,i,r)*factor0(pf_en,i,r)
                               +FACTOR_Q(pf_en,i,r)*factor0_Q(pf_en,i,r) )))
   + sum(i,sum(j, io(i,j,r)*P(j,r)*ti(i,j,r)
                           *(INT(i,r)*inte0(i,r)+INT_Q(i,r)*inte0_Q(i,r)  )))
   - (sum(i$(ord(i) gt 9)  ,PD(i,r)*to(i,r)*XD(i,r)*xd0(i,r)))
   - (sum(i$(ord(i) le 9 and not pgarant(i,r)and not pinterv(i,r)) ,
                                                (PD(i,r))*to(i,r)*xdt_1(i,r)))
   + sum(i, tmvar(i,r) * PM(i,r) * XM(i,r)*xm0(i,r))
   - sum(i$(iq(i,r)), (P_Q(i,r) - PD(i,r))*xdt_Qt_1(i,r))
   - sum(i$(pgarant(i,r)),stock(i,r)*PD(i,r))
   + T_GES(r)*sum(i,Em(i,r)*(XD(i,r)*xd0(i,r) +XD_Q(i,r)*xd0_Q(i,r)))
   + sum(pf_ex,
         sum(i,(PFACTOR(pf_ex,i,r)+LAMBDA(pf_ex,i,r))
                     *tfac(pf_ex,i,r) *(FACTOR(pf_ex,i,r)*factor0(pf_ex,i,r)
                                 + FACTOR_Q(pf_ex,i,r)*factor0_Q(pf_ex,i,r))))
   + sum(pf_en$(ord(pf_en) ne 3 ),
         sum(i,(pfactor(pf_en,i,r))* tfac(pf_en,i,r)
                        *(FACTOR(pf_en,i,r)*factor0(pf_en,i,r)
                                 +FACTOR_Q(pf_en,i,r)*factor0_Q(pf_en,i,r) )))
;

* Government revenue is made of taxes on many things :
*        - DUTY's and TARIFF's  of any kind (see below) and previous year
* savings
*        - Taxes on government demand
*        - Taxes on consumption   (rate in tc)
*        - Taxes on factors (rates in tf when lagged, in tfac if no lag)
*        - Taxes on intermediate uses (rates in ti)
*        - Taxes less subsidies  on output (rates in to);  Notice commodities
* being taxed or subsidized are not the sale; Notice also some lags in time.
*        - Taxes less subsidies on exports
*        - Taxes on imports  (rate tmvar)
*        - Deficiency payements for quotas are substracted
*        - Cost of stockpiling are substracted
*





 gruse(r)..
* linked with GOVSAV
           sum(i, P(i,r)*(1+tcg(i,r))*GOVDEM(i,r)*govdem0(i,r)) + GOVSAV(r)
            =e=
            GR(r)*gr0(r)
                               ;
* gruse(r) determines government savings : expenses + saving = income


 gdeq(i,r)..
* liked with GOVDEM
                P(i,r)*(1+tcg(i,r))*GOVDEM(i,r)*govdem0(i,r)
                 =e=
                 gles(i,r)*GR(r)*gr0(r) ;
*gdeq(i,r)        Government demand   determination
* recall:  gles(i,r)      Government consumption shares
*          GR: government revenue (index)
*          gr0 : government revenue, initial
* all government expenses are proportionnal

 tariffdef(r)..
* linked with TARIFF
                  tariff(r)
                   =e=
                   sum(i, sum(rr, tm(i,r,rr)*M(i,r,rr)*m0(i,r,rr)
                                                *PMO(i,r,rr)*ert_1(r))) ;
*   tariffdef(r)     Tariff revenue determination, as function of exports
*                    subject to taxes, and prices
*

 dutydef(r)..
*linked with DUTY
                  DUTY(r)
                  =e=
                   sum((i,rr), te(i,r,rr)*M(i,rr,r)*m0(i,rr,r)*(PD(i,r))) ;
* by definition, DUTY is the sum of import taxes in value time  the tax
*  rater te

 totsav(r)..
*linked with SAVINGS
                   SAVINGS(r)*saving0(r)
                   =e=
                   sum (h,HHSAV(h,r)*hhsav0(h,r)) + GOVSAV(r) ;
* Total savings are sum of private (HHSAVE)  and government (GOVSAV) savings
* Indexes are multiplied by base year volumes

*Composite domestic market :

 Agg_dem(i,r)..
*linked with X
       X(i,r)*x0(i,r)
       =e=
       sum(j,CINT(j,i,r))  +
       sum(h,HHDEM(h,i,r)*hhdem0(h,i,r))+ GOVDEM(i,r)* govdem0(i,r)
       + invt_1(i,r)
       + (alph(r)*sum((j,rr,rr2),M(j,rr,rr2)*M0(j,rr,rr2)
         *tmarg(j,rr,rr2)*PMO(j,rr,rr2) /(1+tmarg(j,rr,rr2))))$(ord(i) eq 17);
* aggregate demand X (index time base year ) equals :
*      - households demand + Government demand
*      - investments decides in t-1
*      - transportation margins (  alph(r)= Transport margin distribution,
* tmarg =  unit transportation cost between rr and rr2 as defined in SAM  )

*market clearing    equation:

 equildom(i,r)..
* linked with PD
               (xdt_Qt_1(i,r)$(iq(i,r)))
                + (stockt_1(i,r)$pgarant(i,r) )
                + (xdt_1(i,r)  $ (ord(i) le 9))
                +  (XD(i,r)*xd0(i,r)$ (ord(i) gt 9))
                 =e=
                    (XXD(i,r)*xxd0(i,r))+sum(rr,M(i,rr,r)*m0(i,rr,r))
                     +  (STOCK(i,r)$pgarant(i,r)) ;
                  ;
* equildom states domestic market is in equilibrium in r  for each i  :
*  demand (XXD, domestic demand + M(i,rr,r), exports from r to rr,
* + STOCK if any made this year , equals supply, that is :
* stock (if any ) from last year, + supply from last year (xdt-1) if
* i is  agricultural, + supply of this year if i is non agricultural
*




equations  Stockeq(i,r);

stockeq(i,r)$pgarant(i,r)..
* linked with STOCK
                     PD(i,r) =G= pd0(i,r);

* stockeq means that, if price is guaranteed, current price must be greater
* guaranty level

equation pinterveq(i,r);

pinterveq(i,r)$pinterv(i,r)..
*  linked with INTERV
PD(i,r)+INTERV(i,r) =G= pitvn(i,r);

* This is the deficiency payement equation: if current price is less than
* intervention price, then government gives a subsidy INTERV; Notice
* INTERV is a unit deficiency payement per unit of output


*international market
 extbal(r)..
    TRADBAL(r)
    =e=
    sum(rr,sum(i,M(i,rr,r)*m0(i,rr,r)*PD(i,r) *(1+te(i,r,rr))))
    -sum(rr,sum(i, M(i,r,rr)*m0(i,r,rr)*PMO(i,r,rr)*ert_1(r)))
    + (alph(r)*sum((j,rr,rr2),M(j,rr,rr2)*M0(j,rr,rr2)
       *tmarg(j,rr,rr2)*PMO(j,rr,rr2)  /(1+tmarg(j,rr,rr2))))

;

* In the absence of rate of exchange, the external balance of trade
* must be balanced in each region. However, a variation TRADBAL is
* accepted.
* TRADBALL is the value of export from r to rr,  less value of imports
* from rr to r
* transportation margins and import taxes being paid by importer augment
*  the trade balance

 model id3  mcp model structure /

   pinterveq.INTERV,
   activity.XD,
   vaeq.VA,
   activity_Q.XD_Q,
   vaeq_Q.VA_Q,
   pinteq.PINT,
   armington.P,
   armington2.PM  ,
   VA_price.PVA,
   absorption.XM,
   pedef.PMO,
   costmin.XXD,
   costmin2.M,
   profitmax.FACTOR,
   inteq.INT,
   quotaeq.LAMBDA_Q,
   pfmxq.FACTOR_Q,
   inteq_Q.INT_Q,
*   facsupen.pfactor,
*   facsupex.lambda,
pcapitaleq.PCAPITAL,
plabskileq.PLABSKIL,
*plabunskeq.plabunsk,
pfactoreq.PFACTOR,
*lambdaeq.lambda,
pshareeq.PSHARE,
*lambshareq.lambshare,
   cinteq.CINT,
   income.Y,
   hhsaveq.HHSAV,
   cdeq.HHDEM,
   tariffdef.TARIFF,
   dutydef.DUTY,
   greq.GR,
   gdeq.GOVDEM,
   gruse.GOVSAV,
   totsav.SAVINGS,
   agg_dem.X,
   equildom.PD,
*   tmvareq.tmvar,
   stockeq.STOCK,
*   lbdxxq.lambda_xxd,
   extbal.TRADBAL
*Em_quotaeq.T_ges

 / ;
*-------------------------------------------------------------------------------
* Path is called a first time, to get an initial solution free of rounding
*  errors
* [testing repository: commented out, a solver limit]
* option iterlim=300000;
id3.holdfixed = 1;
* [testing repository: commented out, a solver selection or option file]
* option nlp = conopt;
* id3.optfile=1;
* [testing repository: commented out, a solver limit]
* id3.workspace=100;

*option iterlim = 0;
solve id3 using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';
* --- begin storini.txt (folded in from the MCPLIB file)
*storage of initial value

parameters
Btariff(r) solution of T0
 Bduty
 Btradbal(r)
 Bpfactor(f,i,r)
 Blambda(pf_ex,i,r)
 BlambdaQ(i,r)
 Bpshare(pf_en,as,r)
 Bpcapital(i,r)
bfactor_Q(f,i,r)
 Bplabunsk(i,r)
   Bpd(i,r)
  Bpm(i,r)
   Bpmo(i,r,rr)
  Bp(i,r)
* modifier quand on aura inclu les taxes
  Bpva(i,r)
  Bpx(i,r)
   Bpxd(i,r)
   Bxd_q(i,r)
   Bx(i,r)
Bxd(i,r)
  bxxd(i,r)
   bxm(i,r)
  bm(i,r,rr)
   bva(i,r)
   bva_Q(i,r)

  bpint(i,r)
   bcint(i,j,r)
   bfactor(f,i,r)
   bint(i,r)
   bint_Q(i,r)
   bhhdem(h,i,r)
   bgovdem(i,r)
   by(h,r)
   bgr(r)
   bhhsav(h,r)
   bgovsav(r)
   bsavings(r);

Btariff(r)= tariff.l(r) ;
 Bduty(r)=  duty.l(r)  ;
 Btradbal(r)=   tradbal.l(r) ;
 Bpfactor(f,i,r) =  pfactor.l(f,i,r);
 Blambda(pf_ex,i,r)=  lambda.l (pf_ex,i,r) ;
 BlambdaQ(i,r) = lambda_Q.l(i,r);

 Bpshare(pf_en,as,r)=  pshare.l(pf_en,as,r);
 Bpcapital(i,r)=  pcapital.l(i,r) ;
 Bplabunsk(i,r) = plabunsk.l(i,r) ;
   Bpd(i,r)=pd.l(i,r);
  Bpm(i,r)= pm.l(i,r) ;
   Bpmo(i,r,rr)=pmo.l(i,r,rr) ;
  Bp(i,r) = p.l(i,r) ;
* modifier quand on aura inclu les taxes
  Bpva(i,r)=pva.l(i,r) ;
  Bpx(i,r)= x.l(i,r)  ;
   Bxd(i,r)=xd.l(i,r) ;

Bx(i,r)=x.l(i,r) ;
   Bxd_q(i,r)=xd_Q.l(i,r)  ;

  bxxd(i,r)= xxd.l(i,r) ;
   bxm(i,r)=xm.l(i,r) ;
  bm(i,r,rr)= m.l(i,r,rr) ;
   bva(i,r)=va.l(i,r)   ;
   bva_Q(i,r)= va_Q.l(i,r) ;
    bfactor_Q(f,i,r)= factor_Q.l(f,i,r)   ;
*  bpint(i,r)= pint.l(i,r) ;
   bcint(i,j,r)= cint.l(i,j,r);
   bfactor(f,i,r)=factor.l(f,i,r);
   bint(i,r)=   int.l(i,r) ;
bint_Q(i,r)=int_Q.l(i,r);
bhhdem(h,i,r)=hhdem.l(h,i,r) ;
   bgovdem(i,r) =govdem.l(i,r);
   by(h,r)=y.l(h,r) ;
   bgr(r)= gr.l(r) ;
   bhhsav(h,r)=hhsav.l(h,r) ;
   bgovsav(r) = govsav.l(r);
   bsavings(r)=savings.l(r);
* --- end storini.txt
* storini is an auxiliary file keeping record of the starting solution
*===============================================================================
* output files definition
* reladef ties a set of files with existing files
* resinit writes run specification (name of file, time, date, etc.. )
* on the files

* --- begin resladef.gms (folded in from the MCPLIB file)

**JMB output files 
*============================= output file list

file resp /'reslap.txt'/;
file resq /'reslaq.txt'/;
file resu /'reslau.txt'/;
file ress /'reslas.txt'/;
file resf /'reslaf.txt'/;
*===========================initialisation 


*================================================
*
* end output files initialisation
*
*================================================

resp.ap=1;
resq.ap=1;
resu.ap=1;
ress.ap=1;
resf.ap=1;
* --- end resladef.gms
* --- begin resinit.gms (folded in from the MCPLIB file)
*===========================initialisation 

*===resp : resultats sur les prix des biens 
put resp;
resp.pw=5000;
resp.ps=130;
resp.ND=2;
resp.LW=10;
if (((resp.cc <= 1) and resp.ll <=1) , 
              put ' file ;date ;hours ;region  ;time ;';
              
              loop(r,loop(i, put  i.tl  ';' ));

             
              put /;) ; 

*===resq : resultats sur les quantites de biens 
put resq;
resq.pw=5000;
resq.ps=130;
resq.ND=2;
resq.LW=10;
if (((resq.cc <=1) and resq.ll <=1) ,
 put ' file ;date ;hours ;region  ;time ;';
 
              
		  loop(r,loop(i, put  i.tl  ';' ));
              put /;) ; 


*===resu : resultats sur les utilites et les valeurs ajoutes 
put resu;
resu.pw=32000;
resu.ps=130;
resu.ND=0;
resu.LW=6;
if (((resu.cc <= 1) and resu.ll <=1) , 
               put ' file ;date ;hours ;region  ;time ;';
		  put 'VA_1 ; VA_2 ; VA_3  ; '            
		  loop(h, put 'Ut_',  h.tl, ';';);
              put 'GR  ;';
              put /;) ; 

*=== ress : resultats sur les stocks 
put ress;
ress.pw=32000;
ress.ps=130;
ress.ND=2;
ress.LW=6;

if (((ress.cc <=1) and ress.ll <=1) , 
 put ' file ;date ;hours ;region  ;time ;';

 loop(ii, put 'ST', ii.tl ';' );
 put /;) ; 


*=== resf : resultats sur les prix de facteurs 
put resf;
resf.pw=32000;
resf.ps=130;
resf.ND=2;
resf.LW=3;
resf.nw=6;
if (((resf.cc <= 1) and resf.ll <= 1) , 
 put ' file ;date ;hours ;region  ;time ;';


		  loop(i, loop(f, put f.tl, i.tl, ';'); );
              put /;) ; 




**end put jmb

*================================================
*
* end output files initialisation
*
*================================================
* --- end resinit.gms

*================================= additional parameters definition
* these parameters are necessary for module 2 and for loops
*
scalar per;
parameter revEU(t,h) households income;
parameter revUSA(t,h) households income;
parameter revRDM(t,h) households income;

parameter U(h,r) household utility ;
parameter resvaRDM(t,as);
parameter resvaUSA(t,as);
parameter resvaEU(t,as);
parameter remcap(i,r,t);
* not for immediate use
parameter opti(i,r,t);
* not for immediate use
parameter Tinves(r,t);
parameter rinves(r);
parameter Trinves(r,t);
parameter Tinvt_1(i,r,t);
parameter invt_10(i,r)    ;
parameter tstock(i,r,t);
parameter sumasset(r);
parameter assetdes(i,r);
parameter varprofcor(i,r);
parameter corvarprof(i,r);
parameter dispo(r);
parameter checkass(r);
parameter riskprof(i,r);
parameter varprof0(i,r);
* parameter definition and display for check out
invt_10(i,r)=invt_1 (i,r);
Tinvt_1(i,r,"t0")=invt_10(i,r);
trinves(r,"t0")=inves0(r);
tinves(r,"t0")=inves0(r);
display tm,te,to,ti,tc,tf,tinv ;
*===============================================================================
*===============================================================================
* simplified module 2
* initial values


* exogenous parameters
Texprof(k,r,"t0") = 0.2;
Texprof("service",r,"t0") = 0.13;
Texprof(asec,r,"t0") = .09;
Rpfactor0("capital",i,r)=1;
exprof("cash",r)=0;

rk(asec,"UE")=0.068130639;
rk(asec,"USA")=0.093673158;
rk(asec,"RDM")=0.101150248;
rk(psec,"UE")=0.164274601;
rk(psec,"USA")=0.166398749;
rk(psec,"RDM")=0.139170273;
rk("service","UE")=0.245270302;
rk("service","USA")=0.120436918;
rk("service","RDM")=0.120115919;
rk("ressource","UE")=0.164274601;
rk("ressource","USA")= 0.166398749;
rk("ressource","RDM")=0.139170273;

* recall :rk = capital profitability rate

varprof0("service",r)= 25E-2;

* recall : varprof = variance of profit
*-------------------------------------------------------------------------------
* profitability of capital as result of  module 1

Rintcons(i,r,"t0")=
   sum(j, io(i,j,r)*P.l(j,r)*(1+ti(i,j,r))) *(INT.l(i,r) *inte0(i,r)
                                              +INT_Q.l(i,r) *inte0_Q(i,r)) ;
Rfactcost(i,r,"t0")=sum(pf_ex, (PFACTOR.l(pf_ex,i,r)
          +LAMBDA.l(pf_ex,i,r))*(1+tfac(pf_ex,i,r))
              *(FACTOR.l(pf_ex,i,r)*factor0(pf_ex,i,r)
                      +FACTOR_Q.l(pf_ex,i,r)*factor0_Q(pf_ex,i,r) ))
          +  PFACTOR.l("labskil",i,r)*(1+tfac("labskil",i,r))
               *( FACTOR.l("labskil",i,r)*factor0("labskil",i,r)
                       + FACTOR_Q.l("labskil",i,r)*factor0_Q("labskil",i,r) )
     +  PFACTOR.l("labunsk",i,r)*(1+tfac("labunsk",i,r))
               *(FACTOR.l("labunsk",i,r)*factor0("labunsk",i,r)
                        +FACTOR_Q.l("labunsk",i,r)*factor0_Q("labunsk",i,r))
     +  PFACTOR.l("land",i,r)*(1+tfac("land",i,r))
               *(FACTOR.l("land",i,r)*factor0("land",i,r)
                        +FACTOR_Q.l("land",i,r)*factor0_Q("land",i,r))
     +  PFACTOR.l("nat-ress",i,r)*(1+tfac("nat-ress",i,r))
               *(FACTOR.l("nat-ress",i,r)*factor0("nat-ress",i,r)
                        +FACTOR_Q.l("nat-ress",i,r)*factor0_Q("nat-ress",i,r))
;
Rprodval(i,r,"t0")=(XD.l(i,r)*xd0(i,r)*PD.l(i,r)*(1+to(i,r)))$(ord(i)gt 9)
  + (xdt_1(i,r)*PD.l(i,r)*(1+to(i,r)))
                    $((ord(i) le 9)and  not pgarant(i,r) and not pinterv(i,r))
+ P_Q(i,r)*xdt_Qt_1(i,r)
+ (xdt_1(i,r)*PD.l(i,r))$((ord(i) le 9)and  pgarant(i,r))
+ (xdt_1(i,r)*(PD.l(i,r)+INTERV.l(i,r)))$((ord(i) le 9)and  pinterv(i,r))
;
*

Rreturn(i,r,"t0")=  Rprodval(i,r,"t0") -Rfactcost(i,r,"t0")-Rintcons(i,r,"t0");
Rpfactor("capital",i,r,"t0") =
      ((( Rreturn(i,r,"t0")/(1+tfac("capital",i,r)))
          /((FACTOR.l("capital",i,r)*factor0("capital",i,r)
                   +factor_Q.l("capital",i,r)*factor0_Q("capital",i,r))))
                   $((factor0_Q("capital",i,r)+ factor0("capital",i,r)) ne 0)
                                      );
*


proft_1(i,r)=Rpfactor("capital",i,r,"t0")*rk(i,r)
                                  *(Rpfactor("capital",i,r,"t0") gt 0)  ;
exprof(i,r)= proft_1(i,r)/sum(j,imat(j,r)*(1+tinv(j,r))*p.l(j,r) )   ;
Texprof(k,r,"t0") = exprof(k,r);
* recall : exprof(k,r) : Expected profit in sector k region r as a result
*                                                                 of module 1
display exprof ;


*avers(r)=1/inves0(r)*sum(i,exprof(i,r)/varprof(i,r));
*-------------------------------------------------------------------------------


  landa.l(r)=1;
*=======================================equation module 2
*=========================================================

eqliquid(r)..   sum(k,ASSET(k,r))-inves(r)  =e=   0  ;
* total asset change equals investment in each region

eqlmgr(i,r)..  ASSET(i,r)=l= 0.5*(xfactor("capital",i,r)/rk(i,r));
* assets must be at least previous quantity less depreciation


obj.. sum(r,sum(k,(1+exprof(k,r)) *ASSET(k,r) )
              -0.5*avers(r)
             *sum(k,
              (ASSET(k,r)**2)*varprof(k,r))
                  )
                        =e=OMEGA  ;

model id3m2 / eqliquid,eqlmgr, obj/;

id3m2.holdfixed = 1;
*
*=================================END OF MODEL ID3M2
*-------------------------------------------------------------------------------
* Computation of recursive variables in the loop
parameter beta(i,r);
rkdepr(i,r)=  depr(i,r)* (xfactor ("capital",i,r)/rk(i,r))         ;
Kdepr(i,r)= depr(i,r)* xfactor("capital",i,r)         ;
*asset.l(i,r)=exprof(i,r)/(avers(r)*varprof(i,r));
*rkdepr(i,r) : (deflated) value of capital depreciation current year
*
totdepr(r)=sum(i,rkdepr(i,r));
*rkdepr(i,r)      (deflated) value of capital depreciation current year
dispo(r)=(inves0(r)-totdepr(r))/totdepr(r);
* available quantity of capital = initial - depreciation + investment
assetdes(i,r)=(1+dispo(r))*rkdepr(i,r);
*rkdepr(i,r)      (deflated) value of capital depreciation current year
beta("service",r)=exprof("service",r)/varprof0("service",r)  ;
avers(r)= beta("service",r)/assetdes("service",r);
beta(i,r)=avers(r)*assetdes(i,r);

varprof(i,r)=  exprof(i,r)/beta(i,r);
varprof0(i,r)= varprof(i,r);
*===============================================================================
*===============================================================================
* boucle recursive
loop(t $(ord(t) gt 1 AND ord(t) lt 25),
display PFACTOR.l;


display pd0,p_Q,pitvn   ;


Money=1.05*money  ;
* solve module 1
per=ord(t)-1;
id3.scaleopt =1;

* --- begin scalinglag.gms (folded in from the MCPLIB file)

*======================================================================


*beg  scaleopt jmb               $$$$$$$$$$$$$$$$

activity.scale(i,r)=1E3   ;
vaeq.scale(i,r)=1E4;
activity_q.scale(i,r)=1E4;
vaeq_Q.scale(i,r)=1E2;
pinteq.scale(i,r)=1;
armington.scale(i,r)=1;
armington2.scale(i,r)=1;
va_price.scale(i,r)=1;
absorption.scale(i,r)=1E6;
pedef.scale(i,r,rr)=1;
costmin.scale(i,r)=1E6;
costmin2.scale(i,r,rr)=10*max(1,M0(i,r,rr));
profitmax.scale(f,i,r)= 1E5;
inteq.scale(i,r)=1E6;
quotaeq.scale(i,r)=1E5;
pfmxq.scale(f,i,r)=1E3;
inteq_Q.scale(i,r) =1E6;
pcapitaleq.scale(i,r)=1E4;
*plabskileq.scale(i,r)=1E3;
pfactoreq.scale(pf_en,i,r)=1     ;
pshareeq.scale(f,as,r)=1E5;
cinteq.scale(i,ii,r)=100;
income.scale(h,r)=1E-2;
hhsaveq.scale(h,r) =1E6;
cdeq.scale(h,i,r)=1;
tariffdef.scale(r)=1E3;
*dutydef.scale(r)=1E2;
greq.scale(r)=1E4;
totsav.scale(r)=1E6;
gruse.scale(r)=1E5;
agg_dem.scale(i,r)=  10000*x0(i,r);
equildom.scale(i,r)=1E5;
*lbdxxq.scale(asec,r)= 1E6;
extbal.scale(r)=1E5;
pinteq_Q.scale(i,r)=1E3;






*demand block


agg_dem.scale(i,r)=1E2;
*savings-investment block
gdeq.scale(i,r)=1E3;



*jmb variables

pm.scale(i,r)=pm.l(i,r);
pfactor.scale(f,i,r)=pfactor.l(f,i,r);
lambda.scale(f,i,r)=max(0.01,lambda.l(f,i,r));
pshare.scale(f,as,r)=pshare.l(f,as,r);
*lambshare.scale(f,as,r)=lambshare.l(f,as,r);
 pcapital.scale(i,r)=max(1E-4,pcapital.l(i,r));
 plabunsk.scale(i,r)=max(1E-4,plabunsk.l(i,r));
plabskil.scale(i,r)=max(1E-4,plabskil.l(i,r));
 pd.scale(i,r)=max(1,pd.l(i,r));

 pmo.scale(i,r,rr)=max(1, pmo.l(i,r,rr));
 p.scale(i,r)= 10*max(1,p.l(i,r));
 pint.scale(i,r)=1000*max(1,pint.l(i,r));
 pva.scale(i,r)=0.1*max(1,pva.l(i,r));
 lambda_Q.scale(i,r)=max(1E-2,lambda_Q.l(i,r));
* lambda_xxd.scale(i,r)=max(1,lambda_xxd.l(i,r))*1E-3;
 x.scale(i,r) =0.001*x.l(i,r);
 xd.scale(i,r)= 0.001*xd.l(i,r);
 xd_Q.scale(i,r)=0.001*xd_Q.l(i,r);
 xxd.scale(i,r)=  0.001*xxd.l(i,r);
 xm.scale(i,r)=0.001*xm.l(i,r);
 m.scale(i,r,rr)= 0.001*max(1,m.l(i,r,rr));
 va.scale(i,r)=0.001*va.l(i,r);
 va_Q.scale(i,r)=0.001*va_Q.l(i,r);
* factors block
 factor.scale(f,i,r)=max(0.1,factor.l(f,i,r));
 factor_Q.scale(f, i,r)= max(0.01,factor_Q.l(f, i,r));

*demand block
   int.scale(i,r)= 0.001*max(1,int.l(i,r));
   int_Q.scale(i,r)=0.001*max(1,int_Q.l(i,r));
   cint.scale(i,j,r)=0.001*max(1,cint.l(i,j,r));
   hhdem.scale(h,i,r)=hhdem.l(h,i,r);
   govdem.scale(i,r)= govdem.l(i,r);
   y.scale(h,r)=y.l(h,r);
   gr.scale(r) =   gr.l(r);
   hhsav.scale(h,r)=hhsav.l(h,r);
   income.scale(h,r)=abs(income.l(h,r));
   tradbal.scale(r)=abs(tradbal.l(r));
   tariff.scale(r)=abs(tariff.l(r));
   govsav.scale(r)=max(1E4,abs(govsav.l(r)));
   savings.scale(r)=abs(savings.l(r));
*   duty.scale(r)=abs(duty.l(r));

* end jmbjmb scalopt
* jmb: beg recursive upper and lower bounds
*$ontext
  pd.lo(i,r)=0.25    ;
*pd.l(i,r);
pd.up(i,r)=min(4,(2*pd.l(i,r)));
*pd.up(i,r)=2*pd.l(i,r);
pmo.lo(i,r,rr)$((M0(i,rr,r) ne 0)
*and com(r,rr)
       )=0.25*pmo.l(i,r,rr);
pmo.up(i,r,rr)$((M0(i,rr,r) ne 0)
*and com(r,rr)
              )=4;
*7*pmo.l(i,r,rr);
pm.lo(i,r)=0.25  ;
*pm.l(i,r);
pm.up(i,r)=   4;
*7*pm.l(i,r);
p.lo(i,r) =0.25;
*p.l(i,r);
p.up(i,r) = 4;
*7*p.l(i,r) ;
pint.lo(i,r)=0.25;
*pint.l(i,r);
pint.up(i,r)=  4;
*7* pint.l(i,r);

pva.lo(i,r)=0.1*pva.l(i,r);
pva.up(i,r)=  10*pva.l(i,r);
pfactor.up(f,i,r)=10*max(1,pfactor.l(f,i,r));
pfactor.lo(f,i,r)=0.01;
*min(1.0,pfactor.l(f,i,r));
pshare.up(f,as,r)=10*max(1,pshare.l(f,as,r));
pshare.lo(f,as,r)=0.1;
**min(1,pshare.l(f,as,r));
pcapital.up(i,r)=10*max(1,pcapital.l(i,r));
pcapital.lo(i,r)=0.1;
*min(1,pcapital.l(i,r));
plabunsk.up(i,r)=10*max(1,plabunsk.l(i,r));
plabunsk.lo(i,r)=0.1;
*min(1,plabunsk.l(i,r));
plabskil.scale(i,r)=max(1E-4,plabskil.l(i,r));

 x.lo(i,r) =0.1* x.l(i,r)    ;
x.up(i,r) =10* x.l(i,r)    ;
 xd.lo(i,r)=0.1*xd.l(i,r);
xd.up(i,r)=10*xd.l(i,r);

   xd_Q.lo(i,r)=0.1*xd_Q.l(i,r);
xd_Q.up(i,r)=10*xd_Q.l(i,r);

   xxd.lo(i,r)=0.1*xxd.l(i,r);
 xxd.up(i,r)=10* xxd.l(i,r);
   xm.lo(i,r)=0.1* xm.l(i,r);
 xm.up(i,r)=10* xm.l(i,r);
   m.lo(i,r,rr) $((M0(i,r,rr) ne 0)
*and com(r,rr)
                                 )=0.001;

   va.lo(i,r) =0.001;
   va_Q.lo(i,r)=0.001;
   int.lo(i,r)=0.01;

   int_Q.lo(i,r)=0.01;

   cint.lo(i,j,r)= 0.01;
*hhdem.lo(h,i,r)=0.001;
   hhdem.lo(h,i,r)=max(0.001, consmin(h,i,r)/hhdem0(h,i,r));

   govdem.lo(i,r)=0.001;
   factor.lo(f,i,r)=0.001;
   factor_Q.lo(f, i,r)=0.001;
   pfactor.lo(f,i,r)=0.0001;
*lambda.lo (f,i,r) =0.0001;
*lambda.up (f,i,r) =10;
* cette variable n'est pas associee avec une contrainte
*$offtext
* jmb end recursive bounds
*===============================================================================
* --- end scalinglag.gms

* [testing repository: commented out, a solver limit]
* id3.workspace=100;
pmo.l(i,r,rr)= min(pmo.l(i,r,rr),5);
pmo.l(i,r,rr)= max(pmo.l(i,r,rr),0.001);
solve id3 using mcp;

pmo.l(i,r,rr)= min(pmo.l(i,r,rr),5);
pmo.l(i,r,rr)= max(pmo.l(i,r,rr),0.001);
if (id3.modelstat ne 1, solve id3 using mcp;);
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';
*if (id3.modelstat ne 1, option mcp=miles; solve id3 using mcp;);
*if (id3.modelstat ne 1, option mcp=path; solve id3 using mcp;);
* [testing repository: commented out, a check of the benchmark or a solution]
* abort$(id3.modelstat ne 1) "infeasible" ;


pmo.l(i,r,rr)= max(pmo.l(i,r,rr),0.001);


own(h,i,r)=  (((1-conspar(h,i,r))*consmin(h,i,r)) /(hhdem.l(h,i,r)*hhdem0(h,i,r)))-1;
display own;
Town(h,i,r,t)=own(h,i,r);
display Town;


U(h,r)=prod(i $ (((hhdem.l(h,i,r)*hhdem0(h,i,r))-consmin(h,i,r)) ne 0),
        (((hhdem.l(h,i,r)*hhdem0(h,i,r))- consmin(h,i,r))**conspar(h,i,r)));
pind(r)=sum((h,i), hhdem0(h,i,r)*p.l(i,r)*(1+tc(i,r)))/sum((h,i), hhdem0(h,i,r)*p0(i,r)*(1+tc(i,r)));

TU(h,r,t)=U(h,r);
Tinterv(i,r,t)=interv.l(i,r);

TVA1(r,t)=sum(asec, pva.l(asec,r)*VA.L(asec,r)*VA0(asec,r))/pind(r);
TVA2(r,t)=sum(psec, pva.l(psec,r)*VA.L(psec,r)*VA0(psec,r))/pind(r);
TVA3(r,t)= pva.L("service",r)*VA.L("service",r)*VA0("service",r)/pind(r);
Ty(h,r,t)      =  y.l(h,r)*y0(h,r) /pind(r)         ;
Tduty(r,t)= duty.l(r)/pind(r);
Ttarif(r,t)= TARIFF.l(r)/pind(r);
Tgr(r,t)= gr.l(r)/pind(r);

Thhdem(h,i,r,t) =  hhdem.l(h,i,r)   ;
Tfactor(f,i,r,t)=  FACTOR.l(f,i,r)           ;
Tfactor_q(f,i,r,t)=factor_Q.l(f,i,r);

Txd(i,r,t) =      ( (xd.l(i,r)*xd0(i,r))+ (xd_q.l(i,r)*xd0_q(i,r))) / (xd0(i,r)+ xd0_q(i,r))      ;
Txd_Q(i,r,t)=  xd_q.l(i,r)*xd0_q(i,r);
Tlambda (f,i,r,t)= LAMBDA.l (f,i,r);
Tpd(i,r,t)=pd.l(i,r) ;
Tpfactor(f,i,r,t)=PFACTOR.l (f,i,r)  ;
Timp(i,r,rr,t)=m.l(i,r,rr)      ;
Ttradbal(r,t)=TRADBAL.l(r);
Thhsav(h,r,t)  =hhsav.l(h,r)  ;
Tpmo(i,r,rr,t)=pmo.l(i,r,rr)*(1+tm(i,r,rr));
Tp(i,r,t)=p.l(i,r);
Tx(i,r,t)=x.l(i,r);
pinp(i,r)= p.l(i,r);
Texp(i,rr,t)= sum(r,Timp(i,r,rr,t));
Tpind(r,t)=pind(r);
Tint(i,r,t)=int.l(i,r);
Tpint(i,r,t)=pint.l(i,r);
display Tpind,tint,tpint;

Ty1(h,r,t)=endow("labunsk",h,r)
   *sum(i,(PFACTOR.l("labunsk",i,r)+LAMBDA.l("labunsk",i,r))
       *(1-tf("labunsk",r))*FACTOR.l("labunsk",i,r)*factor0("labunsk",i,r)) ;
Ty2(h,r,t)=endow("labskil",h,r)
   *sum(i,(PFACTOR.l("labskil",i,r)+LAMBDA.l("labskil",i,r))
       *(1-tf("labskil",r))*FACTOR.l("labskil",i,r)*factor0("labskil",i,r)) ;
Ty3(h,r,t)=endow("land",h,r)
   *sum(i,(PFACTOR.l("land",i,r)+LAMBDA.l("land",i,r))
       *(1-tf("land",r))*FACTOR.l("land",i,r)*factor0("land",i,r))   ;
Ty4(h,r,t)=endow("nat-ress",h,r)
   *sum(i,(PFACTOR.l("nat-ress",i,r)+LAMBDA.l("nat-ress",i,r))
       *(1-tf("nat-ress",r))*FACTOR.l("nat-ress",i,r)*factor0("nat-ress",i,r));
Ty5(h,r,t)=endow("capital",h,r)
   *sum(i,(PFACTOR.l("capital",i,r)+LAMBDA.l("capital",i,r))
       *(1-tf("capital",r))*FACTOR.l("capital",i,r)*factor0("capital",i,r)) ;
* recall: endow is household factors endowment


*  ===================================tranfer of  results to storing parameters
rkdepr(i,r)=  depr(i,r)* (xfactor ("capital",i,r)/rk(i,r))         ;
*rkdepr(i,r)      (deflated) value of capital depreciation current year
* depr(i,r) : index of depreciation
trkdepr(i,r,t)=rkdepr(i,r);
* trkdepr is the parameter to store rkdepr throughout time

Rintcons(i,r,t)= sum(j, io(i,j,r)*P.l(j,r)*(1+ti(i,j,r)))
                   *(INT.l(i,r) *inte0(i,r)+INT_Q.l(i,r) *inte0_Q(i,r));
Rfactcost(i,r,t)=sum(pf_ex, (PFACTOR.l(pf_ex,i,r)
              +LAMBDA.l(pf_ex,i,r)) *(1+tfac(pf_ex,i,r))
                  *( FACTOR.l(pf_ex,i,r)*factor0(pf_ex,i,r)
                          + FACTOR_Q.l(pf_ex,i,r)*factor0_Q(pf_ex,i,r)))
              +  PFACTOR.l("labskil",i,r)*(1+tfac("labskil",i,r))
                   *( FACTOR.l("labskil",i,r)*factor0("labskil",i,r)
                          + FACTOR_Q.l("labskil",i,r)*factor0_Q("labskil",i,r) )
            +  PFACTOR.l("labunsk",i,r)*(1+tfac("labunsk",i,r))
                   *( FACTOR.l("labunsk",i,r)*factor0("labunsk",i,r)
                      + factor_Q.l("labunsk",i,r)*factor0_Q("labunsk",i,r) )
              +  PFACTOR.l("land",i,r)*(1+tfac("land",i,r))
                   *(FACTOR.l("land",i,r)*factor0("land",i,r)
                      +factor_Q.l("land",i,r)*factor0_Q("land",i,r))
             +  PFACTOR.l("nat-ress",i,r)*(1+tfac("nat-ress",i,r))
                    *(FACTOR.l("nat-ress",i,r)*factor0("nat-ress",i,r)
                      +FACTOR_Q.l("nat-ress",i,r)*factor0_Q("nat-ress",i,r))

;

Rprodval(i,r,t)=(xd.l(i,r)*xd0(i,r)*pd.l(i,r)*(1+to(i,r)))$(ord(i)gt 9) +
(xdt_1(i,r)*pd.l(i,r)*(1+to(i,r)))$((ord(i) le 9)and  not pgarant(i,r) and not pinterv(i,r))
+ P_Q(i,r)*xdt_Qt_1(i,r)
+ (xdt_1(i,r)*pd.l(i,r))$((ord(i) le 9)and  pgarant(i,r))
+ (xdt_1(i,r)*(pd.l(i,r)+interv.l(i,r)))$((ord(i) le 9)and  pinterv(i,r))
;


*Rprodval(i,r,t)= xdt_1(i,r)*pd.l(i,r);
* lag on production for agricultural sector only - Check Rpfactor
*
Rreturn(i,r,t)$(ord(i) le 9)=  Rprodval(i,r,t) -Rfactcost(i,r,t-1)-Rintcons(i,r,t-1);
Rreturn(i,r,t)$(ord(i) gt 9)=  Rprodval(i,r,t) -Rfactcost(i,r,t)-Rintcons(i,r,t);

comcapital(i,r) = Rreturn(i,r,t) - prim("capital",i,r)-primt('capital',i,r);

Display rreturn, comcapital;

comcapital(i,r) = Rreturn(i,r,t) - prim("capital",i,r)-primt('capital',i,r) - sum(f,revrisk(f,i,r));

Display comcapital;
comcapital(i,r) = Rreturn(i,r,t) - prim("capital",i,r)-primt('capital',i,r) - revrisk("nat-ress",i,r);


Display comcapital;




Rpfactor("capital",i,r,t) = ((( Rreturn(i,r,t) /(1+tfac("capital",i,r)))
                             /((Tfactor("capital",i,r,t-1)*factor0("capital",i,r)+Tfactor_Q("capital",i,r,t-1)*factor0_Q("capital",i,r))))
                             $(Tfactor("capital",i,r,t-1)ne 0)
                                      );

remcap(i,r,t)= PFACTOR.l("capital",i,r)
                           *FACTOR.l("capital",i,r)
                           *factor0("capital",i,r)    ;


opti(i,r,t)=remcap(i,r,t)-Rreturn(i,r,t);


display Rintcons,Rreturn,remcap,opti,Rprodval, Rfactcost,Rpfactor;
yft_1(pf_lag,h,r)$(ord(t) gt 1) =    sum(i,     PFACTOR.l(pf_lag,i,r)
                           *( FACTOR.l(pf_lag,i,r)
                           *factor0(pf_lag,i,r)+ FACTOR_Q.l(pf_lag,i,r)*factor0_Q(pf_lag,i,r)))*(1-tf(pf_lag,r))*endow(pf_lag,h,r)    ;
* recall: endow is household factors endowment
yft_1("capital",h,r)$(ord(t) gt 1) =sum(i,Rpfactor("capital",i,r,t)
                           *(FACTOR.l("capital",i,r)
                           *factor0("capital",i,r) + FACTOR_Q.l("capital",i,r)*factor0_Q("capital",i,r)))*(1-tf("capital",r))*endow("capital",h,r)    ;
Ty6(h,r,t)=yft_1("capital",h,r);
* recall: endow is household factors endowment
* a government intervention is needed here if negative
*
tradbalm_1(r)=TRADBAL.l(r);

display yft_10,yft_1

* for module 1 next period


display Ty1,Ty2,Ty3,Ty4,Ty5,Ty6;

* Update module 2 parameters
forsave(r)= -tradbalm_1(r)                        ;
proft_1(i,r)=Rpfactor("capital",i,r,t)*rk(i,r)*(Rpfactor("capital",i,r,t) gt 0)  ;
exprof(i,r)$ (ord(t) gt 1)= proft_1(i,r)/sum(j,imat(j,r)*(1+tinv(j,r))*p.l(j,r) )   ;

Texprof(k,r,t) = exprof(k,r);
* exprof(k,r): Expected profit in sector k region r as a result of module 1
riskprof(i,r)$(ord(t) gt 1) =  (rk(i,r)-exprof(i,r))*(rk(i,r)-exprof(i,r));
* Investment decreases proportionally to varprof
* a change of riskprof between  10 and 20 per cent implies an change of varprof
* with varprof = varprof0 * 10 ; investment is divided by 10.
* a change greater than 20 per cent in riskprof means varprof = varprof0 * 20;
* investment is divided by 20
* a change less than 10% means varprof= varprof0


varprof(i,r)$(ord(t) gt 1) = (10*varprof0(i,r)
                  * (riskprof(i,r)ge 0.01 and riskprof(i,r)lt 0.04))
                             + (varprof0(i,r)*(riskprof(i,r)lt 0.01))
                             + (20*varprof0(i,r)* (riskprof(i,r)ge 0.04))


;

Tvarprof(i,r,t) = varprof(i,r);


Inves(r) =  (forsave(r) + (sum(h, hhsav.l(h,r)*hhsav0(h,r))) + govsav.l(r) )
          * ((forsave(r) + (sum(h,hhsav.l(h,r)*hhsav0(h,r))) + govsav.l(r))
 gt 0);
Tinves(r,t)=inves(r);


*===============================================================================
*solve module 2

id3m2.scaleopt =1;
solve id3m2 using nlp maximizing  omega;
* [testing repository: commented out, a check of the benchmark or a solution]
* abort$(id3m2.modelstat ne 2) "infeasible";

xdt_1 (i,r)$(ord(t) gt 1) = xd.l(i,r)*xd0(i,r)          ;

xdt_Qt_1 (i,r)= xd_Q.l(i,r)*xd0_Q(i,r)          ;

stockt_1(i,r) =  stock.l(i,r);

*varp2(i,r)=sqr(Tpd(i,r,t)-Tpd(i,r,t-1));

Tvarp(i,r,t) = varp(i,r);
*Tvarp2(i,r,t) = varp2(i,r);
* this is to take account of "surprise" effect rather than mere mechanics
varp(i,r)$(ord(T) gt 100)=
      (varp(i,r)*(varp(i,r)lt 0.25 and varp(i,r) ge 0.001))
          +(0.25*(varp(i,r) ge 0.25))
          + 0.001$(varp(i,r) lt 0.001)
;

Tvarp(i,r,t) = varp(i,r);
display Tvarp;


display w;
* ========================================Nerlovian expectations
pt_1(i,r)$(ord(T) gt 1) =pexp(i,r)+0.15*(Pd.l(i,r)-pt_1(i,r));
pt_1(i,r)$pgarant(i,r) = pt_1(i,r)*(pt_1(i,r) gt pd0(i,r))
                                    + pd0(i,r)*(pt_1(i,r) le pd0(i,r));
pt_1(i,r)$pinterv(i,r) = pt_1(i,r)*(pt_1(i,r) gt pitvn(i,r))
                                   + pitvn(i,r)*(pt_1(i,r) le pitvn(i,r));
varp(i,r)$(pgarant(i,r))=(((pt_1(i,r)-pd0(i,r))**2)*(pt_1(i,r) gt pd0(i,r)));

*======================================end of  Nerlovian expectations

display pt_1;
Tpt_1(i,r,t)=pt_1(i,r);
display Tpt_1;


 Tasset(k,r,t)   = asset.l(k,r);

display sava,Tasset;
display savt_1 ;

Savt_1("poor",r)$(ord(t) gt 1)  =
                asset.l("cash",r)
                  $(asset.l("cash",r) le hhsav.l("poor",r)*hhsav0("poor",r))
             + hhsav.l("poor",r)*hhsav0("poor",r)
                  $(asset.l("cash",r) gt hhsav.l("poor",r)*hhsav0("poor",r)) ;
Savt_1("rich",r)$(ord(t) gt 1)  =  asset.l("cash",r) - Savt_1("poor",r);
*
display savt_1 ;

display yft_1,perminc,sava,savt_1       ;



invt_1(i,r)$ (ord(t) gt 1)=

((inves(r)- asset.l("cash",r))
                          /sum(j,imat(j,r)*(1+tinv(j,r))*p.l(j,r)))*imat(i,r)
   ;

Tinvt_1(i,r,t)=invt_1(i,r);
Rinves(r)= sum(i, invt_1(i,r));
Trinves(r,t)=Rinves(r);
display Trinves,tinves,tinvt_1;

ygovt_1(r)$ (ord(t) gt 1)=
 sum(i,invt_1(i,r)*tinv(   i,r))
 + sum(i,Rpfactor("capital",i,r,t)*tf("capital",r)
              *(FACTOR.l("capital",i,r)*factor0("capital",i,r)
                   +FACTOR_Q.l("capital",i,r)*factor0_Q("capital",i,r)))
 + sum((i,pf_ex)$pf_lag(pf_ex),(PFACTOR.l(pf_ex,i,r)  + LAMBDA.l(pf_ex,i,r))
         *tf(pf_ex,r)*(FACTOR.l(pf_ex,i,r)*factor0(pf_ex,i,r)
                               +FACTOR_Q.l(pf_ex,i,r)*factor0_Q(pf_ex,i,r) ))
 + sum(pf_en$(pf_lag(pf_en)and ord(pf_en) ne 3), tf(pf_en,r)
             *sum(i,(PFACTOR.l(pf_en,i,r))
                        *(FACTOR.L(pf_en,i,r)*factor0(pf_en,i,r)
                             +FACTOR_Q.l(pf_en,i,r)*factor0_Q(pf_en,i,r) )))
 +sum(i,Rpfactor("capital",i,r,t)*tfac("capital",i,r)
               *(FACTOR.l("capital",i,r)*factor0("capital",i,r)
                         +FACTOR_Q.l("capital",i,r)*factor0_Q("capital",i,r)))


;
* this is the computation of government income, according to the same logic
* as with equation greq above
**to check :
ygovt_10(r) = ygovt_1(r) -ygovt_10(r);
display ygovt_10;

ygovt_10(r) = GR.l(r)*Gr0(r)-Gr0(r);
display ygovt_10;


incrK(i,r)=((
(1-depr(i,r))*
xfactor("capital",i,r))+(asset.l(i,r)*rk(i,r))
                 /sum(j,imat(j,r)*(1+tinv(j,r))*p.l(j,r)))
               /xfactor("capital",i,r)        ;




incrK0(i,r)=((
(1-depr(i,r))*
xfactor("capital",i,r))+(asset.l(i,r)*rk(i,r))
                 /sum(j,imat(j,r)*(1+tinv(j,r))*p.l(j,r)))
               /factor0("capital",i,r)        ;


Tincrk(i,r,t)=incrk(i,r);
Tincrk0(i,r,t)=incrk0(i,r);
display xfactor,exprof,incrK,incrk0, tinv, invt_1,savt_1;


xfactor("capital",i,r)$ (ord(t) gt 1)  =(
(1-depr(i,r))*
               xfactor("capital",i,r))+((asset.l(i,r)*rk(i,r))
                        /sum(j,imat(j,r)*(1+tinv(j,r))*p.l(j,r)))   ;
* update of capital endowment
totdepr(r)= sum (i, rKdepr(i,r));
invcost(r)=sum(j,imat(j,r)*(1+tinv(j,r))*p.l(j,r));
valinves(r)= inves(r)/invcost(r);
invshare(i,r)= (asset.l(i,r)/inves(r))$(inves(r) ne 0);
deprshare(i,r)= Kdepr(i,r) /totdepr(r) ;
display inves,varprof,Texprof,Tincrk,Tpd ;
display landa.l,inves,valinves,totdepr, asset.l, invcost,imat,xfactor

*========================================output files activation
* resact contains edition of results instruction, in order to update
* each year the files defined above in resladef.gms and  resini.gms
* --- begin resact.gms (folded in from the MCPLIB file)
*======================================================================
*output files activation
*======================================================================
*
**$$$$jmbjmb
loop(r,

put resq ;
put system.ifile , ';', system.date ,';', system.time,';',r.tl,';' ;
put ord(t) ';';
loop(i, put xd.l(i,r) ';';);
put /;

put resp  ;
*$offtext
put system.ifile , ';', system.date ,';', system.time,';' ,r.tl,';' ;
put ord(t) ';';
loop(i, put pd.l(i,r) ';';);
put / ;

put resu;
put system.ifile , ';', system.date ,';', system.time,';' ,r.tl,';' ;

put ord(t) ';';
put TVA1(r,t)  ';', TVA2(r,t), ';', TVA3(r,t), ';' ;
loop(h, put TU(h,r,t) ';' ;) ;
put gr.l(r), ';'; 
put / ;

put ress;
put system.ifile , ';', system.date ,';', system.time, ';',r.tl,';'  ;
put ord(t) ';';
loop(ii, put stock.l(ii,r) ';' ;);
put / ; 

put resf;
put system.ifile , ';', system.date ,';', system.time, ';',r.tl,';'  ;
 
put ord(t) ';';
loop(i, loop(f, put pfactor.l(f,i,r), ';'); );
put /  ; 

);
* end of r loop

*=============================================
*end of output files activation
*=============================================
* --- end resact.gms
* =======================================end output file activation



Tstock(i,r,t) =  stock.l(i,r);
*stock.lo(i,r) = - Tstock(i,r,t);
*update of stock

display Tpd,Tpfactor,Txd,Tstock, Timp,Tfactor,Ttradbal,Thhsav,Tlambda,Tx,Ty,Ty1,Ty2,Ty3;
display    Thhdem,Tp,Tpmo,tm,te, Tvarprof,Texprof;

*=================================Updates of results storing parameters
resvaEU(t,"agr")=Tva1("UE",t)     ;
resvaEU(t,"proces")=TVA2("UE",t);
resvaEU(t,"serv")=TVA3("UE",t);

resvaUSA(t,"agr")=Tva1("USA",t)     ;
resvaUSA(t,"proces")=TVA2("USA",t);
resvaUSA(t,"serv")=TVA3("USA",t);

resvaRDM(t,"agr")=Tva1("RDM",t)     ;
resvaRDM(t,"proces")=TVA2("RDM",t);
resvaRDM(t,"serv")=TVA3("RDM",t);
display resvaEU,resvaUSA,resvaRDM;
display "DEBUT :resultats pour analyse";
display resvaEU,resvaUSA,resvaRDM;
revUSA(t,h)=Ty(h,"USA",t);
revRDM(t,h)=Ty(h,"RDM",t);
quotEU(t,i)=Txd_q(i,"UE",t);
stockeu(t,i)=Tstock(i,"UE",t);
QEU(t,i)=Txd(i,"UE",t)*xd0(i,"UE");
PEU(t,i)=  Tpd(i,"UE",t);
PEUdefl(t,i)=PEU(t,i)/Tpind("UE",t);

display QEU, PEU, PEUdefl,stockEU, quotEU;
quotUSA(t,i)=Txd_q(i,"USA",t);

stockuSA(t,i)=Tstock(i,"USA",t);

QUSA(t,i)=Txd(i,"USA",t)*xd0(i,"USA");
PUSA(t,i)=  Tpd(i,"USA",t);
PUSAdefl(t,i)=PUSA(t,i)/Tpind("USA",t);


display QUSA, PUSA, PUSAdefl,stockUSA, quotUSA;

quotRDM(t,i)=Txd_q(i,"RDM",t);

stockRDM(t,i)=Tstock(i,"RDM",t);

QRDM(t,i)=Txd(i,"RDM",t)*xd0(i,"RDM");
PRDM(t,i)=  Tpd(i,"RDM",t);
PRDMdefl(t,i)=PRDM(t,i)/Tpind("RDM",t);

display QRDM, PRDM, PRDMdefl, stockrdm,quotrdm;
display Ttarif, Tduty, Tgr,Texp,TU;

display "END OF PROGRAM; FURTHER RESULTS DISPLAYED FOR ANALYSIS ";




*=============================================
*  ====================  END OF LOOP
);
*=============================================

* After loop execution (and in absence of unexpected abort), most
* storing results parameters are updated and displayed

parameter resvaEU(t,as);
resvaEU(t,"agr")=Tva1("UE",t)     ;
resvaEU(t,"proces")=TVA2("UE",t);
resvaEU(t,"serv")=TVA3("UE",t);
parameter resvaUSA(t,as);
resvaUSA(t,"agr")=Tva1("USA",t)     ;
resvaUSA(t,"proces")=TVA2("USA",t);
resvaUSA(t,"serv")=TVA3("USA",t);
parameter resvaRDM(t,as);
resvaRDM(t,"agr")=Tva1("RDM",t)     ;
resvaRDM(t,"proces")=TVA2("RDM",t);
resvaRDM(t,"serv")=TVA3("RDM",t);
parameter revEU(t,h) households income;
revEU(t,h)=Ty(h,"UE",t);

parameter revUSA(t,h) households income;
revUSA(t,h)=Ty(h,"USA",t);

parameter revRDM(t,h) households income;
revRDM(t,h)=Ty(h,"RDM",t);
* for module 2 calibration

display Tpd,Tpfactor,Txd,Timp,Tfactor,Ttradbal,Thhsav,Tlambda,Tx,Ty,Ty1,Ty2,Ty3;
display    Thhdem,Tp,Tpmo,tm,te, Tvarprof,Texprof;
*Tasset;
display  Rintcons, Rfactcost,Rprodval,Rreturn,Rpfactor;

display tc,tcg;

display consmin,conspar

display resvaEU,resvaUSA,resvaRDM;
display revEU,revUSA,revRDM;
