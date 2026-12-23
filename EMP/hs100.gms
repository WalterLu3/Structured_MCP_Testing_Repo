*! title: Hock and Schittkowski problem 100
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs100
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs100.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 100 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 7
Set i/i1*i%N%/;

Variable x(i) , obj  ;
Equation c1 , c2 , c3 , c4 , Def_obj ;

c1..  2*sqr(x['i1']) + 3*power(x['i2'],4) + x['i3'] + 4*sqr(x['i4']) + 5*x['i5'] =l= 127;
c2..      7*x['i1'] +        3*x['i2']    + 10*sqr(x['i3']) + x['i4'] - x['i5'] =l=282;
c3..     23*x['i1'] +      sqr(x['i2'])   + 6*sqr(x['i6']) - 8*x['i7'] =l= 196;
c4.. -4*sqr(x['i1']) -     sqr(x['i2'])   + 3*x['i1']*x['i2'] -2*sqr(x['i3']) -5*x['i6']+11*x['i7'] =g= 0;

Def_obj.. obj =e=   sqr(x['i1']-10)    + 5*sqr(x['i2']-12) +
                    sqr(sqr(x['i3']))  + 3*sqr(x['i4']-11) +
                  10* power(x['i5'],6) + 7*sqr(x['i6']) +
                      power(x['i7'],4) - 4*x['i6']*x['i7'] - 10*x['i6'] - 8*x['i7'];

x.l['i1'] = 1;
x.l['i2'] = 2;
x.l['i3'] = 0;
x.l['i4'] = 4;
x.l['i5'] = 0;
x.l['i6'] = 1;
x.l['i7'] = 1;

* "optimal solution as starting point ";
*x.l['i1'] = 2.330499;
*x.l['i2'] = 1.951372;
*x.l['i3'] = -0.4775414;
*x.l['i4'] = 4.365726;
*x.l['i5'] = -0.6244870;
*x.l['i6'] = 1.038131;
*x.l['i7'] = 1.594227;

Model hs100 /all/ ;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs100 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj x c1 c2 c3 c4 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs100 using emp;
obj.l = obj.l - 680.6300573;
display obj.l;
