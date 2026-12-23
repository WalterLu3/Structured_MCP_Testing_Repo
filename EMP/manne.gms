*! title: Manne's macroeconomic growth model
*! source: CUTE problem MANNE, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: MCP
*! tags: fixed-vars, multiple-solutions, scalable
* Testing repository version of manne.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem MANNE: Manne's macroeconomic growth model. CUTE classification OOR2-MN-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Option --dimension (default 365, CUTE's size; at least 3): T, the number of periods.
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
*   B. Murtagh and M. Saunders,
*   Mathematical Programming Studies 16, pp. 84-117,
*   (example 5.12).

*   SIF input: N. Gould and Ph. Toint, March 1990.

*   classification OOR2-MN-V-V

* [testing repository: the size is the option --dimension, default CUTE's; the sizes that depend on it are computed from it]
$if not set dimension $set dimension 365
$ifE %dimension%<3 $abort 'dimension must be at least 3'
$set t %dimension%
$eval t1 %dimension%-1

Set I  / i1*i%t% / ;
Set Left(i) / i1*i%t1% / ;
Set Right(i) / i2*i%t% / ;
Set Inside(i)/i2*i%t1% / ;


Parameter   grow ;  grow = 0.03 ;
Parameter   beta ;  beta = 0.95 ;
Parameter    xk0 ;   xk0 = 3.0  ;
Parameter    xc0 ;   xc0 = 0.95 ;
Parameter    xi0 ;   xi0 = 0.05 ;
Parameter      b ;     b = 0.25 ;
Parameter  bprob ; bprob = 1.0  ;

Parameter     a  ;    a  = (xc0 + xi0)/exp(log(xk0)*b);
Parameter  gfac  ; gfac  = exp(log(1+grow) * (1-b)) ;

Parameter at[i] ; at['i1']              =  a      * gfac ;
              loop(i$Right(i), at[i]    =  at[i-1]* gfac );

Parameter bt[i] ;                bt['i1']    =          beta           ;
              loop(i$Inside(i),  bt[i]       =  bt[i-1]*beta  ) ;
                  bt['i%t%']  =  bt['i%t1%']*beta/(1-beta)  ;

Variable c[i] , ii[i] , kk[i] , f ;

Equation cons1(i) , cons2(i) , cons3 , Def_obj ;

cons1(i)..          at[i]*exp(log(kk[i])*b)- c[i] - ii[i]       =g= 0 ;
cons2(i)$Left(i)..  kk[i+1] - kk[i]               - ii[i]       =l= 0 ;
cons3..             grow*kk['i%t%']               - ii['i%t%']  =l= 0 ;
Def_obj..           f =e= sum{i, bt[i]*log(c[i]) } ;

 c.lo[i]   = 0.95 ;
ii.lo[i]   = 0.05 ; ii.up[i] = 0.05*power((1.04),ord(i));
kk.lo[i]   = 3.05 ;
  c.l[i]   = 0.95 ;
 ii.l[i]   = 0.05 ;

kk.l[i] =  (3+(ord(i)-1)/10);
kk.fx['i1'] = 3.05 ;



Model manne /all/ ;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve manne  using nlp minimazing f ;
embeddedCode reshop:
opt: min f c ii kk cons1 cons2 cons3 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve manne using emp;

Display c.l ;
Display ii.l ;
Display kk.l ;
Display f.l ;
