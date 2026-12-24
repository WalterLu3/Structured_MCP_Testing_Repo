*! title: Hanging chain (catenary)
*! source: CUTE problem CATENA, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: MCP
*! tags: fixed-vars, nonlinear-equations, multiple-solutions
* Testing repository version of catena.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem CATENA: Hanging chain (catenary). CUTE classification LQR2-AY-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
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
*   K. Veselic,
*   "De forma catenarum in campo gravitatis pendentium",
*   Klasicna Gimnazija u Zagrebu, Zagreb, 1987.

*   SIF input: Ph. L. Toint, May 1993.
*              correction by F. Ruediger, Mar 1997.

*   classification LQR2-AY-V-V

$Set N 11
$Set M 10
Set i /i0*i%N%/;
Set inside(i) /i1*i%M%/;
Set left(i) /i1*i%N%/;


parameter  gamma;  gamma=   9.81;
parameter  tmass;  tmass= 500.0 ;
parameter     bl;    bl =   1.0 ;
parameter  fract; fract =   0.6 ;

parameter length; length= bl*(%N%)*fract;
parameter   mass;   mass= tmass/(%N%)   ;
parameter     mg;     mg= mass*gamma    ;

variable x[i],y[i],z[i],f;

Equation Eq_1[i], Def_obj ;
Eq_1[i]$left(i).. sqr(x[i]-x[i-1])+sqr(y[i]-y[i-1])+sqr(z[i]-z[i-1])=e=sqr(bl);

Def_obj.. f=e=mg*y['i0']/2+sum{i$inside(i),(mg*y[i])}+mg*y['i%N%']/2    ;

x.l[i]=   (ord(i)-1)*length/(%N%);
y.l[i]=  -(ord(i)-1)*length/(%N%);
z.l[i]=                       0.0;

x.fx['i0']   = 0     ;
x.fx['i%N%'] = length;
y.fx['i0']   = 0     ;
z.fx['i0']   = 0     ;

Model catena /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve catena using nlp minimize f;
embeddedCode reshop:
opt: min f x y z Eq_1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve catena using emp;

display x.l;
display y.l;
display z.l;
display f.l;
