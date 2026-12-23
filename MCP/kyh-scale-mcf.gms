*! title: Contact problem with friction as kyh-scale, friction rows rewritten, unit start
*! source: MCPLIB, kyh-scale-mcf
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of kyh-scale-mcf.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The scaling of rows (contact.scaleopt) is part of the model and kept.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Instances, selected with --run (default 1):
*   run=1  from the default levels
*   run=2  from the starting point set before the second solve
* [testing repository: email addresses in the comments are removed.]
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
$ontext
My problem has 2 NCPs and 9 NEs:

NCP: gap2, gap5
NE:gap1, gap3, gap4, gap6, gap7, gap8 ,gap9, gapa, gapb

And My problem has 11 variables:

positive variable: pt, z2
variables: z1, pa, pb, dn, da, db, dt, x, y

The equations that I want to solve are as follow:

dn=sum(j,q11(i,j)*z1(j))+sum(j,q12(i,j)*pa(j)) sum(j,q13(i,j)*pb(j))+q1(i)
da=sum(j,q21(i,j)*z1(j))+sum(j,q22(i,j)*pa(j)) sum(j,q23(i,j)*pb(j))+q2(i)
db=sum(j,q31(i,j)*z1(j))+sum(j,q32(i,j)*pa(j)) sum(j,q33(i,j)*pb(j))+q3(i)
x(i)*dt(i)-da(i)=0
y(i)*dt(i)-db(i)=0
pt(i)+z2(i)=z1(i)
x(i)*pt(i)*frictn-pa(i)=0
y(i)*pt(i)*frictn-pb(i)=0
y(i)*y(i)+x(i)*x(i)=1
(dn, pt)=0, dn>=0, pt>=0                (NCP)
(dt,z2)=0, dt>=0, z2>=0                 (NCP)


The gams input file of the above problem is attached(path.gms)


I hope you can help me.

Thank you

sincerely,

Yun Hyeok Kim ([address removed])
$offtext

 SETS
i/1*  4/;
 alias(i,j);

 scalars
