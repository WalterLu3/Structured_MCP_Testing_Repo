* Testing repository version of fixed.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Unchanged apart from this header.
$title holdfixed example with zero row and col
variables x,y;
equations f,g;

f.. x =e= 0;
g.. y =e= 0;

x.fx = 0;

model foo /f.y,g.x/;
$ontext
* the above line can be replaced by the following 2 lines
* obviously we get a different match here, gams drops f and x
model foo /f,g/;
foo.holdfixed = 1;
$offtext
solve foo using mcp;
