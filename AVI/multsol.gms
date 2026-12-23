*! title: KKT system of a two-variable LP whose solutions form a segment
*! source: MCPLIB, multsol
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of multsol.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: MCPLIB hardmodels/multsol.gms.
* The KKT conditions of the LP min x + y s.t. x + y >= 1, x, y >= 0, whose solutions form a segment.
variable x,y,obj;
equation cost,cons;

cost.. obj =e= x + y;
cons.. x + y =g= 1;

model foo / all /;


* solve foo using lp minimizing obj;




equations
    d_x,
    d_y;

positive variables
    m_cons;


d_x .. 1

 -m_cons 

 =e= 0;

d_y .. 1

 -m_cons 

 =e= 0;


model m_foo /
    d_x.x,
    d_y.y,
    cons.m_cons
/;


solve m_foo using mcp;