frictn /  .100/;
 parameters
 q11(i,j) matrix
 /
  1.  1    .31981583799905E+05,
  1.  2   -.15989117990798E+05,
  1.  3    .79937222160250E+04,
  1.  4   -.15989117990798E+05
  2.  1   -.15989117990798E+05,
  2.  2    .31981583799905E+05,
  2.  3   -.15989117990798E+05,
  2.  4    .79937222160251E+04
  3.  1    .79937222160251E+04,
  3.  2   -.15989117990798E+05,
  3.  3    .31981583799905E+05,
  3.  4   -.15989117990798E+05
  4.  1   -.15989117990798E+05,
  4.  2    .79937222160251E+04,
  4.  3   -.15989117990798E+05,
  4.  4    .31981583799905E+05
 /,
 q12(i,j) matrix
 /
  1.  1   -.20921785437997E+01,
  1.  2   -.41778749694065E+00,
  1.  3    .20899235942543E+00,
  1.  4    .10459249427632E+01
  2.  1    .41778749694065E+00,
  2.  2    .20921785437997E+01,
  2.  3   -.10459249427632E+01,
  2.  4   -.20899235942543E+00
  3.  1   -.20899235942543E+00,
  3.  2   -.10459249427632E+01,
  3.  3    .20921785437997E+01,
  3.  4    .41778749694065E+00
  4.  1    .10459249427632E+01,
  4.  2    .20899235942543E+00,
  4.  3   -.41778749694065E+00,
  4.  4   -.20921785437997E+01
 /,
 q13(i,j) matrix
 /
  1.  1   -.20921785437997E+01,
  1.  2    .10459249427632E+01,
  1.  3    .20899235942543E+00,
  1.  4   -.41778749694064E+00
  2.  1    .10459249427632E+01,
  2.  2   -.20921785437997E+01,
  2.  3   -.41778749694065E+00,
  2.  4    .20899235942543E+00
  3.  1   -.20899235942543E+00,
  3.  2    .41778749694064E+00,
  3.  3    .20921785437997E+01,
  3.  4   -.10459249427632E+01
  4.  1    .41778749694064E+00,
  4.  2   -.20899235942543E+00,
  4.  3   -.10459249427632E+01,
  4.  4    .20921785437997E+01
 /,
 q22(i,j) matrix
 /
  1.  1    .31981583799905E+05,
  1.  2   -.15984933283238E+05,
  1.  3    .79916300156669E+04,
  1.  4   -.15989117990798E+05
  2.  1   -.15984933283238E+05,
  2.  2    .31981583799905E+05,
  2.  3   -.15989117990798E+05,
  2.  4    .79916300156669E+04
  3.  1    .79916300156669E+04,
  3.  2   -.15989117990798E+05,
  3.  3    .31981583799905E+05,
  3.  4   -.15984933283238E+05
  4.  1   -.15989117990798E+05,
  4.  2    .79916300156669E+04,
  4.  3   -.15984933283238E+05,
  4.  4    .31981583799905E+05
 /,
 q23(i,j) matrix
 /
  1.  1   -.20921785437997E+01,
  1.  2    .41778749694064E+00,
  1.  3    .20921785437997E+01,
  1.  4   -.41778749694065E+00
  2.  1   -.41778749694065E+00,
  2.  2    .20921785437997E+01,
  2.  3    .41778749694065E+00,
  2.  4   -.20921785437997E+01
  3.  1    .20921785437997E+01,
  3.  2   -.41778749694065E+00,
  3.  3   -.20921785437997E+01,
  3.  4    .41778749694065E+00
  4.  1    .41778749694065E+00,
  4.  2   -.20921785437997E+01,
  4.  3   -.41778749694064E+00,
  4.  4    .20921785437997E+01
 /,
 q33(i,j) matrix
 /
  1.  1    .31981583799905E+05,
  1.  2   -.15989117990798E+05,
  1.  3    .79916300156669E+04,
  1.  4   -.15984933283238E+05
  2.  1   -.15989117990798E+05,
  2.  2    .31981583799905E+05,
  2.  3   -.15984933283238E+05,
  2.  4    .79916300156669E+04
  3.  1    .79916300156669E+04,
  3.  2   -.15984933283238E+05,
  3.  3    .31981583799905E+05,
  3.  4   -.15989117990798E+05
  4.  1   -.15984933283238E+05,
  4.  2    .79916300156669E+04,
  4.  3   -.15989117990798E+05,
  4.  4    .31981583799905E+05
 /,
 q31(i,j) matrix
 /
  1.  1   -.20921785437997E+01,
  1.  2    .10459249427632E+01,
  1.  3   -.20899235942543E+00,
  1.  4    .41778749694064E+00
  2.  1    .10459249427632E+01,
  2.  2   -.20921785437997E+01,
  2.  3    .41778749694064E+00,
  2.  4   -.20899235942543E+00
  3.  1    .20899235942543E+00,
  3.  2   -.41778749694065E+00,
  3.  3    .20921785437997E+01,
  3.  4   -.10459249427632E+01
  4.  1   -.41778749694065E+00,
  4.  2    .20899235942543E+00,
  4.  3   -.10459249427632E+01,
  4.  4    .20921785437997E+01
 /,
 q32(i,j) matrix
 /
  1.  1   -.20921785437997E+01,
  1.  2   -.41778749694065E+00,
  1.  3    .20921785437997E+01,
  1.  4    .41778749694065E+00
  2.  1    .41778749694065E+00,
  2.  2    .20921785437997E+01,
  2.  3   -.41778749694065E+00,
  2.  4   -.20921785437997E+01
  3.  1    .20921785437997E+01,
  3.  2    .41778749694065E+00,
  3.  3   -.20921785437997E+01,
  3.  4   -.41778749694064E+00
  4.  1   -.41778749694065E+00,
  4.  2   -.20921785437997E+01,
  4.  3    .41778749694065E+00,
  4.  4    .20921785437997E+01
 /,
 q21(i,j) matrix
 /
  1.  1   -.20921785437997E+01,
  1.  2    .41778749694065E+00,
  1.  3   -.20899235942543E+00,
  1.  4    .10459249427632E+01
  2.  1   -.41778749694065E+00,
  2.  2    .20921785437997E+01,
  2.  3   -.10459249427632E+01,
  2.  4    .20899235942543E+00
  3.  1    .20899235942543E+00,
  3.  2   -.10459249427632E+01,
  3.  3    .20921785437997E+01,
  3.  4   -.41778749694065E+00
  4.  1    .10459249427632E+01,
  4.  2   -.20899235942543E+00,
  4.  3    .41778749694064E+00,
  4.  4   -.20921785437997E+01
 /,
 q1(i) load
 /
  1   -.36321888417151E+02,
  2   -.36321888416845E+02,
  3   -.36321888416918E+02,
  4   -.36321888416307E+02
 /,
 q2(i) load
 /
  1   -.15558455436592E+02,
  2    .15558455436592E+02,
  3    .15558455436592E+02,
  4   -.15558455436592E+02
 /,
 q3(i) load
 /
  1   -.15558455436592E+02,
  2   -.15558455436592E+02,
  3    .15558455436592E+02,
  4    .15558455436592E+02
 /;

 Positive variables
 pt(i),
 dt(i);
 Variables
 z1(i),
 x(i),
 y(i),
 pa(i),
 pb(i);
 equations
 dn(i),
 z2(i),
 gap7(i),
 gap8(i),
 gap9(i),
 gapa(i),
 gapb(i);

 dn(i).. sum(j,q11(i,j)*z1(j))+sum(j,q12(i,j)*pa(j))+  
  sum(j,q13(i,j)*pb(j))+q1(i) =g= 0;

 z2(i).. z1(i) =g= pt(i);

 gapa(i).. x(i)*dt(i) =e= 
