*! title: Ideal Diode Example (Acary)
*! source: MCPLIB, public/acaryA-PS
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of mcplib2/public/acaryA-PS.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Vincent Acary (Grenoble): example (a) of the book by Acary and Brogliato (comments below).
* The two solves are instances: the theta-method discretization, and the implicit mid-point
* rule started from its solution.
* Solver limits, solver selections and option files commented out.
* Instances, selected with --run (default 1):
*   run=1  theta method
*   run=2  implicit mid-point rule
$if not set run $set run 1
$ifE (%run%<1)or(%run%>3) $abort --run must be between 1 and 3
$title Ideal Diode Example (Acary)

$ontext
Example (a), pg 6, 7, 10 , Acary, Brogliato book.
Uses definition 3.2 of Pang Stewart paper.
$offtext

scalar R /10/, L /1/, pi, C;
pi = 4*arctan(1.0);
C = 1/sqr(2*pi);

scalar dt /5e-3/;
set t /0*1000/;
set s(t) 'for recursive solution';

set i /1*2/; alias(i,j);
parameter xinit(i) / 1 1, 2 -1/;
parameter A(i,j), B(i);
A('1','1') = -dt/(R*C); A('1','2') = dt; 
A('2','1') = -dt/(L*C); A('2','2') = 0; 
B('1') = -dt/R; B('2') = -dt/L;

scalar thetaDE 'implicit(0), explicit (1), semi (0,1)' /0/;
scalar thetaVI;

variables x(i,t), lambda(t);
equations def32x(i,t), w(t);

* drop last value of t equation
def32x(i,t+1)$s(t)..
  x(i,t+1) =e= x(i,t) + sum(j, A(i,j)*(thetaDE*x(j,t)+(1-thetaDE)*x(j,t+1))) 
               + B(i)*lambda(t+1); 

w(t+1)$s(t)..
  lambda(t+1)/R + (thetaVI*x('1',t)+(1-thetaVI)*x('1',t+1))/(R*C) 
  - (thetaVI*x('2',t) + (1-thetaVI)*x('2',t+1)) =g= 0;

model acary /def32x.x, w.lambda/;

x.fx(i,'0') = xinit(i);
lambda.fx('0') = 0;
lambda.lo(t) = 0;

$ontext
* following generates a gdx file of the jacobian
* [testing repository: commented out, a solver selection or option file]
* option mcp=convert;
$onecho > convert.opt
jacobian
$offecho
* [testing repository: commented out, a solver selection or option file]
* acary.optfile = 1;
$offtext

s(t) = yes;
thetaVI = thetaDE;
solve acary using mcp;
$if %run% == 1 $exit

$ontext
* solve 3.3 recursively (following works well)
thetaVI = 0;
s(t) = no;
alias(t,tt);
loop(tt$(ord(tt) lt card(tt)),
  s(tt) = yes;
  x.fx(i,s) = x.l(i,s);
  lambda.fx(s) = lambda.l(s);
  solve acary using mcp;
  s(tt) = no;
);  

* 3.3
thetaVI = 0;
s(t) = yes$(ord(t) gt 1);
x.lo(i,s) = -inf; x.up(i,s) = inf;
lambda.lo(s) = 0; lambda.up(s) = inf;
s('0') = yes;
* [testing repository: commented out, a solver limit]
* acary.iterlim = 0;
solve acary using mcp;

* 3.4
thetaVI = 1;
solve acary using mcp;
$offtext

variables k1(i,t);
equations defx(i,t), defk1(i,t);

* implicit mid-point rule 
* see Dontchev/Lempio pg 276

* drop last value of t equation
defx(i,t+1)..
  x(i,t+1) =e= x(i,t) + k1(i,t);
  
defk1(i,t)..
  k1(i,t) =e= sum(j, A(i,j)*(x(j,t)+0.5*k1(j,t))) 
               + B(i)*lambda(t+1); 

model acarymid /defx.x, w.lambda, defk1.k1 /;

thetaVI = 0;
solve acarymid using mcp;
$if %run% == 2 $exit

parameter lam(t);
lam(t) = lambda.l(t);
execute_unload "lam.gdx", lam;

$exit
* $ontext
* Runge-Kutta (2)
thetaDE = 1;
thetaVI = 0;

defk1(i,t)..
  k1(i,t) =e= sum(j, A(i,j)*(thetaDE*x(j,t)+(1-thetaDE)*x(j,t+1))) 
               + B(i)*lambda(t+1); 

defx(i,t+1)..
  x(i,t+1) =e= x(i,t) + k1(i,t)/2
    + (sum(j, A(i,j)*(x(j,t) + k1(j,t))) 
       + B(i)*lambda(t+1))/2; 
* $offtext

v(t+1)..
  mu(t+1)/R + (x('1',t)+k1('1',t))/(R*C) 
  - (x('2',t) + k1('2',t)) =g= 0;


model acaryRK2 /defx.x, w32.lambda, defk1.k1 /;

mu.lo(t) = 0;
solve acaryRK2 using mcp;

* Not clear to me how to implement RK4 method
