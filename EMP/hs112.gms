*! title: Hock and Schittkowski problem 112
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs112
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs112.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 112 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 10
Set i/i1*i%N%/;
Alias(i,k);
Parameter c(i) / i1  -6.089 ,i2 -17.164 ,i3 -34.054 ,i4  -5.914 , i5 -24.721 ,
                 i6 -14.986 ,i7 -24.100 ,i8 -10.708 ,i9 -26.662 ,i10 -22.179 /;

Variable x(i) , obj ;
Equation  cons1 , cons2 , cons3 , Def_obj ;


cons1.. x['i1'] + 2*x['i2'] + 2*x['i3'] +   x['i6'] + x['i10'] =e= 2 ;
cons2.. x['i4'] + 2*x['i5'] +   x['i6'] +   x['i7']            =e= 1 ;
cons3.. x['i3'] +   x['i7'] +   x['i8'] + 2*x['i9'] + x['i10'] =e= 1 ;

Def_obj..  obj =e=sum{i,(x[i]*(c[i]+ log(x[i]/sum{k,(x[k])})))};

x.lo[i] = 1.0e-6 ;
x.l[i]  = 0.1    ;

Model hs112 /all/ ;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs112 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj x cons1 cons2 cons3 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs112 using emp;

obj.l = obj.l + 47.76109026;

display obj.l;
