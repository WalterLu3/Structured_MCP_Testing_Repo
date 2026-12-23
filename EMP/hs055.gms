*! title: Hock and Schittkowski problem 55
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs055
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs055.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 55 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 6
Set I /i1*i%N%/;

Parameter u(i) ; u(i) = 1000000;  u('i1') = 0.6; u('i4') = 1;

Positive Variable x(i)  ;

Variable  obj ;

Equation constr1,constr2,constr3,constr4,constr5,constr6,Def_obj ;


constr1.. x['i1'] + 2*x['i2'] + 5*x['i5'] =e= 6;
constr2.. x['i1'] +   x['i2'] +   x['i3'] =e= 3;
constr3.. x['i4'] +   x['i5'] +   x['i6'] =e= 2;
constr4.. x['i1'] +   x['i4'] =e= 1;
constr5.. x['i2'] +   x['i5'] =e= 2;
constr6.. x['i3'] +   x['i6'] =e= 2;

Def_obj..  obj =e= x['i1'] + 2*x['i2'] + 4*x['i5'] + exp(x['i1']*x['i4']);

x.up[i] = u(i);

x.l['i1'] = 1 ;
x.l['i2'] = 2 ;
x.l['i3'] = 0 ;
x.l['i4'] = 1 ;
x.l['i5'] = 0 ;
x.l['i6'] = 2 ;




Model hs55 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs55 using nlp minimazing obj;
embeddedCode reshop:
opt: min obj x constr1 constr2 constr3 constr4 constr5 constr6 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs55 using emp;

display x.l;

obj.l = obj.l - 19/3;

display obj.l ;
