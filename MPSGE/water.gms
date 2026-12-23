*! title: Arkansas River Basin economic model for 21 counties in southeastern Colorado
*! source: MCPLIB, water
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of water.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Arkansas River Basin Economic Model (the title).
* The solves are instances: the file runs as in MCPLIB up to the selected solve, earlier
* solves included (they give it its starting point), and stops after it.
* Two solves with iterlim = 0 evaluate a pseudo-benchmark and give data, and are kept; they
* are
* not instances. The instances are the benchmark and two counterfactuals.
* The iteration limit of 50000 is commented out (the limit is reset to the GAMS default after
* the evaluations). The data file data.ark is folded in.
* Instances, selected with --run (default 1):
*   run=1  benchmark
*   run=2  storage increased by 10%
*   run=3  trading of 10% of native water
$if not set run $set run 1
$ifE (%run%<1)or(%run%>3) $abort --run must be between 1 and 3
scalar instance_ 'solves done (testing repository: --run selects the instance)' /0/;
*	Arkansas River Basin Economic Model

*	Implan data for 1995: 21 counties in southeastern Colorado
* --- begin data.ark (folded in from the MCPLIB data file)
SET S  Sectors /
AGR Agriculture
IND Industry
COM COM
/;
SET G  Goods /
AGR Agriculture
IND Industry
COM COM
/;
SET F  Factors /
EMPL Employee Compensation (5001)
PROP Proprietary Income (6001)
OTHP Other Property Income (7001)
BTAX Indirect Business Taxes (8001)
/;
SET TR  Trade partners /
FTRD Foreign Trade (25001)
DTRD Domestic Trade (28001)
/;
SET I  Institutions /
HHD HHD
GOV GOV
STK STK
INV INV
/;
ALIAS (I,II), (TR,TTR), (G,GG), (S,SS), (F,FF);
PARAMETER MAKE(S,G)        Domestic industry make matrix /
AGR.AGR  1.15265719357100E+02
AGR.IND  9.97982956695000E+00
AGR.COM  2.05268645320000E+00
IND.IND  4.48304227190580E+03
IND.COM  1.05340314402884E+02
COM.IND  1.67236411800000E-01
COM.COM  1.65199552894467E+04
/;
PARAMETER SEXPRT(S,TR)    Aggregate industry exports /
AGR.FTRD  9.73856001389000E+01
AGR.DTRD  6.92528687945200E+02
IND.FTRD  1.32389347617961E+03
IND.DTRD  3.18608404166215E+03
COM.FTRD  2.83475806862520E+02
COM.DTRD  4.04862021100459E+03
/;
PARAMETER USE(G,S)       Industry use matrix /
AGR.AGR  7.72150678132221E+01
AGR.IND  2.17767016401117E+01
AGR.COM  2.75351344590000E+00
IND.AGR  4.32619054171202E+01
IND.IND  8.55392168633631E+02
IND.COM  6.88477554194240E+02
COM.AGR  1.29096840890801E+02
COM.IND  1.28834745722003E+03
COM.COM  2.94370065403538E+03
/;
PARAMETER IUSE(G,I)      Institutional use matrix /
AGR.HHD  1.60202214451200E+01
AGR.GOV  8.13989415400000E-01
AGR.STK  8.68849090000000E-05
IND.HHD  5.12171049592440E+02
IND.GOV  6.97236749731439E+02
IND.STK  5.14573455815185E+01
IND.INV  1.75381032156136E+03
COM.HHD  7.66633864273779E+03
COM.GOV  4.79746398529279E+03
COM.STK  2.96883981980000E+01
COM.INV  2.18093133472200E+02
/;
PARAMETER FD(F,S)        Industry use of factors /
EMPL.AGR  7.04268697260000E+01
EMPL.IND  2.12417030159500E+03
EMPL.COM  8.88626264200000E+03
PROP.AGR  4.12771977941000E+01
PROP.IND  3.07264200734900E+02
PROP.COM  7.98635926160000E+02
OTHP.AGR  1.77103903987000E+02
OTHP.IND  8.89619100899400E+02
OTHP.COM  3.46793562287600E+03
BTAX.AGR  1.73854216870000E+01
BTAX.IND  1.17303562766800E+02
BTAX.COM  1.22535323875500E+03
/;
PARAMETER FEXPRT(F,TR)    Factor exports; FEXPRT(F,TR)=0;
PARAMETER IMAKE(I,G)     Institutional make matrix /
HHD.IND  6.95335671025100E+00
GOV.AGR  1.86467280400000E-01
GOV.IND  4.43573174385980E+00
GOV.COM  4.44913042785000E+02
STK.AGR  3.12738967078000E+00
STK.IND  1.46421059003557E+01
STK.COM  4.67784500000000E-01
INV.IND  8.25864700000000E+01
/;
PARAMETER FS(I,F)        Factor disbursement matrix /
HHD.EMPL  8.74727700000000E+03
HHD.PROP  1.08524283000000E+03
HHD.OTHP  2.85385600000000E+03
GOV.EMPL  1.48308400000000E+03
GOV.PROP  6.19345400000000E+01
GOV.OTHP -7.15390000000000E+01
GOV.BTAX  1.36004200000000E+03
INV.OTHP  2.12284800000000E+03
/;
PARAMETER TRNSFER(I,II)  Inter-institutional transfers     /
HHD.HHD  8.77327000000000E+02
HHD.GOV  3.68505400000000E+03
HHD.INV  7.57243900000000E+02
GOV.HHD  2.83957200000000E+03
GOV.GOV  4.97193200000000E+03
GOV.INV  4.39954560000000E+03
INV.HHD  1.36716738000000E+03
INV.STK  6.32156400000000E-01
/;
PARAMETER IEXPRT(I,TR)    Institutional exports /
HHD.FTRD  1.98819260000000E+02
HHD.DTRD  1.56153120000000E+01
GOV.FTRD  6.16075150000000E+00
GOV.DTRD  4.66220700000000E+01
STK.FTRD  1.39115600000000E+01
STK.DTRD  1.12325400000000E+02
INV.FTRD  4.27888500000000E+02
INV.DTRD  4.05620400000000E+03
/;
PARAMETER SIMPRT(TR,S)    Industry imports /
FTRD.AGR  1.29751257772000E+01
FTRD.IND  6.14601245748900E+02
FTRD.COM  2.69994736900000E+02
DTRD.AGR  3.48470194950000E+02
DTRD.IND  2.87988523772000E+03
DTRD.COM  2.56910455720000E+03
/;
PARAMETER FIMPRT(TR,F)    Factor imports /
FTRD.OTHP  1.69460000000000E+01
DTRD.EMPL  8.50500000000000E+02
DTRD.OTHP -3.87452100000000E+02
/;
PARAMETER IIMPRT(TR,I)    Institutional imports /
FTRD.HHD  6.81132600000000E+02
FTRD.GOV  1.98999090000000E+02
FTRD.STK  1.79862600000000E+01
FTRD.INV  5.38899800000000E+02
DTRD.HHD  4.26765910000000E+03
DTRD.GOV  1.19538922000000E+03
DTRD.STK  4.47100300000000E+01
DTRD.INV  3.89735600000000E+02
/;
PARAMETER TRNSHP(TR,TTR)   Transhipments /
FTRD.FTRD  8.98844600000000E+00
/;
PARAMETER EXPORT(*,G,TR) Commodity exports /
AGR.AGR.FTRD  9.70982742846000E+01
AGR.AGR.DTRD  6.88554417282117E+02
AGR.IND.FTRD  2.78348892116000E-01
AGR.IND.DTRD  1.77833250796052E+00
AGR.COM.FTRD  8.96923492168000E-03
AGR.COM.DTRD  2.19589152340000E+00
IND.IND.FTRD  1.32354592472031E+03
IND.IND.DTRD  3.16509588628778E+03
IND.COM.FTRD  3.47589051540000E-01
IND.COM.DTRD  2.09882528840000E+01
COM.IND.FTRD  1.28617863500000E-02
COM.IND.DTRD  1.95066621540916E-01
COM.COM.FTRD  2.83462953611000E+02
COM.COM.DTRD  4.04842511324962E+03
HHD.IND.FTRD  1.98819263830000E+02
HHD.IND.DTRD  1.56153119000000E+01
GOV.AGR.FTRD  4.06808320400000E-01
GOV.AGR.DTRD  4.76820160182892E+00
GOV.IND.FTRD  5.34321358938200E+00
GOV.IND.DTRD  3.44616055585599E+00
GOV.COM.FTRD  4.10729967430000E-01
GOV.COM.DTRD  3.84076984940000E+01
STK.AGR.FTRD  1.13782131497350E+01
STK.AGR.DTRD  2.95744570500000E+01
STK.IND.FTRD  2.51693336927400E+00
STK.IND.DTRD  7.30465117722613E+00
STK.COM.FTRD  1.64153900000000E-02
STK.COM.DTRD  7.54463459000000E+01
INV.IND.FTRD  1.46055531000000E+01
INV.IND.DTRD  3.20172660000000E+01
/;
PARAMETER IMPORT(G,*,TR) Commodity imports /
AGR.AGR.FTRD  2.15159255245400E+00
AGR.AGR.DTRD  1.59492864634529E+02
AGR.IND.FTRD  1.21845292477496E+01
AGR.IND.DTRD  6.80236436066110E+01
AGR.COM.FTRD  9.59368715648000E-01
AGR.COM.DTRD  6.07791717080000E+00
AGR.HHD.FTRD  9.37897858879000E+00
AGR.HHD.DTRD  5.83100764000000E+01
AGR.GOV.FTRD  3.77175768410000E-01
AGR.GOV.DTRD  3.62892525000000E+00
AGR.STK.FTRD  2.20069630000000E-03
AGR.STK.DTRD  3.00975800000000E-03
IND.AGR.FTRD  1.07109091363549E+01
IND.AGR.DTRD  1.32641008987979E+02
IND.IND.FTRD  5.99111375171526E+02
IND.IND.DTRD  2.24507393751468E+03
IND.COM.FTRD  2.62604719042880E+02
IND.COM.DTRD  1.05385169248344E+03
IND.HHD.FTRD  6.28345768218830E+02
IND.HHD.DTRD  1.83915483937783E+03
IND.GOV.FTRD  7.93987178402899E+01
IND.GOV.DTRD  3.63419741115000E+02
IND.STK.FTRD  1.79013405108230E+01
IND.STK.DTRD  3.05863048633000E+01
IND.INV.FTRD  5.38649706601030E+02
IND.INV.DTRD  3.04921053599000E+02
COM.AGR.FTRD  1.12624587010199E-01
COM.AGR.DTRD  5.63363266408836E+01
COM.IND.FTRD  3.30536063332260E+00
COM.IND.DTRD  5.66787627277452E+02
COM.COM.FTRD  6.43066964148640E+00
COM.COM.DTRD  1.50917509406159E+03
COM.HHD.FTRD  9.04788004505000E+00
COM.HHD.DTRD  2.37019336282000E+03
COM.GOV.FTRD  6.40823211045640E+00
COM.GOV.DTRD  8.28340510464150E+02
COM.STK.FTRD  8.27200244106000E-02
COM.STK.DTRD  1.41207116610000E+01
COM.INV.FTRD  2.49991890800000E-01
COM.INV.DTRD  8.48144898710000E+01
/;
* --- end data.ark
set		yr			Time period of model	/2000*2040/,
		t(yr)		Solution periods	/2000, 2004, 2008, 2012, 2016, 2020, 
							2024, 2028, 2032, 2036, 2040/,
		tfirst(t),
		tfirst(t),
		tlast(t),
		q			Water use types			/MUN, AG/,
		p			Capital use types		/COMM, INDU, IRRAG, DRYAG/,
		r			Subregions				/URB, RUR/;

