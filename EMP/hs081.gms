*! title: Hock and Schittkowski problem 81
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs081
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: multiple-solutions
* Testing repository version of hs081.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 81 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 5
Set I /i1*i%N%/;
Parameter l(i) /i1  -2.3 ,i2  -2.3 ,i3  -3.2 ,i4  -3.2 ,i5  -3.2 /;
Parameter u(i) /i1  2.3 ,i2  2.3 ,i3  3.2 ,i4  3.2 ,i5  3.2 /;

Variable x(i) , obj ;
Equation constr1 , constr2 , constr3 , Def_obj ;


constr1.. sum{i,sqr(x[i]) }                         =e= 10 ;
constr2.. x['i2']*x['i3'] - 5*x['i4']*x['i5']       =e=  0 ;
constr3.. power(x['i1'],3) + power(x['i2'],3)       =e= -1 ;
Def_obj.. obj =e= exp(prod{i,x[i]})     -
                  0.5*sqr(power(x['i1'],3) +
                          power(x['i2'],3) +1 )    ;
x.lo[i] = l(i);
x.up[i] = u(i);

x.l['i1'] = -2;
x.l['i2'] =  2;
x.l['i3'] =  2;
x.l['i4'] = -1;
x.l['i5'] = -1;

* "optimal solution as starting point ";
*x.l['i1'] = -1.717142;
*x.l['i2'] =  1.159571;
*x.l['i3'] =  1.827248;
*x.l['i4'] = -0.7636474;
*x.l['i5'] = -0.7636390;

Model hs081 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs081 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj x constr1 constr2 constr3 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs081 using emp;

obj.l = obj.l - 0.0539498478;
display x.l;
display obj.l;
