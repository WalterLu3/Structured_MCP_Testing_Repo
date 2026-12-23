*! title: Hock and Schittkowski problem 77
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs077
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: nonlinear-equations
* Testing repository version of hs077.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 77 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 5
Set I /i1*i%N%/;

Variable x(i) , obj ;
Equation constr1 , constr2 , Def_obj ;

constr1.. sqr(x['i1'])*x['i4'] + sin(x['i4']-x['i5']) =e= 2*sqrt(2);
constr2.. x['i2'] + power(x['i3'],4)*sqr(x['i4']) =e= 8 + sqrt(2);
Def_obj.. obj=e=sqr(x['i1']-1) + sqr(x['i1'] - x['i2']) +
                sqr(x['i3']-1) + power((x['i4']-1),4) + power((x['i5']- 1),6) ;

x.l['i1'] = 2;
x.l['i2'] = 2;
x.l['i3'] = 2;
x.l['i4'] = 2;
x.l['i5'] = 2;

*"optimal solution as starting point ";
*x.l['i1'] = 1.166172;
*x.l['i2'] = 1.182111;
*x.l['i3'] = 1.380257;
*x.l['i4'] = 1.506036;
*x.l['i5'] = 0.6109203;

Model hs077 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs077 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj x constr1 constr2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs077 using emp;

obj.l = obj.l - 0.24150513;
display x.l;
display obj.l;
