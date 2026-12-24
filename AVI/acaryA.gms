*! title: Ideal Diode Example (Acary)
*! source: MCPLIB, public/acaryA
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/public/acaryA.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Vincent Acary (Grenoble): example (a) of the book by Acary and Brogliato (comments below).
* Unchanged apart from this header.
$title Ideal Diode Example (Acary)

$ontext
Example (a), pg 6, 7, 10 , Acary, Brogliato book.
Uses explicit Euler discretization
$offtext

scalar R /10/, L /1/, pi, C;
pi = 4*arctan(1.0);
C = 1/sqr(2*pi);

scalar dt /5e-3/;
set t /0*1000/;

set i /1*2/; alias(i,j);
parameter xinit(i) / 1 1, 2 -1/;
parameter A(i,j), B(i);
A('1','1') = -dt/(R*C); A('1','2') = dt; 
A('2','1') = -dt/(L*C); A('2','2') = 0; 
B('1') = -dt/R; B('2') = -dt/L;

variables x(i,t), lambda(t);
equations defx(i,t), w(t);

$ontext
* Forward Euler
defx(i,t+1)..
  x(i,t+1) =e= x(i,t) + sum(j, A(i,j)*x(j,t)) + B(i)*lambda(t); 
$offtext

* $ontext
* Backwards Euler
defx(i,t+1)..
  x(i,t+1) =e= x(i,t) + sum(j, A(i,j)*x(j,t+1)) + B(i)*lambda(t+1); 
* $offtext

$ontext
* Trapezoid Rule
defx(i,t+1)..
  x(i,t+1) =e= x(i,t) 
    + sum(j, A(i,j)*(x(j,t+1) + x(j,t))/2) + B(i)*(lambda(t+1) + lambda(t))/2; 
$offtext

w(t)..
  lambda(t)/R + x('1',t)/(R*C) - x('2',t) =g= 0;

model acary /defx.x, w.lambda/;

x.fx(i,'0') = xinit(i);
lambda.fx('0') = 0;
lambda.lo(t) = 0;
acary.holdfixed = 1;
solve acary using mcp;

$exit

variables k1(i,t);
equations defk1(i,t);

* $ontext
* Runge-Kutta (2)
defk1(i,t)..
  k1(i,t) =e= sum(j, A(i,j)*x(j,t)) + B(i)*lambda(t); 

defx(i,t+1)..
  x(i,t+1) =e= x(i,t) + k1(i,t)/2
    + (sum(j, A(i,j)*(x(j,t) + k1(j,t))) 
       + B(i)*lambda(t+1))/2; 
* $offtext

model acaryRK2 /defx.x, w.lambda, defk1.k1/;
solve acaryRK2 using mcp;

* Not clear to me how to implement RK4 method