tfirst(t)$(ord(t) eq 1) = yes;
tlast(t)$(ord(t) eq card(t)) = yes;

*	Switches to identify agriculture

parameter ag(s), num(q), year(yr);

ag("AGR") = 1;
num("AG") = 1;
num("MUN") = 2;

parameter		output	Benchmark sector output,
			dlbr	Benchmark labor demand,
			mkepct	Benchmark percentage of g used in s,
			usepct,
			exppct	Benchmark percentage of exports,
			totinv	Benchmark total investment

			urban	Urban output	/
			AGR		541.169,    
			IND		8651.734,    
			COM		19952.840,
			HHD		203.251,
			GOV		450.298,
			INV		118.460,
			STK		114.958,
			EMPL	9543.043/;

*       Drop negligible trade flows:

export(s,g,tr) = round( export(s,g,tr), 6);
export(i,g,tr) = round( export(i,g,tr), 6);
import(g,s,tr) = round( import(g,s,tr), 6);
import(g,i,tr) = round( import(g,i,tr), 6);

dlbr = sum(s, fd("EMPL",s));
output(s) = sum(g, make(s,g) + sum(tr, export(s,g,tr)));
output(i) = sum(g, imake(i,g) + sum(tr, export(i,g,tr)));

parameter		outpct		Regional % of sector output, 
			totpct		Regional % of total output,
			emplpct		Regional % of labor demand;

