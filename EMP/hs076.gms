*! title: Hock and Schittkowski problem 76
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs076
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: LCP
* Testing repository version of hs076.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 76 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 4
Set I /i1*i%N%/;

Positive Variable x(i) ;
         Variable  obj ;
Equation constr1 , constr2 , constr3 , Def_obj ;

constr1..   x['i1'] + 2*x['i2'] +   x['i3'] + x['i4']  =l= 5 ;
constr2.. 3*x['i1'] +   x['i2'] + 2*x['i3'] - x['i4']  =l= 4 ;
constr3..   x['i2'] + 4*x['i3'] =g= 1.5;
Def_obj.. obj=e= sqr(x['i1'])+0.5*sqr(x['i2'])+sqr(x['i3'])+0.5*sqr(x['i4']) -
                     x['i1']*x['i3'] + x['i3']*x['i4'] -
                     x['i1'] - 3*x['i2'] + x['i3'] - x['i4'];
x.l['i1'] = 0.5;
x.l['i2'] = 0.5;
x.l['i3'] = 0.5;
x.l['i4'] = 0.5;

*"optimal solution as starting point \n";
*x.l['i1'] = 0.2727273;
*x.l['i2'] = 2.090909;
*x.l['i3'] =  -0.26e-10;
*x.l['i4'] = 0.5454545;

Model hs076 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs076 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj x constr1 constr2 constr3 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs076 using emp;

obj.l = obj.l + 4.681818181;
display x.l;
display obj.l;
