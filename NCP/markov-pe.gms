*! title: Markov Perfect Equilibrium (Facchinei/Pang pg. 35)
*! source: MCPLIB, public/markov-pe
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: scalable
* Testing repository version of mcplib2/public/markov-pe.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Facchinei and Pang, p. 35 (the title).
* The option d (discount factor, default 0.1) of the MCPLIB file is kept.
* The size option N is renamed --dimension, the repository's name for a size.
* Solver limits, solver selections and option files commented out.
* Option --dimension (default 40): number of states
$if not set dimension $set dimension 40
$title Markov Perfect Equilibrium (Facchinei/Pang pg. 35)
$if not set d $set d 0.1
set i /1*%dimension%/;
alias(i,j);

parameters prof(i,j) 'payoff';
option seed = 101;
prof(i,j) = uniform(1,3);
scalar delta 'discount factor' /%d%/;

positive variables x(i,j);
positive variables v(i), w(i);
equations d_x(i,j), d_v(i), d_w(i);

d_x(i,j)..
  v(i) - delta*w(j) - prof(j,i) =g= 0;
d_v(i)..
  1 - sum(j, x(i,j)) =g= 0;
d_w(i)..
  w(i) - sum(j, prof(i,j)*x(i,j)) - delta*sum(j, v(j)*x(i,j)) =g= 0;

model comp /d_x.x,d_v.v,d_w.w/;
v.l(i) = 1;
x.l(i,j) = 1/%dimension%;
w.l(i) = 1;
* w.l(i) = sum(j, prof(i,j)*x.l(i,j)) + delta*sum(j, v.l(j)*x.l(i,j)) ;

* [testing repository: commented out, a solver limit]
* comp.iterlim = 1e5;
solve comp using mcp;
