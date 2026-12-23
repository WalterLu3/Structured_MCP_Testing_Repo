*! title: Ideal Diode Example (Acary)
*! source: MCPLIB, public/acaryB
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of mcplib2/public/acaryB.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Vincent Acary (Grenoble): example (b) of the book by Acary and Brogliato (comments below).
* Unchanged apart from this header.
$title Ideal Diode Example (Acary)

$ontext
Example (b), pg 6,7, 11 , Acary, Brogliato book.
Uses explicit Euler discretization
$offtext

scalar R /10/, L /1/, pi, C;
pi = 4*arctan(1.0);
display pi;
C = 1/sqr(2*pi);

scalar dt /5e-3/;
set t /0*1000/;

set i /1*2/; alias(i,j);
parameter xinit(i) / 1 1, 2 1/;
parameter A(i,j), B(i);
A('1','1') = 0; A('1','2') = -dt; 
A('2','1') = dt/(L*C); A('2','2') = 0; 
B('1') = dt; B('2') = 0;

variables x(i,t), lambda(t);
equations defx(i,t), w(t);

defx(i,t)..
  x(i,t) =e= x(i,t-1) + sum(j, A(i,j)*x(j,t-1)) + B(i)*lambda(t-1); 

w(t)..
  lambda(t)*R + x('1',t)/C =g= 0;

model acary /defx.x, w.lambda/;

x.fx(i,'0') = xinit(i);
lambda.fx('0') = 0;
lambda.lo(t) = 0;
solve acary using mcp;

parameter lam(t);
lam(t) = lambda.l(t);
execute_unload "lam.gdx", lam;

