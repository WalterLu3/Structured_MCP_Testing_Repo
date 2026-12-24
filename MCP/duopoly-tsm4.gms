*! title: Discounted duopoly with free v and w, sign-changed rows and w(i) in the x rows
*! source: MCPLIB, duopoly-tsm4
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of duopoly-tsm4.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Solver limits commented out.
sets I /1*7/;
alias (J,I);
scalar delta /.9/;

parameters pi(I,J);
table pi(I,J)
	1	2	3	4	5	6	7
2		2.5	5	5	5	5	5
3			4	8	8	8	8
4				4.5	9	9	9
5					4.	8	8
6						2.5	5 ;

variables v(I),w(I);
positive variables x(I,J);

equations f(I),g(I),h(I,J);

f(I).. sum(J,x(I,J)) - 1. =e= 0;
g(I).. w(i) - sum(J,pi(i,j)*x(i,j)) + delta *sum(J,v(J)*x(i,j))
          =e= 0;
h(I,J).. -v(I) - delta*w(i) - pi(J,I) =e= 0;

model duop /f.v,g.w,h.x /;

v.l(I) = -1;
w.l(I) = 1.;
x.l(I,J) = 1.;

* [testing repository: commented out, a solver limit]
* duop.iterlim = 40000;
solve duop using mcp;
