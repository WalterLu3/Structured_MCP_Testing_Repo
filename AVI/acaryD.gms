*! title: Ideal Diode Example (Acary)
*! source: MCPLIB, public/acaryD
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of mcplib2/public/acaryD.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Vincent Acary (Grenoble): example (d) of the book by Acary and Brogliato (comments below).
* Unchanged apart from this header.
$title Ideal Diode Example (Acary)

$ontext
Example (d), pg 6, 7, 17 , Acary, Brogliato book.
Uses backward Euler discretization
$offtext

scalar R /10/, L /1/, pi, C;
pi = 4*arctan(1.0);
C = 1/sqr(2*pi);

scalar dt /1e-3/;
set t /0*5000/;

set i /1*2/; alias(i,j);
parameter xinit(i) / 1 -1, 2 1/;
parameter A(i,j), B(i);
A('1','1') = -dt/(R*C); A('1','2') = dt; 
A('2','1') = -dt/(L*C); A('2','2') = 0;
B('1') = 0; B('2') = dt/L;

variables x(i,t), lambda(t);
equations defx(i,t), w(t);

defx(i,t+1)..
  x(i,t+1) =e= x(i,t) + sum(j, A(i,j)*x(j,t+1)) + B(i)*lambda(t+1); 

w(t)..
  x('2',t) =g= 0;

model acary /defx.x, w.lambda/;

x.fx(i,'0') = xinit(i);
lambda.fx('0') = 0;
lambda.lo(t) = 0;
solve acary using mcp;

parameter lam(t);
lam(t) = lambda.l(t);
execute_unload "lam.gdx", lam;
