*! title: Hock and Schittkowski problem 61
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs061
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: nonlinear-equations, multiple-solutions
* Testing repository version of hs061.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 61 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 3
Set I /i1*i%N%/;

Variable x(i) ,  obj ;
Equation constr1 , constr2 , Def_obj ;

Def_obj..
obj=e=  4*sqr(x['i1']) +  2*sqr(x['i2']) +  2*sqr(x['i3']) -
           33*x['i1']  + 16*    x['i2']  - 24*    x['i3']  ;

constr1.. 3*x['i1'] - 2*sqr(x['i2']) =e=  7 ;
constr2.. 4*x['i1'] -   sqr(x['i3']) =e= 11 ;

x.l['i1'] = 0;
x.l['i2'] = 0;
x.l['i3'] = 0;

*Solutions
* x[1] := 5.326770157;
* x[2] := -2.118998639;
* x[3] := 3.210464239;

Model hs61 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs61 using nlp minimazing obj;
embeddedCode reshop:
opt: min obj x constr1 constr2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs61 using emp;

display x.l;

obj.l = obj.l + 143.6461422;

display obj.l ;