outpct("URB",s)$output(s) = urban(s)/output(s);
outpct("RUR",s)$output(s) = 1-outpct("URB",s);
totpct("URB") = sum(s, urban(s))/sum(s, output(s));
totpct("RUR") = 1 - totpct("URB");

outpct("URB",i)$output(i) = urban(i)/output(i);
outpct("RUR",i)$output(i) = 1 - outpct("URB",i);

emplpct("URB") = urban("EMPL")/dlbr;
emplpct("RUR") = 1 - emplpct("URB");

display output, outpct, totpct, dlbr, fs, fimprt;

alias (tt,t), (ss,s), (qq,q);

scalar ntvwtr, nntvwtr, totwtr, trcost;

trcost = 0;

*	101,000 acre-feet of water is non-native

ntvwtr = 0.73;
nntvwtr = 0.1;
totwtr = ntvwtr + nntvwtr;

parameter	qwater		Millions of acre-feet of water	/
		AG 0.7,
		MUN 0.13/,

		pwater		Marginal value of water per acre-foot /
		AG 20,
		MUN 100/,

		land(q)		Total land value	/
		AG 16.042383,
		MUN 423.16227/,

		water		Total water value,

		lndva(s)	Value share of land in production	/	
		AGR		16.042383
		COM		119.655905
		IND		37.404018/,

		wtrva(s)	Value share of water in production	/	
		AGR		14,
		IND		0.4068,
		COM		0.7743/,

		labor		Value share of labor in production,
		capital		value share of capital in production,

		reslnd		Residential land value,
		reswtr		Residential water value,

		wtrend(r,q)	Regional water endowment,
		lndend(r,q)	Regional land endowment,
		lbrend(r)	Regional labor endowment,
		lm0;

water(q) = qwater(q)*pwater(q);

*	Labor income from Implan data

labor(s) = fd("EMPL",s);

*	Income assigned to regions based on % of employment

lbrend(r) = emplpct(r)*sum(s, labor(s));

lm0 = sum(tr, fimprt(tr,"EMPL"));

*	Land and water income are determined from Colorado and
*	U.S. data sources. All remaining income is assigned to capital.
 
capital(s)$(not ag(s)) = fd("OTHP",s) + fd("PROP",s) + fd("BTAX",s) 
				- lndva(s) - wtrva(s);

scalar			drycap		Capital used in drycrop agriculture,
			irrcap		Capital used in irrigated agriculture,
			dryland		Land used in drycrop agriculture,
			irrland		Land used in irrigated agriculture;

*	70.3% of land is used in drycrop agriculture

dryland = land("AG")*0.703;

irrland = land("AG")*0.297;

*	51% of agricultural output is from drycrop agriculture

drycap = 0.51*(fd("OTHP","AGR") + fd("PROP","AGR") + fd("BTAX","AGR")) 
		- dryland;

irrcap = 0.49*(fd("OTHP","AGR") + fd("PROP","AGR") + fd("BTAX","AGR")) 
				- irrland - water("AG");

parameter		lpct(r,s)	Percentage of total land use,
			wpct(r,s)	Percentage of total water use,
			wtrpct(r)	Regional % ownership,
			usepct		
			reslpct(r)	Percentage of residential land use,
			reswpct(r)	Percentage of residential water use;

lpct("URB","AGR") = 0.09629;
lpct("URB","COM") = 0.84441;
lpct("URB","IND") = 0.93186;

wpct("URB","AGR") = 0.05333;
wpct("URB","COM") =	0.65876;
wpct("URB","IND") = 0.95214;

lpct("RUR",s) = 1 - lpct("URB",s);
wpct("RUR",s) = 1 - wpct("URB",s);

