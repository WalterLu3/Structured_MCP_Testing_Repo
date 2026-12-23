*! title: Differential Inclusion
*! source: MCPLIB, public/dontchev33-orig
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of mcplib2/public/dontchev33-orig.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Asen Dontchev: Acary's example solved with the implicit mid-point rule of Dontchev and Lempio (comments below).
* The two solves are instances: the theta-method discretization, and the implicit mid-point
* rule started from its solution.
* Instances, selected with --run (default 1):
*   run=1  theta method
*   run=2  implicit mid-point rule
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
$title Differential Inclusion

$ontext
Example 3.3, pg 271, Dontchev/Lempio SIREV 34 (1992)
Uses definition 3.2 of Pang Stewart paper.
$offtext

scalar pi;
pi = 4*arctan(1.0);

scalar dt /5e-3/;
set t /0*1600/;

set i /1*2/; alias(i,j);
parameter xinit(i) / 1 3, 2 4/;
parameter A(i,j), B(i);
A('1','1') = 0; A('1','2') = dt; 
A('2','1') = -dt; A('2','2') = -0.2*dt; 
B('1') = 0; B('2') = -4*dt;

scalar thetaDE 'implicit(0), explicit (1), semi (0,1)' /0/;
* implicit is much better!
scalar thetaVI;

variables x(i,t), v(t), x2minus(t);
equations def32x(i,t), w1(t), w2(t);

* drop last value of t equation; note - ord(t) = t + 1
def32x(i,t+1)..
  x(i,t+1) =e= x(i,t) + sum(j, A(i,j)*(thetaDE*x(j,t)+(1-thetaDE)*x(j,t+1))) 
               + B(i)*(1-v(t+1)) + 2*dt*cos(pi*ord(t)*dt)$sameas(i,'2'); 

* the complementarity here models 1-v(t) = sgn(x(2,t)), where sgn is defined
* in the sense of control theorists 1, [-1,1],-1 depending on x > = or < 0

w1(t+1)..
  thetaVI*x('2',t) +(1-thetaVI)*x('2',t+1) + x2minus(t+1) =g= 0;

w2(t+1)..
  2 - v(t+1) =g= 0;

model acary /def32x.x, w1.v, w2.x2minus/;

x.fx(i,'0') = xinit(i);
v.lo(t) = 0;
x2minus.lo(t) = 0;

thetaVI = thetaDE;
solve acary using mcp;
$if %run% == 1 $exit

variables k1(i,t);
equations defx(i,t), defk1(i,t);

* implicit mid-point rule 
* see Dontchev/Lempio pg 276

* drop last value of t equation
defx(i,t+1)..
  x(i,t+1) =e= x(i,t) + k1(i,t);
  
defk1(i,t)..
  k1(i,t) =e= sum(j, A(i,j)*(x(j,t)+0.5*k1(j,t))) 
               + B(i)*(1-v(t+1)) + 2*dt*cos(pi*(ord(t)-0.5)*dt)$sameas(i,'2'); 

model acarymid /defx.x, w1.v, w2.x2minus, defk1.k1 /;

thetaVI = 0;
solve acarymid using mcp;

parameter zdot(t);
zdot(t) = x.l('2',t);
execute_unload "zdot.gdx", zdot;
