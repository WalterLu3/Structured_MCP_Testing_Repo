*! title: Hock and Schittkowski problem 71
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs071
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs071.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 71 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 4
Set I /i1*i%N%/;

Variable X(i) , Obj ;
Equation constr1, constr2, Def_obj ;

constr1.. prod{i, x[i] } =g= 25;
constr2.. sum{i, sqr(x[i]) } =e= 40;
Def_obj.. obj =e= x['i1']*x['i4']*(x['i1'] + x['i2'] + x['i3']) + x['i3'] ;

x.lo[i] = 1;
x.up[i] = 5;
x.l['i1'] = 1;
x.l['i2'] = 5;
x.l['i3'] = 5;
x.l['i4'] = 1;

*"optimal solution as starting point \n";
*x.l['i1'] = 1         ;
*x.l['i2'] = 4.742994  ;
*x.l['i3'] = 3.8211503 ;
*x.l['i4'] = 1.3794082 ;

Model hs071 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs071 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj X constr1 constr2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs071 using emp;

obj.l = obj.l - 17.0140173;
display x.l;
display obj.l;