sum(j,q21(i,j)*z1(j))+sum(j,q22(i,j)*pa(j))+  
  sum(j,q23(i,j)*pb(j))+q2(i);

 gapb(i).. y(i)*dt(i) =e= 
sum(j,q31(i,j)*z1(j))+sum(j,q32(i,j)*pa(j))+  
  sum(j,q33(i,j)*pb(j))+q3(i);

 gap7(i).. pa(i)/frictn =e= x(i)*pt(i);
* gap7(i).. x(i)*pt(i) =e= pa(i)/frictn;

 gap8(i).. pb(i)/frictn =e= y(i)*pt(i);
* gap8(i).. y(i)*pt(i) =e= pb(i)/frictn;

 gap9(i).. y(i)*y(i)+x(i)*x(i)=e=1;

 model contact /dn.pt,z2.dt,gapa.x,gapb.y,gap7.pa,gap8.pb,gap9.z1/;

contact.scaleopt = 1;
dn.scale(I) = 1000;
gapa.scale(I) = 1000;
gapb.scale(I) = 1000;

pa.l(i) = 1;
pb.l(i) = 1;
z1.l(i) = 1;
y.l(i) = 1;
x.l(i) = 1;

$if %run% == 1 solve contact using mcp;
$if %run% == 1 $exit


pa.l(i) = 0;
pb.l(i) = 0;
z1.l(i) = 0;
dt.l(i) = 0;

pt.l(i) = 1e-1;
x.l(i) = 1/sqrt(2); 
x.l('2') = -x.l('2'); 
x.l('3') = -x.l('3');
y.l(i) = 1/sqrt(2); 
y.l('3') = -y.l('3'); 
y.l('4') = -y.l('4');


$if %run% == 2 solve contact using mcp;

