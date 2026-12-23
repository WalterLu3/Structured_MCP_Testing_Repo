*! title: Hock and Schittkowski problem 110
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs110
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs110.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 110 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 10
Set i/i1*i%N%/;

Variable x(i) , obj ;

Equation Def_obj ;

Def_obj.. obj =e= sum{i,(sqr(log(x[i]-2)) + sqr(log(10-x[i]))) } -
                  exp(log(prod{i,x[i] })*0.2) ;

x.lo[i] = 2.001 ; x.up[i] = 9.999 ;
x.l[i] = 9;

Model hs110 /all/ ;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs110 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj x Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs110 using emp;

obj.l = obj.l + 45.77846971;

display obj.l;
