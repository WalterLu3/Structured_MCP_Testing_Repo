*! title: Oligopolistic electricity market with tradable NOx permits (Chen and Hobbs)
*! source: MCPLIB, yihsu/mcf
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of yihsu/mcf.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Yihsu Chen (Johns Hopkins University), the PJM electricity market model of Chen and Hobbs, An Oligopolistic Energy Market Model with Tradable NOx Permits (comments below).
* Michael Ferris's revision (mcf.gms) of yihsu/orig.gms, which replaces it; named yihsu (the
* MCPLIB folder) in the repository.
* Its include files are folded in: Data_4node_network_loss.txt, Data_4node_plant.txt.
* Solver limits, solver selections and option files are commented out.
$ontext
Title:   PJM_10node_conjecture.gms
Author:  Yihsu Chen, The Johns Hopkins University
Content: The code is writen for PJM electricity market model. In this model,
         some generators are assumed to exercise Cournot strategy in elec.
         market, while also allowing to exercise conjectured price response in
         NOx permit market. They are represented by st(f), and rpc(f), respec-
         tively, in the model.  The NOx cap is represented as a constraint, and
         SO2, acid rain title 4, is represented by multipling with SO2 permit
         price in supply curve.
Output:  ps.txt: producer surplus, nox trade, firm total sale, gen. cost, tot
         nox in OTC cap, tot NOx and firm capacity share
         ts_lcp.txt:  total sale of firm f at i node
         x_lcp.txt: individual generator output level
         pe_lcp.txt: price level of i at t period
         flow_lcp.txt: flow in the arcs
         w_lcp.txt: wheeling charge
         y_lcp.txt: outflow from node i
         pn_lcp.txt: permit price, tot OTC NOx and tot.NOx
Remark:  1. While rpc(f)=0 for all firms, the model reduces to "no conjectur price"
         While, in addition, st(f)=0 for all firms, the model reduces to perfect
         competition.
         2. The PTDF is no long used in this code.  Instead, KVL, KCL is explicitly
         represented by equations.
Paper:   "An Oligopolistic Energy Market Model with Tradable NOx permits", by
         Yihsu Chen and Benjamin F. Hobbs
$offtext
$inlinecom/* */
set
h plant index /1*25/
i node /1*4/
f firm /1*3/
t time period /1*3/
k loop /a,b/
p(f,i,h) plant dynamic set
att attributs /SCAP,COST,NOX,SO2,OTC,PCAID,OWNERID,ACIDRAIN/;

alias (i,j);
* --- begin Data_4node_network_loss.txt (folded in from the MCPLIB file)
set ij(i,j) adjacent node
/
1.2
1.4
2.1
2.3
2.4
3.2
3.4
4.1
4.2
4.3
/;

set v(i,j,k) loop
/
1.2.a
2.4.a
4.1.a
2.3.b
3.4.b
4.2.b
/
;


table
p0(i,t) vertical intercept
      1           2           3
1     602.015     364.111     394.454
2     855.112     419.549     364.111
3     709.370     386.285     364.111
4     709.370     386.285     364.111
;


table
q0(i,t)  horizontal intercept
      1            2          3
1     590.000     540.000     130.000
2     480.000     450.000     90.000
3     300.000     180.000     96.000
4     300.000     180.000     96.000
;

table
z(i,t) import electricity
       1    2    3
1      10   0    -10
2      0    0    0
3      0    0    0
4      0    0    0
;

table
loss(i,j)
         1            2            3            4
1        0.000        0.002        0.000        0.002
2        0.002        0.000        0.002        0.002
3        0.000        0.002        0.000        0.002
4        0.002        0.002        0.002        0.000
;

table
tlim(i,j) flow capacity
         1     2     3     4
1        0     85    0     100
2        85    0     40    50
3        0     40    0     40
4        100   50    40    0;

table
r(i,j) flow capacity
         1     2     3     4
1        0     1     0     1
2        1     0     1     1
3        0     1     0     1
4        1     1     1     1;











parameter
b(t)  block width /1 15,2 30,3 40/
qnox(f) inital permits /1 20,2 30,3 15/;
* --- end Data_4node_network_loss.txt
*qnox(f)=qnox(f)*0.80; /* 80% of permit used for compliance */
table
d(h,att) plant h
* --- begin Data_4node_plant.txt (folded in from the MCPLIB file)
	SCAP	COST	NOX	SO2	OTC	PCAID	OWNERID	ACIDRAIN
