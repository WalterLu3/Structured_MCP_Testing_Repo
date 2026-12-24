*! title: Two-variable nonlinear complementarity problem of Ferris and Ralph
*! source: MCPLIB, ferralph2
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of ferralph2.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Michael Ferris and Danny Ralph (Cambridge).
* Unchanged apart from this header.
set i /1*2/;

alias (i,j);

positive variables x(i);

equation f(i);

f(i)..
  (2*power(x(i),3)/3 + x(i)*x(i+1) + 0.5*x(i+1) + 5/12)$(ord(i) eq 1)
+ (sqr(x(i-1)) + sqr(x(i)) - 0.5)$(ord(i) eq 2)
=g= 0;

model ralph /f.x/;

x.l('1') = 0.001;
x.l('2') = 0.5;
solve ralph using mcp;

