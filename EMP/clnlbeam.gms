*! title: Nonlinear beam via optimal control (Maurer and Mittelmann)
*! source: CUTE problem CLNLBEAM, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: MCP
*! tags: fixed-vars, multiple-solutions, scalable
* Testing repository version of clnlbeam.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem CLNLBEAM: Nonlinear beam via optimal control (Maurer and Mittelmann). CUTE
*   classification OOR2-MN-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Option --dimension (default 500, CUTE's size; at least 2): N, the number of intervals.
* The original solves twice; the second solve repeats the first from its solution and is commented
*   out.
* Cute AMPL model  (translation to GAMS)
*
* AMPL Model by Hande Y. Benson
*
* Copyright (C) 2001 Princeton University
* All Rights Reserved
*
* Permission to use, copy, modify, and distribute this software and
* its documentation for any purpose and without fee is hereby
* granted, provided that the above copyright notice appear in all
* copies and that the copyright notice and this
* permission notice appear in all supporting documentation.

*   Source:
*   H. Maurer and H.D. Mittelman,
*   "The non-linear beam via optimal control with bound state variables",
*   Optimal Control Applications and Methods 12, pp. 19-31, 1991.

*   SIF input: Ph. Toint, Nov 1993.

*   classification  OOR2-MN-V-V

* [testing repository: the size is the option --dimension, default CUTE's; the sizes that depend on it are computed from it]
$if not set dimension $set dimension 500
$ifE %dimension%<2 $abort 'dimension must be at least 2'
$set N %dimension%
$eval M %dimension%-1

Set i /i0*i%N%/;
Set left(i) /i0*i%M%/;
parameter alpha;  alpha = 350.0  ;
parameter     h;      h = 1/%n%  ;


Variable      x[i],t[i],u[i], f    ;

Equation  Eq_1[i], Eq_2[i], Def_obj ;


Def_obj..  f =e= sum{i$left(i),(0.5*h*(sqr(u[i+1])+sqr(u[i]))+
                                0.5*alpha*h*(cos(t[i+1])+cos(t[i]))) };
Eq_1[i]$left(i).. x[i+1]-x[i]-0.5*h*(sin(t[i+1])+     sin(t[i])) =e= 0;
Eq_2[i]$left(i).. t[i+1]-t[i]-0.5*h* u[i+1]     - 0.5*h*u[i]     =e= 0;

t.lo[i] = -1.0 ;
x.lo[i] = -0.05;
t.up[i] =  1.0 ;
x.up[i] =  0.05;
t.l[i]  = 0.05*cos((ord(i)-1)*h);
x.l[i]  = 0.05*cos((ord(i)-1)*h);

x.fx['i0']   = 0.0;
x.fx['i%n%'] = 0.0;
t.fx['i0']   = 0.0;
t.fx['i%n%'] = 0.0;

Model clnbeam /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve clnbeam using nlp minimize f;
embeddedCode reshop:
opt: min f x t u Eq_1 Eq_2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve clnbeam using emp;
* [testing repository: commented out, a second identical solve, which restarts from the first solve's solution]
* Solve clnbeam using nlp minimize f;

display x.l;
display f.l;