reslpct("URB") = 0.77266;
reslpct("RUR") = 1 - reslpct("URB");

reswpct("URB") = 0.70828;
reswpct("RUR") = 1 - reswpct("URB");

wtrpct(r) = (sum(s, wpct(r,s)) + reswpct(r))/4;

reslnd = land("MUN") - sum(s$(not ag(s)), lndva(s));
reswtr = water("MUN") - sum(s$(not ag(s)), wtrva(s));

*	All residential, commercial and industrial water are designated
*	as municipal uses.

lndend(r,"MUN") = sum(s$(not ag(s)), lpct(r,s)*lndva(s)) 
		+ reslpct(r)*reslnd;
lndend(r,"AG") = lpct(r,"AGR")*lndva("AGR");

wtrend(r, "MUN") = sum(s$(not ag(s)), wpct(r,s)*wtrva(s)) 
		+ reswpct(r)*reswtr;
wtrend(r,"AG") = wpct(r,"AGR")*wtrva("AGR");

*	Residential uses are separated from Implan aggregation.

capital("COM") = capital("COM") - reslnd - reswtr;
make("COM","COM") = make("COM","COM") - reslnd - reswtr;
iuse("COM","HHD") = iuse("COM","HHD") - reslnd - reswtr;

output(s) = sum(g,make(s,g)+sum(tr,export(s,g,tr)));
mkepct(s,g) = make(s,g)/output(s);
usepct(g,s) = (use(g,s)+sum(tr, import(g,s,tr)))/output(s);
exppct(s,g,tr) = export(s,g,tr)/output(s);
totinv(s) = sum(g, mkepct(s,g) + sum(tr, exppct(s,g,tr)));

display usepct, output, mkepct, exppct, totinv, reswtr, reslnd, wtrend, lbrend,
		lndend;

parameter		str(q)			Storage capacity,
			res(q)			Percentage of storage currently filled,
			strend(r,q)		Value of storage endowment,
			totstr(q)		Total storage by use,
			qstrend(r,q)		Quantity of storage encowment,
			qtotstr(q)		Quantity of total storage;

str("AG") = 1.165389;
str("MUN") = 0.311583;

res(q) = 0.7;

*	Storage assigned and set at 70% of capacity

strend("URB","AG") = wpct("URB","AGR")*res("AG")*str("AG")*pwater("AG");
strend("URB","MUN") = (1-wpct("URB","AGR"))*res("MUN")*str("MUN")*pwater("MUN");
strend("RUR","AG") = wpct("RUR","AGR")*res("AG")*str("AG")*pwater("AG");
strend("RUR","MUN") = (1-wpct("RUR","AGR"))*res("MUN")*str("MUN")*pwater("MUN");

totstr(q) = sum(r, strend(r,q));

display str, strend, totstr;

scalar		evap		Annual evaporation loss;

evap = 0.1;

parameter		snryld(t)	Yield for senior rights,
			jnryld(t)	Yield for junior rights,
			snr(q)		Percentage of senior rights,
			jnr(q)		Percentage of junior rights,
			totswtr		Total value of water from senior rights,
			totjwtr		Total value of water from junior rights,
			stortix		Storage constraint,
			trdtix		Water trading constraint;

*	25% of agricultural rights are from before May, 1887.

snr("AG") = 0.25;
jnr("AG") = 0.75;

*	10% of municipal rights are from before May, 1887.

snr("MUN") = 0.1;
jnr("MUN") = 0.9;

snryld(t) = 1;
jnryld(t) = 1;

scalars
	ir		Net interest rate		/0.02/,
	gr		Growth rate			/0.023/,
	d		Depreciation rate		/0.05/,
	rk0		User cost of capital in initial period,
	numper		Number of periods,
	per		Length of period;

numper = card(t) - 1;

year(yr) = 2000 + (ord(yr)-1);

per = (sum(tlast, year(tlast)) - sum(tfirst, year(tfirst)))/numper;

display numper, per;

parameter
	pref(t)		Benchmark reference prices,
	qref(t)		Benchmark reference quantities,
	qnref(t)	Benchmark quantities of natural resources,
	i0(p)		Benchmark investment,
	inv0(s)
	k0(p)		Benchmark capital stock,
	pk0		Benchmark price of capital,
	iw0(q)		Benchmark water storage,
	vw0		Benchmark stored water use
	srvshr		Capital survival share,
	wsrvshr		Survival share of water,
	rw0;

pref(t) = 1/(1+ir)**(year(t)-2000);
pref(t) = pref(t)/sum(tfirst, pref(tfirst));

qref(t) = (1+gr)**(year(t)-2000);
qref(t) = qref(t)/sum(tfirst, qref(tfirst));

qnref(t) = qref(t);

stortix(q,t) = qref(t)*totstr(q);
trdtix(q,t) = qref(t);

srvshr = (1 - d)**per;

wsrvshr = (1 - evap)**per;

pk0	= (1/per)/(1/(1+ir)**per);

rk0 = pk0*(1-srvshr*(1/(1+ir)**per));

rw0 = pk0*(1-(wsrvshr/(1+ir)**per));

k0("COMM") = capital("COM")/rk0;
k0("INDU") = capital("IND")/rk0;
k0("IRRAG") = irrcap/rk0;
k0("DRYAG") = drycap/rk0;

vw0(q) = totstr(q)*rw0;

iw0(q) = totstr(q)*(1/per)*((1+gr)**per - wsrvshr);

i0(p) = k0(p)*(1/per)*((1+gr)**per - srvshr);

inv0("COM") = i0("COMM");
inv0("IND") = i0("INDU");
inv0("AGR") = i0("IRRAG") + i0("DRYAG");

