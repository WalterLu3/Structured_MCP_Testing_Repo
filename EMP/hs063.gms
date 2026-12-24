*! title: Hock and Schittkowski problem 63
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs063
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs063.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 63 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 3
Set I /i1*i%N%/;

Positive Variable X(i) ;
Variable Obj ;

Equation constr1, constr2 , Def_obj ;

constr1.. 8*x['i1'] + 14*x['i2'] + 7*x['i3'] =e= 56;

constr2.. sqr(x['i1']) +  sqr(x['i2']) + sqr(x['i3']) =e= 25;

Def_obj..  obj =e= 1000 - sqr(x['i1']) - 2*sqr(x['i2']) - sqr(x['i3']) -
                                   x['i1']*x['i2'] - x['i1']*x['i3']   ;

x.l['i1'] = 2.0;
x.l['i2'] = 2.0;
x.l['i3'] = 2.0;

* optimal solution
* x.fx['i1'] = 3.512118414;
* x.fx['i2'] = 0.2169881741;
* x.fx['i3'] = 3.552174034;

Model hs063 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs063 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj X constr1 constr2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs063 using emp;

obj.l = obj.l - 961.7151721;
display x.l;
display obj.l;
