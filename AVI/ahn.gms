* Testing repository version of ahn.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The fixed size $setglobal n 480 is now the option --dimension.
* Option --dimension (default 480): number of variables
$if not set dimension $set dimension 480
set i /1*%dimension%/;

alias (i,j);

parameter M(i,j);
M(i,i) = 4;
M(i,i+1) = -2;
M(i,i-1) = 1;

parameter q(i);
q(i) = -1;

positive variable x(i);
x.up(i) = 1;

equation f(i);

f(i)..
  sum(j, M(i,j)*x(j)) + q(i) =e= 0;

model ahn /f.x/;

x.l(i) = 0.5;
solve ahn using mcp;


