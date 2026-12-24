*! title: Hock and Schittkowski problem 78
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs078
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: nonlinear-equations
* Testing repository version of hs078.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 78 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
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

constr1.. sum {i, sqr(x[i])}                  =e= 10 ;
constr2.. x['i2']*x['i3'] - 5*x['i4']*x['i5'] =e=  0 ;
constr3.. power(x['i1'],3) + power(x['i2'],3) =e= -1 ;
Def_obj..  obj=e= prod{i, x[i] };

x.l['i1'] = -2;
x.l['i2'] = 1.5;
x.l['i3'] = 2;
x.l['i4'] = -1;
x.l['i5'] = -1;

* "optimal solution as starting point ";
*x.l['i1'] = -1.717142;
*x.l['i2'] =  1.595708;
*x.l['i3'] =  1.827248;
*x.l['i4'] = -0.7636429;
*x.l['i5'] = -0.7636435;

Model hs078 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs078 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj x constr1 constr2 constr3 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs078 using emp;

obj.l = obj.l + 2.91970041;
display x.l;
display obj.l;