wtrend(r,q) = wtrend(r,q) - wtrpct(r)*(vw0(q)-iw0(q));
totswtr(r,q) = snr(q)*wtrend(r,q);
totjwtr(r,q) = jnr(q)*wtrend(r,q);

display totjwtr, totswtr, 
	k0, i0, rk0, rw0, pk0, iw0, vw0, wsrvshr, srvshr, pref;

parameter
        x0(g)		Benchmark commodity exports, 
        m0(g)		Benchmark commodity imports, 
        w0(r)		Benchmark urban institutional use and import,
        d0(g)		Benchmark commodity supply,
	ftrns0(r)	Benchmark intra-regional factor transfers,
	bopdef		Benchmark balance of payments deficit,
	di0(r,g)	Benchmark institutional output supply,
	xi0(r,g)	Benchmark institutional export supply;

ftrns0(r) = 0;
m0(g) = sum((s,tr), import(g,s,tr)) + sum((i,tr), import(g,i,tr));
x0(g) = sum((s,tr), export(s,g,tr) - exppct(s,g,tr)*inv0(s))	
		+ sum((i,tr), export(i,g,tr));
w0(r)   = reslpct(r)*reslnd + reswpct(r)*reswtr + 
	sum((g,i),outpct(r,i)*iuse(g,i)) + 
	sum((i,g,tr),outpct(r,i)*import(g,i,tr));
d0(g)   = sum(s, make(s,g)) + sum(i, imake(i,g));
m0(g)   = round( m0(g), 6);
x0(g)   = round( x0(g), 6);
d0(g)   = round( d0(g), 6);
bopdef = sum(g, m0(g) - x0(g));
xi0(r,g) = sum((tr,i),outpct(r,i)*export(i,g,tr));
di0(r,g) = sum(i,outpct(r,i)*imake(i,g)) + totpct(r)*sum(s,mkepct(s,g)*inv0(s));

display m0, x0, bopdef, pk0, rk0, k0, i0, vw0, totstr, iw0;

scalar
	esubu		Intertemporal elasticity			/1/,
	esuba		Elasticity in agriculture			/1/,
	esubi		Elasticity in non-agriculture			/1/,

	esubwc		Elasticity between water and land in cons.	/0.25/,
	esubwi		Elasticity between water and land in prod.	/0.25/,
	esubwa		Elasticity between water and land in ag.	/0.25/

	etrnx		Elasticity of transformation in prod.		/1/,
	etrnstr		Elasticity of transformation in storage		/0/;

parameter wtruse, consuse;

wtruse(s) = wtrva(s)/output(s);
consuse = reswtr/sum(r, w0(r));
display reswtr, wtruse, consuse;

$ontext

$model:wtr
   
$sectors:
	        indu(t)			! Industrial output
		comm(t)			! Commerical output
		irr_ag(t)		! Irrigated agricultural output
		dry_ag(t)		! Drycrop agricultural output
		k(p,t)			! Capital
		inv(p,t)		! Investment
		e(s,t)			! Sectoral supply
		x(g,t)$x0(g)		! Commodity export
		m(g,t)$m0(g)		! Commodity import
		w(r,t)			! Final demand aggregator
		u(r)			! Intertemporal demand aggregator
		restor(q,t)		! Intertemporal storage
		usestor(q,t)		! Storage use
		stor(q,t)		! Investment in storage
		lndbuy(q)		! Land purchases
		wtrbuy(q,t)		! Water purchases

$commodities:
		py(s,t)			! Output price index
		pl(t)			! Labor price
		pfx(t)			! Balance of payments constraint
		pd(g,t)			! Domestic supply price
		px(g,t)$x0(g)		! Export supply price
		pm(g,t)$m0(g)		! Import demand price
		pu(r)			! Intertemporal index
		pw(r,t)			! Final demand index
		rk(p,t)			! Return to capital
		pkt(p)			! Terminal capital price
		pk(p,t)			! Price of capital
		plnd(q,t)		! Price of land
		pwtr(q,t)		! Price of water
		pstor(q,t)		! Price of water storage
		tstor(q,t)		! Tickets for water storage
		ttrd(q,t)		! Tickets for water trading
		pstrt(q)		! Terminal storage price
		pstr(q,t)

$consumers:
		ra(r)			! Representative subregion agents
		gov			! Government

$auxiliary:
		kt(p)			! Terminal capital constraint
		st(q)			! Terminal storage constraint

$prod:indu(t)		s:esubwi		a:esubi		g.tl(a):4
	o:py("IND",t)		q:output("IND")
	i:pd(g,t)		q:use(g,"IND")					g.tl:
	i:pm(g,t)		q:(sum(tr, import(g,"IND",tr)))	g.tl:
	i:pl(t)			q:labor("IND")		a:
	i:rk("INDU",t)		q:capital("IND")	a:
	i:plnd("MUN",t)		q:lndva("IND")		a:
	i:pwtr("MUN",t)		q:wtrva("IND")		
	  
$prod:comm(t)		s:esubwi		a:esubi		g.tl(a):4
	o:py("COM",t)		q:output("COM")
	i:pd(g,t)		q:use(g,"COM")					g.tl:
	i:pm(g,t)		q:(sum(tr, import(g,"COM",tr)))	g.tl:
	i:pl(t)			q:labor("COM")		a:
	i:rk("COMM",t)		q:capital("COM")	a:
	i:plnd("MUN",t)		q:lndva("COM")		a:
	i:pwtr("MUN",t)		q:wtrva("COM")
			  