1	129	16.0019	5.3886	0.03752	1	1	1	1
2	155	16.0019	5.3886	0.00297	1	2	1	1
3	155	48.1552	1.7757	0.01051	1	3	1	1
4	2	86.7266	45.876	0.00333	0	1	1	1
5	2	86.7266	45.876	0.00333	0	2	1	1
6	2	86.7266	45.876	0.00333	0	3	1	1
7	2	86.7266	45.876	0.00333	0	1	1	1
8	86	34.5134	2.8853	0.00265	1	2	1	1
9	54	36.8608	3.6744	0.01921	1	3	2	0
10	80	17.9524	3.5495	0.00000	1	1	2	1
11	13	42.3203	9.1541	0.00034	1	2	2	1
12	13	42.3203	9.1541	0.00034	1	3	2	1
13	380	44.0968	2.0005	0.00408	1	1	2	1
14	23	23.7625	2.9210	0.01242	1	2	2	1
15	3	48.7947	3.6744	0.00273	1	3	2	1
16	4	48.7947	3.6744	0.00678	1	1	2	0
17	8	48.7947	3.6744	0.00640	1	2	2	1
18	11	48.7947	3.6744	0.00603	1	3	2	1
19	17	70.6620	3.7836	0.01321	1	1	3	1
20	26	55.9933	1.6801	0.00000	1	2	3	0
21	1.5	40.6844	1.0847	0.00000	1	3	3	1
22	6.25	28.4885	0.8705	0.00000	1	1	3	1
23	6.25	28.4885	0.8705	0.00000	1	2	3	1
24	6.3	27.8406	0.8474	0.00000	1	3	3	1
25	6.3	27.8406	0.8474	0.00000	1	1	3	1
* --- end Data_4node_plant.txt
;
*Define dynamic set*
p(f,i,h)=yes$(d(h,"PCAID")=ord(i) and d(h,"OWNERID")=ord(f));

loss(i,j)=0;
parameter
cap(i) total cap in node
fcap(f) firm capacity
e(f,i,h) emission rate
c(f,i,h) variable cost
st(f) strategy index /1 0,2 0,3 0/
npc(f) conjecture price slpe /1 0,2 0,3 0/;
**calculation**
e(f,i,h)$p(f,i,h)=d(h,"nox")/2000;
cap(i)=sum(p(f,i,h),d(h,"SCAP"));
c(f,i,h)$p(f,i,h)=d(h,"cost")+140*d(h,"SO2")*d(h,"acidrain");
fcap(f)=sum(h$(d(h,"OWNERID")=ord(f)),d(h,"SCAP"));

*initial values*
table pe_ini(i,t) intial value of price
            1           2           3
1     158.264     148.798      95.532
2     247.501     153.427      95.343
3     265.163     130.285      94.775
4     319.075     144.170      95.721
;

table ts_ini(i,t) total sales
            1           2           3
1     434.895     319.322      98.516
2     341.071     285.438      66.433
3     187.860     119.290      71.012
4     165.060     112.820      70.762
;

table t_ini(i,j,t) flow
         1           2           3
1.2      64.940      82.173      19.473
3.2      -4.940     -40.000     -39.355
1.4     100.000      79.055      20.118
2.4      35.060      0.00        0.645
3.4      40.000      36.882      40.000
;
t_ini("4","2","2")=3.118;

variables
y(i,t)  flow from hub to n at t period
ts(i,t) total s in n at period t
w(i,t)  wheeling charge from hub to n at t period
theta(f,t) dual of f firm's s at t period
pe(i,t) price of power
fnox(f) firm nox emission
totn(f) total nox
tau(k,t) dual of KVL
delta(t) dual of sum_y constraint

;

positive variables
gamma(i,t) dual of KCL
x(f,i,h,t) output of p plant in t period
s(f,i,t) s of firm f at node n in t period
rho(f,i,h,t) dual of plant h cap
lambda(i,j,t) dual of transmission capcacity
q(i,t) power purchased by ISO at node i
pn price of permits
tt(i,j,t) flow in arc ij in period t;

