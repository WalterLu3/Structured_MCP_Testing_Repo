*! title: Convex QP
*! source: CUTE problem CVXQP2, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: AVI
*! tags: scalable
* Testing repository version of cvxqp2.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem CVXQP2: Convex QP. CUTE classification QLR2-AN-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Option --dimension (default 1000, CUTE's size; at least 4): N, the number of variables (M = N/4
*   constraints).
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

*   classification QLR2-AN-V-V

* [testing repository: the size is the option --dimension, default CUTE's; the sizes that depend on it are computed from it]
$if not set dimension $set dimension 1000
$ifE %dimension%<4 $abort 'dimension must be at least 4'
$set N %dimension%
$eval M floor(%dimension%/4)

Set i /i1*i%N%/;
Alias (i,j);
Set connect2(i,j);
    connect2(i,j)=yes$(ord(j)=(mod{(ord(i)*2-1),%N%}+1));
Set connect3(i,j);
    connect3(i,j)=yes$(ord(j)=(mod{(ord(i)*3-1),%N%}+1));
Set connect4(i,j);
    connect4(i,j)=yes$(ord(j)=(mod{(ord(i)*4-1),%N%}+1));
Set connect5(i,j);
    connect5(i,j)=yes$(ord(j)=(mod{(ord(i)*5-1),%N%}+1));
Parameter a[i];

Set Left(i) /i1*i%M%/;

Positive Variable x[i] ;
Variable f;
Equation Eq_1[i], Def_obj;




Eq_1[i]$left(i)..
             x[i]+ {2*sum(j$connect4(i,j),x[j])}+
                   {3*sum(j$connect5(i,j),x[j])}-6=e=0;

Def_obj..
f=e=sum{i,(sqr(x[i] +sum{j$connect2(i,j),x[j]}+
                     sum{j$connect3(i,j),x[j]})*
           ord(i)/2)}/1000000;
x.lo[i] =  0.1;
x.up[i] = 10.0;
x.l[i]  =  0.5;

Model cvxqp2 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve cvxqp2 using nlp minimize f;
embeddedCode reshop:
opt: min f x Eq_1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve cvxqp2 using emp;

a[i]=  x.l[i]+ {2*sum(j$connect4(i,j),x.l[j])}+
               {3*sum(j$connect5(i,j),x.l[j])};

f.l=1000000*f.l;
display x.l;
display connect2;
display f.l;
display a;
