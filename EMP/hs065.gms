*! title: Hock and Schittkowski problem 65
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs065
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs065.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 65 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 3
Set I /i1*i%N%/;

Variable X(i) , Obj ;

Equation constr1 , Def_obj ;

constr1.. sqr(x['i1']) + sqr(x['i2']) + sqr(x['i3']) =l= 48;

Def_obj..  obj =e= sqr(x['i1'] - x['i2']     )    +
                   sqr(x['i1'] + x['i2'] - 10) /9 +
                   sqr(x['i3'] - 5           )     ;

x.lo['i1'] = -4.5;
x.lo['i2'] = -4.5;
x.lo['i3'] = -5  ;
x.up['i1'] =  4.5;
x.up['i2'] =  4.5;
x.up['i3'] =  5  ;

x.l['i1'] = -5;
x.l['i2'] =  5;
x.l['i3'] =  0;

*"optimal solution as starting point \n";
*x.l['i1'] = 3.650461821  ;
*x.l['i2'] = 3.65046168   ;
*x.l['i3'] = 4.6204170507 ;

Model hs065 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs065 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj X constr1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs065 using emp;

obj.l = obj.l - 0.9535288567;
display x.l;
display obj.l;