equations
f1(f,i,t) cp for s
f2(f,i,h,t) cp for x
f3(f,i,h,t) cp for rho
f4(f,t) cp for theta
g1(i,t) cp for y_it
g2(t) cp delta_t
g3(i,t) cp gamma_it
g4(i,t) cp q_it
g5(i,j,t) cp lambda_ijt
g6(i,j,t) cp t_ij
g7(k,t) cp for tau_kt
mc1(i,t) market clearing for power
mc2 cp for pn
df1(i,t) price of electricity
df2(f) firm total NOx emission
df3(i,t) total sales;



f1(f,i,t).. -pe(i,t)+w(i,t)+(p0(i,t)/q0(i,t))*s(f,i,t)$st(f)+theta(f,t)=g=0;
f2(f,i,h,t)$p(f,i,h).. c(f,i,h)-w(i,t)+[pn+npc(f)*(fnox(f)-qnox(f))]*e(f,i,h)$(d(h,"otc")=1)+rho(f,i,h,t)/b(t)-theta(f,t)=g=0;
f3(f,i,h,t)$p(f,i,h).. -x(f,i,h,t)+d(h,"scap")=g=0;
f4(f,t).. sum(p(f,i,h),x(f,i,h,t))-sum(i,s(f,i,t))=e=0;
g1(i,t)..-w(i,t)*b(t)+gamma(i,t)-delta(t)=g=0;
g2(t).. sum(i,y(i,t))=e=0;
g3(i,t)..y(i,t)+q(i,t)-sum(j$ij(i,j),tt(i,j,t)-tt(j,i,t)+loss(j,i)*tt(j,i,t)**2)=g=0;
g4(i,t)..pe(i,t)*b(t)-gamma(i,t)=g=0;
g5(i,j,t)$ij(i,j)..tlim(i,j)-tt(i,j,t)=g=0;
g6(i,j,t)$ij(i,j).. gamma(i,t)-gamma(j,t)+2*gamma(j,t)*loss(i,j)*tt(i,j,t)
                      +sum(k$v(i,j,k),tau(k,t)*r(i,j))-sum(k$v(j,i,k),tau(k,t)*r(j,i))+lambda(i,j,t)=g=0;
g7(k,t)..0 =e= sum((i,j)$v(i,j,k), r(i,j)*(tt(i,j,t)-tt(j,i,t)));
mc1(i,t).. y(i,t) =e= sum(p(f,i,h),x(f,i,h,t))+z(i,t)-sum(f,s(f,i,t));
mc2..   sum(f,qnox(f))-sum(f,fnox(f))=g=0;
df1(i,t).. pe(i,t)=e=p0(i,t)-(p0(i,t)/q0(i,t))*(ts(i,t)-q(i,t));
df2(f).. fnox(f)=e=sum((p(f,i,h),t)$(d(h,"otc")=1),x(f,i,h,t)*b(t)*e(f,i,h));
df3(i,t).. ts(i,t)=e=sum(f,s(f,i,t));


model conj /f1.s,f2.x,f3.rho,f4.theta,g1.y,g2.delta,g3.gamma,g4.q,g5.lambda,g6.tt,g7.tau,mc1.w,mc2.pn,df1.pe,df2.fnox,df3.ts/;
* [testing repository: commented out, a solver selection or option file]
* conj.optfile=1;
pe.l(i,t)=pe_ini(i,t);
tt.l(i,j,t)$ij(i,j)=t_ini(i,j,t);
x.l(f,i,h,t)=1;
tt.l(i,j,t)=1;
q.l(i,t)=10;

gamma.l(i,t) = 1;
s.l(f,i,t) = 1;
rho.l(f,i,h,t) = 1;
lambda.l(i,j,t) = 1;
pn.l  = 1;
* ts.l(i,t)=sum(f,s.l(f,i,t));
ts.l(i,t)=ts_ini(i,t);
fnox.l(f)=sum((p(f,i,h),t)$(d(h,"otc")=1),x.l(f,i,h,t)*b(t)*e(f,i,h));

conj.scaleopt = 0;
w.scale(i,t) = 1e5;
mc1.scale(i,t) = 1e5;
delta.scale(t) = 1e5;
g2.scale(t) = 1e5;
solve conj using MCP;