$prod:irr_ag(t)		s:esubwa		a:esuba		g.tl(a):4
	o:py("AGR",t)		q:(output("AGR")*0.49)
	i:pd(g,t)		q:(use(g,"AGR")*0.49)					g.tl:
	i:pm(g,t)		q:(sum(tr,import(g,"AGR",tr))*0.49)	g.tl:
	i:pl(t)			q:(labor("AGR")*0.49)	a:
	i:rk("IRRAG", t)	q:irrcap		a:
	i:plnd("AG",t)		q:irrland		a:
	i:pwtr("AG",t)		q:wtrva("AGR")

$prod:dry_ag(t)		s:esuba		g.tl:4
	o:py("AGR",t)		q:(output("AGR")*0.51)
	i:pd(g,t)		q:(use(g,"AGR")*0.51)					g.tl:
	i:pm(g,t)		q:(sum(tr,import(g,"AGR",tr))*0.51)	g.tl:
	i:pl(t)			q:(labor("AGR")*0.51)
	i:rk("DRYAG", t)	q:drycap		
	i:plnd("AG",t)		q:dryland		

$prod:k(p,t)	t:0
	o:pk(p,t+1)		q:(srvshr*k0(p))
	o:pkt(p)$tlast(t)	q:(srvshr*k0(p))
	o:rk(p,t)		q:(rk0*k0(p))
	i:pk(p,t)		q:k0(p)

$prod:inv("IRRAG",t)		t:0
	o:pk("IRRAG",t+1)	q:(per*i0("IRRAG"))
	o:pkt("IRRAG")$tlast(t)	q:(per*i0("IRRAG"))
	i:py("AGR",t)		q:i0("IRRAG")

$prod:inv("DRYAG",t)		t:0
	o:pk("DRYAG",t+1)	q:(per*i0("DRYAG"))
	o:pkt("DRYAG")$tlast(t)	q:(per*i0("DRYAG"))
	i:py("AGR",t)		q:i0("DRYAG")

$prod:inv("COMM",t)			t:0
	o:pk("COMM",t+1)	q:(per*i0("COMM"))
	o:pkt("COMM")$tlast(t)	q:(per*i0("COMM"))
	i:py("COM",t)		q:i0("COMM")

$prod:inv("INDU",t)			t:0
	o:pk("INDU",t+1)	q:(per*i0("INDU"))
	o:pkt("INDU")$tlast(t)	q:(per*i0("INDU"))
	i:py("IND",t)		q:i0("INDU")

*       Export activity:

$prod:e(s,t)  t:etrnx	 g.tl(t):4
	o:pd(g,t)		q:(make(s,g)-mkepct(s,g)*inv0(s))		g.tl:
	o:px(g,t)		q:(sum(tr,export(s,g,tr)-exppct(s,g,tr)*inv0(s)))  g.tl:
	i:py(s,t)		q:(output(s)-inv0(s))

$prod:w(r,t)		s:esubwc	a:1		g.tl(a):4
	o:pw(r,t)		q:w0(r)
	i:pd(g,t)		q:(sum(i,outpct(r,i)*iuse(g,i)))	g.tl:
	i:pm(g,t)		q:(sum((i,tr), outpct(r,i)*import(g,i,tr)))	g.tl:
	i:plnd("MUN",t)		q:(reslpct(r)*reslnd)	a:
	i:pwtr("MUN",t)		q:(reswpct(r)*reswtr)	

$prod:u(r)	s:esubu
	o:pu(r)			q:(sum(t,qref(t)*pref(t)*w0(r)))
	i:pw(r,t)		q:(qref(t)*w0(r))	p:pref(t)

*	Storage

$prod:stor(q,t)		t:0
	o:pstor(q,t+1)		q:(per*iw0(q))
	o:pstrt(q)$tlast(t)	q:(per*iw0(q))
	i:pwtr(q,t)		q:iw0(q)

$prod:usestor(q,t)
	o:pwtr(q,t)		q:(vw0(q)*(1-trcost))
	i:pstr(q,t)		q:(rw0*totstr(q))

$peps:0
$prod:restor(q,t)	s:0		t:etrnstr
	o:pstor(q,t+1)		q:(wsrvshr*totstr(q))
	o:pstrt(q)$tlast(t)	q:(wsrvshr*totstr(q))
	o:pstr(q,t)		q:(rw0*totstr(q))
	i:tstor(q,t)		q:totstr(q)	p:0
	i:pstor(q,t)		q:totstr(q)

$prod:wtrbuy(q,t)	s:0
	o:pwtr(q,t)		q:(1-trcost)
	i:ttrd(qq,t)$(num(qq) ne num(q))		q:1		p:0
	i:pwtr(qq,t)$(num(qq) ne num(q))		q:1
$peps:1e-6

*       Commodity spot (fixed export and import prices):

$prod:x(g,t)$x0(g)		s:4
	o:pfx(t)				q:(x0(g)*(1-trcost))
	i:px(g,t)				q:x0(g)

$prod:m(g,t)$m0(g)		t:4
	o:pm(g,t)				q:(m0(g)*(1-trcost))
	i:pfx(t)				q:m0(g)

$prod:lndbuy(q)		s:0
	o:plnd(q,t)				q:(1-trcost)
	i:plnd(qq,t)$(num(qq) ne num(q))	q:1

$demand:ra(r)
	d:pu(r)			q:(sum(t, qref(t)*w0(r)*pref(t)))
 	e:pd(g,t)		q:(qref(t)*di0(r,g))
	e:px(g,t)		q:(qref(t)*xi0(r,g))
	e:pl(t)			q:(qref(t)*lbrend(r))
	e:plnd(q,t)		q:(qnref(t)*lndend(r,q))
	e:pk(p,tfirst)		q:(totpct(r)*k0(p))
	e:pkt(p)		q:(-totpct(r))			r:kt(p)
	e:pstor(q,tfirst)	q:(wtrpct(r)*totstr(q))
	e:pstrt(q)		q:(-wtrpct(r))		r:st(q)
	e:pwtr(q,t)		q:(qnref(t)*(snryld(t)*totswtr(r,q)+jnryld(t)*totjwtr(r,q)))
	e:pfx(t)		q:(qref(t)*(totpct(r)*bopdef + ftrns0(r)))

