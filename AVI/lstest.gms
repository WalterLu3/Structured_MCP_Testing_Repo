*! title: KKT system of a random weighted least-squares problem with equality constraints
*! source: MCPLIB, lstest
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of lstest.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Solver limits commented out.
set i /1*500/,
    j /1*100/,
    k /1*50/;

alias (jp,j);

option seed = 103;
parameter A(i,j), W(i), C(k,j), d(k), x0(j);

x0(j) = max(0,uniform(-10000,10000));
A(i,j) = uniform(-10,10)$(uniform(-1,1) gt 0);
C(k,j) = uniform(-10,10)$(uniform(-10,1) gt 0);
d(k) = sum(j,C(k,j)*x0(j));
W(i) = uniform(0,1000)$(uniform(-10,1) gt 0);

equations primal(k),dual(j);
variables x(j),u(k);
positive variables x;

primal(k)..
	sum(j,C(k,j)*x(j)) =e= d(k);

dual(j)..
	sum(i,A(i,j)*W(i)*sum(jp,A(i,jp)*(x(jp) - x0(jp))))
	- sum(k,C(k,j)*u(k)) =g= 0;

model qplcp /dual.x,primal.u/;

x.l(j) = x0(j);
* [testing repository: commented out, a solver limit]
* qplcp.iterlim = 2000;

solve qplcp using mcp;

