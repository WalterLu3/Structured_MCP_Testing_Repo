* Testing repository version of ferralph1.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Michael Ferris and Danny Ralph (Cambridge).
* Unchanged apart from this header.
set i /1*2/;

alias (i,j);

parameter M(i,j);
M(i,j) = 1;

parameter q(i);
q('2') = -1;

positive variables x(i);

equation f(i);

f(i)..
  sum(j, M(i,j)*x(j)) + q(i) =e= 0;

model ralph /f.x/;

x.l(i) = 1;
solve ralph using mcp;



