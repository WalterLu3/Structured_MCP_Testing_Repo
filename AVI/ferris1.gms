*! title: Four-variable affine MCP with a free and a fixed variable
*! source: MCPLIB, ferris1
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of ferris1.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Unchanged apart from this header.
variables x,y,z,d;
equations f,g,h,r;

f.. y + z =g= 0;
g.. -x - z =g= 0;
h.. d =e= 0;
r.. d =e= 0;

x.lo = 0;
y.lo = 0;
d.fx = 0;

x.l = 1; y.l = 2; z.l = 1;

model foo /f.x,g.y,h.z,r.d/;
solve foo using mcp;

