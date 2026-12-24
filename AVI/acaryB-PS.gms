*! title: Ideal Diode Example (Acary)
*! source: MCPLIB, public/acaryB-PS
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of mcplib2/public/acaryB-PS.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Vincent Acary (Grenoble): example (b) of the book by Acary and Brogliato (comments below).
* Unchanged apart from this header.
$title Ideal Diode Example (Acary)

$ontext
Example (b), pg 6,7, 11 , Acary, Brogliato book.
Uses discretization as per Pang/Stewart paper and Dontchev paper
$offtext

scalar R /10/, L /1/, pi, C;
pi = 4*arctan(1.0);
C = 1/sqr(2*pi);

scalar dt /5e-3/;
set t /0*1000/;

set i /1*2/; alias(i,j);
parameter xinit(i) / 1 1, 2 1/;
parameter A(i,j), B(i);
A('1','1') = 0; A('1','2') = -dt; 
A('2','1') = dt/(L*C); A('2','2') = 0; 
B('1') = dt; B('2') = 0;

scalar thetaDE 'implicit(0), explicit (1), semi (0,1)' /0/;
scalar thetaVI;

variables x(i,t), lambda(t);
equations def32x(i,t), w(t);

* drop last value of t equation
def32x(i,t+1)..
  x(i,t+1) =e= x(i,t) + sum(j, A(i,j)*(thetaDE*x(j,t)+(1-thetaDE)*x(j,t+1))) 
               + B(i)*lambda(t+1); 

w(t+1)..
  lambda(t+1)*R + (thetaVI*x('1',t) + (1-thetaVI)*x('1',t+1))/C =g= 0;

model acary /def32x.x, w.lambda/;

x.fx(i,'0') = xinit(i);
* lambda.fx('0') = 0;
lambda.lo(t) = 0;

thetaVI = thetaDE;
solve acary using mcp;

$ontext
* 3.3
thetaVI = 0;
solve acary using mcp;

* 3.4
thetaVI = 1;
solve acary using mcp;
$offtext

parameter lam(t);
lam(t) = lambda.l(t);
execute_unload "lam.gdx", lam;