$demand:gov
 	d:pfx(t)		q:(sum(q, trdtix(q,t)+stortix(q,t)))
	e:ttrd(q,t)		q:trdtix(q,t)
	e:tstor(q,t)		q:stortix(q,t)

$constraint:kt(p)
	sum(t$tlast(t+1), indu(t+1)*inv(p,t) - indu(t)*inv(p,t+1)) =e= 0;

$constraint:st(q)
	sum(t$tlast(t+1), indu(t+1)*stor(q,t) - indu(t)*stor(q,t+1)) =e= 0;

$report:
		v:hw(r)	w:ra(r)

$offtext

$sysinclude mpsgeset wtr

indu.l(t) = qref(t);
comm.l(t) = qref(t);
irr_ag.l(t) = qref(t);
dry_ag.l(t) = qref(t);
k.l(p,t) = qref(t);
inv.l(p,t) = qref(t);
e.l(s,t) = qref(t);
w.l(r,t) = qref(t);
stor.l(q,t) = qref(t);
restor.l(q,t) = qref(t);
usestor.l(q,t) = qref(t);
x.l(g,t)$x0(g) = qref(t);
m.l(g,t)$m0(g) = qref(t);
lndbuy.l(q) = 0;

py.l(s,t) = pref(t);
pl.l(t) = pref(t);
pfx.l(t) = pref(t);
pd.l(g,t) = pref(t);
px.l(g,t)$x0(g) = pref(t);
pm.l(g,t)$m0(g) = pref(t);
pw.l(r,t) = pref(t);
rk.l(p,t) = pref(t);

pk.l(p,t) = pref(t)*pk0;
pkt.l(p) = sum(t$tlast(t), pk.l(p,t)*(1/(1+ir)**per));
pstor.l(q,t) = pref(t)*pk0;
pstrt.l(q) = sum(t$tlast(t), pstor.l(q,t)*(1/(1+ir)**per));
pwtr.l(q,t) = pref(t);
pstr.l(q,t) = pref(t);
plnd.l(q,t) = pref(t);
kt.l(p) = sum(tlast, qref(tlast)*(srvshr*k0(p)+per*i0(p)));
st.l(q) = sum(tlast, qref(tlast)*(wsrvshr*totstr(q)+per*iw0(q)));

*	All water trading is set to zero in the pseudo-benchmark.
*	Storage and trading constraints are also set to zero.

tstor.l(q,t) = 0;
ttrd.l(q,t) = 0;
wtrbuy.l(q,t) = 0;

