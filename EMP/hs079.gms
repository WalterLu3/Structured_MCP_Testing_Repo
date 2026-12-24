*! title: Hock and Schittkowski problem 79
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs079
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: nonlinear-equations
* Testing repository version of hs079.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 79 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 5
Set I /i1*i%N%/;

Variable x(i) , obj ;
Equation constr1 , constr2 , constr3 , Def_obj ;

constr1.. x['i1'] + sqr(x['i2']) + power(x['i3'],3) =e= 2 + 3*sqrt(2);
constr2.. x['i2'] - sqr(x['i3']) + x['i4']  =e= -2 + 2*sqrt(2);
constr3.. x['i1']*x['i5'] =e= 2;
Def_obj.. obj=e= sqr(x['i1']-1) +sqr(x['i1']-x['i2']) +sqr(x['i2']-x['i3']) +
                     power((x['i3']-x['i4']),4) + power((x['i4']-x['i5']),4) ;


x.l['i1'] = 2;
x.l['i2'] = 2;
x.l['i3'] = 2;
x.l['i4'] = 2;
x.l['i5'] = 2;

*"optimal solution as starting point ";
*x.l['i1'] = 1.191127;
*x.l['i2'] = 1.362603;
*x.l['i3'] = 1.472818;
*x.l['i4'] = 1.635017;
*x.l['i5'] = 1.679081;

Model hs079 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs079 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj x constr1 constr2 constr3 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs079 using emp;

obj.l = obj.l - 0.0787768209;
display x.l;
display obj.l;
