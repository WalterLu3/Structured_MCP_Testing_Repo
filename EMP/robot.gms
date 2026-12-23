*! title: Robot arm kinematics
*! source: CUTE problem ROBOT, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: MCP
*! tags: nonlinear-equations, multiple-solutions
* Testing repository version of robot.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem ROBOT: Robot arm kinematics. CUTE classification QOR2-MY-14-2.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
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

*   Source: an exercize for L. Watson course on LANCELOT in the Spring 1993.
*   B.Benhabib, R.G.Fenton and A.A.Goldberg,
*   "Analytical trajectory optimization of seven degrees of freedom redundant
*   robot",
*   Transactions of the Canadian Society for Mechanical Engineering,
*   vol.11(4), 1987, pp 197-200.

*   SIF input: Manish Sabu at Virginia Tech., Spring 1993.
*              Minor modifications by Ph. L. Toint, April 1993.

*   classification QOR2-MY-14-2

$Set N 7
$Set M 6
Set I / i1*i%N% / ;
Set Left(I) / i1*i%M% / ;

Parameter  XPOS    ;  XPOS     =  4.0      ;
Parameter  YPOS    ;  YPOS     =  4.0      ;
Parameter  HIGH    ;  HIGH     =  2.356194 ;
Parameter  DOWN    ;  DOWN     = -2.356194 ;
Parameter  THIN[i] ;  THIN[i]  =  0.0      ;

Variable TH[i] , THI[i] , f ;

Equation cons1 , cons2 , cons3(i) , Def_obj ;

   cons1.. sum{i$Left(i), cos(TH[i])} + 0.5 * cos(TH['i7']) - XPOS =e= 0 ;

   cons2.. sum{i$Left(i), sin(TH[i])} + 0.5 * sin(TH['i7']) - YPOS =e= 0 ;

cons3(i).. THI[i] =e= THIN[i];

Def_obj..  f =e= sum{i, sqr(TH[i]-THI[i]) };
* AMPL solutions
*TH.fx['i1'] = -4.59;
*TH.fx['i2'] =  6.06;
*TH.fx['i3'] =  0.808;
*TH.fx['i4'] =  0.808;
*TH.fx['i5'] =  0.808;
*TH.fx['i5'] =  0.808;
*TH.fx['i5'] =  0.713;


Model robot /all/ ;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve robot using nlp minimazing f ;
embeddedCode reshop:
opt: min f TH THI cons1 cons2 cons3 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve robot using emp;

display f.l ; display TH.l ; display THI.l ;