wtr.iterlim = 0;
* [testing repository: kept: the next two solves, with iterlim = 0, evaluate the pseudo-benchmark; the first one's marginals give the data ftrns0]
$include WTR.GEN
solve wtr using mcp;

*	Trial run to determine intra-regional factor transfers in benchmark

ftrns0("RUR") = -pu.m("URB")/sum(t, pref(t)*qref(t));
ftrns0("URB") = pu.m("URB")/sum(t, pref(t)*qref(t));

$include WTR.GEN
solve wtr using mcp;

parameter
dag_out		Dry agriculture output,
iag_out		Irrigated agriculture output,
ag_out		Total agricultural output,
com_out		Commercial output,
ind_out		Industrial output,

dag_tr		Dry agriculture output for 10% transfer increase,
iag_tr		Irrigated agriculture output for 10% transfer increase,
ag_tr		Total agricultural output for 10% transfer increase,
com_tr		Commercial output for 10% transfer increase,
ind_tr		Industrial output for 10% transfer increase,

dag_st		Dry agriculture output for 10% storage increase,
iag_st		Irrigated agriculture output for 10% storage increase,
ag_st		Total agricultural output for 10% storage increase,
com_st		Commercial output for 10% storage increase,
ind_st		Industrial output for 10% storage increase,

dagch_st(t)	Dry agriculture output change for 10% storage increase,
iagch_st(t)	Irrigated agriculture output change for 10% storage increase,
agch_st(t)	Total agricultural output change for 10% storage increase,

dagch_tr(t)	Dry agriculture output change for 10% transfer increase,
iagch_tr(t)	Irrigated agriculture output change for 10% transfer increase,
agch_tr(t)	Total agricultural output change for 10% transfer increase,

lvl(r)		Welfare in benchmark,
lvl_st(r)	Welfare for 10% storage increase,
lvl_tr(r)	Welfare for 10% transfer increase,

evch_st(r)	Hicksian equivalent variation for 10% storage increase,
evch_tr(r)	Hicksian equivalent variation for 10% transfer increase,

wtrpr		Average water price in benchmark,
wtch_st		Average water price for 10% storage increase,
wtch_tr		Average water price for 10% transfer increase;

*	For real benchmark: 
*	1.	Natural resources are constrained to not grow.
*	2.	Storage constraint is set to storage capacity.
*	3.	Water trading is allowed only for non-native water.
*	4.	Periodic dry and wet seasons occur.

pwtr.lo(q,t) = 0.0001;
etrnstr = 4;
qnref(t) = 1;
trcost = 0.01;

stortix(q,t) = totstr(q)*res(q);
trdtix(q,t) = (nntvwtr/totwtr)*sum(r,totswtr(r,q)+totjwtr(r,q));

display stortix, trdtix;

set		dry(t)	/2004, 2020/,
		wet(t)	/2012, 2028/;

snryld(t)$dry(t) = 0.6;
jnryld(t)$dry(t) = 0.2;
snryld(t)$wet(t) = 1.3;
jnryld(t)$wet(t) = 1.3;

* [testing repository: commented out, a solver limit]
* option iterlim = 50000;
* wtr.iterlim = 50000;
* [testing repository: the iteration limit set to 0 above is reset to the GAMS default]
wtr.iterlim = 2e9;
$include WTR.GEN
solve wtr using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

lvl(r) = u.l(r);
dag_out(t) = dry_ag.l(t)*output("AGR")*0.51;
iag_out(t) = irr_ag.l(t)*output("AGR")*0.49;
ag_out(t) = dry_ag.l(t)*output("AGR")*0.51 + irr_ag.l(t)*output("AGR")*0.49;
ind_out = sum(t, indu.l(t)*output("IND"))/sum(t,1);
com_out = sum(t, comm.l(t)*output("COM"))/sum(t,1);
wtrpr(q) = sum(t, pwtr.l(q,t)*pwater(q))/sum(t,1);

*	For first counterfactual, storage is increased by 10%.

stortix("MUN",t) = totstr("MUN")*res("MUN")+0.1*pwater("MUN");
stortix("AG",t) = totstr("AG")*res("AG")+0.07*pwater("AG");

display stortix;

$include WTR.GEN
solve wtr using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

evch_st(r) = (u.l(r) - lvl(r))/lvl(r);
lvl_st(r) = ra.l(r)*evch_st(r);
dagch_st(t) = (dry_ag.l(t)*output("AGR")*0.51 - dag_out(t))/dag_out(t);
iagch_st(t) = (irr_ag.l(t)*output("AGR")*0.49 - iag_out(t))/iag_out(t);
agch_st(t) = ((dry_ag.l(t)*output("AGR")*0.51 + irr_ag.l(t)*output("AGR")*0.49) 
			- ag_out(t))/ag_out(t);
dag_st = sum(t, dagch_st(t))/sum(t,1);
iag_st = sum(t, iagch_st(t))/sum(t,1);
ag_st = sum(t, agch_st(t))/sum(t,1);
ind_st = ((sum(t, indu.l(t)*output("IND"))/sum(t,1)) - ind_out)/ind_out;
com_st = ((sum(t, comm.l(t)*output("COM"))/sum(t,1)) - com_out)/com_out;
wtch_st(q) = ((sum(t, pwtr.l(q,t)*pwater(q))/sum(t, 1)) - wtrpr(q))/wtrpr(q);

*	For third counterfactual, storage is set back to current level. 
*	Trade is allowed for 10% of native water as well as non-native.

stortix(q,t) = totstr(q)*res(q);
trdtix(q,t) = ((nntvwtr+0.1*ntvwtr)/totwtr)*sum(r,totswtr(r,q)+totjwtr(r,q));
display stortix, trdtix;

$include WTR.GEN
solve wtr using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

evch_tr(r) = (u.l(r) - lvl(r))/lvl(r);
lvl_tr(r) = ra.l(r)*evch_tr(r);
dagch_tr(t) = (dry_ag.l(t)*output("AGR")*0.51 - dag_out(t))/dag_out(t);
iagch_tr(t) = (irr_ag.l(t)*output("AGR")*0.49 - iag_out(t))/iag_out(t);
agch_tr(t) = ((dry_ag.l(t)*output("AGR")*0.51 + irr_ag.l(t)*output("AGR")*0.49) 
			- ag_out(t))/ag_out(t);
dag_tr = sum(t, dagch_tr(t))/sum(t,1);
iag_tr = sum(t, iagch_tr(t))/sum(t,1);
ag_tr = sum(t, agch_tr(t))/sum(t,1);
ind_tr = ((sum(t, indu.l(t)*output("IND"))/sum(t,1)) - ind_out)/ind_out;
com_tr = ((sum(t, comm.l(t)*output("COM"))/sum(t,1)) - com_out)/com_out;
wtch_tr(q) = ((sum(t, pwtr.l(q,t)*pwater(q))/sum(t, 1)) - wtrpr(q))/wtrpr(q);

file resul /f4a5c2i5.dat/;

put resul;

put 'ESUB Utility:' esubu /;
put 'ESUB Agriculture:' esuba /;
put 'ESUB Non-Agriculture:' esubi /;
put 'ESUB Dom Water-Cons:' esubwc /;
put 'ESUB Ag Water-Prod:' esubwa /;
put 'ESUB Ind Water-Prod:' esubwi //;
put '                          Strg %   Trnsfr %' /;
loop(r, 
put 'Util Chng:' r.tl:10:4 evch_st(r):10:4 ',' evch_tr(r):10:4/;
);
*loop(t,
*put t.tl dagch_st(t):10:4 ',' dagch_tr(t):10:4 /;
*);
*loop(t,
*put t.tl iagch_st(t):10:4 ',' iagch_tr(t):10:4 /;
*);
*loop
*(t,
*put t.tl agch_st(t):10:4 ',' agch_tr(t):10:4 /;
*);
put 'Dry Ag Chng:' dag_st:10:4 ',' dag_tr:10:4 /;
put 'Irr Ag Chng:' iag_st:10:4 ',' iag_tr:10:4 /;
put 'Ag Chng:' ag_st:10:4 ',' ag_tr:10:4 /;
put 'Ind Chng:' ind_st:10:4 ',' ind_tr:10:4 /;
put 'Com Chng:' com_st:10:4 ',' com_tr:10:4 /;
loop(q,
put 'WtrPr Chng:' q.tl:10:4 wtch_st(q):10:4 ',' wtch_tr(q):10:4 /;
);
