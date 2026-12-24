*! title: Hock and Schittkowski problem 113
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs113
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs113.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 113 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 10
Set i/i1*i%N%/;

Variable x(i) , obj ;
Equation  c1 , c2 , c3 , c4 ,
          c5 , c6 , c7 , c8 , Def_obj ;

c1.. 105-4*x['i1']-5*x['i2'] +3*x['i7']-9*x['i8']     =g= 0 ;
c2..   -10*x['i1']+8*x['i2']+17*x['i7']-2*x['i8']     =g= 0 ;
c3..     8*x['i1']-2*x['i2'] -5*x['i9']+2*x['i10']+12 =g= 0 ;

c4.. -3*sqr(x['i1']-2)-4*sqr(x['i2']-3)-2*sqr(x['i3'])+7*x['i4']+120  =g= 0 ;
c5.. -5*sqr(x['i1'])-8*x['i2']-sqr(x['i3']-6)+2*x['i4']+40            =g= 0 ;
c6.. -0.5*sqr(x['i1']-8)-2*sqr(x['i2']-4)-3*sqr(x['i5'])+x['i6']+30   =g= 0 ;
c7.. -sqr(x['i1'])-2*sqr(x['i2']-2)+2*x['i1']*x['i2']-14*x['i5']+6*x['i6']  =g= 0 ;
c8.. 3*x['i1']-6*x['i2']-12*sqr(x['i9']-8)+7*x['i10']                 =g= 0 ;

Def_obj..  obj =e= sqr(x['i1'])       +
                   sqr(x['i2'])       +
                   x['i1']*x['i2']       -
                   14*x['i1']         -
                   16*x['i2']         +
                   sqr(x['i3']-10)    +
                   4*sqr(x['i4']-5)   +
                   sqr(x['i5']-3)     +
                   2*sqr(x['i6']-1)   +
                   5*sqr(x['i7'])     +
                   7*sqr(x['i8']-11)  +
                   2*sqr(x['i9']-10)  +
                   sqr(x['i10']-7)    +
                   45 ;

 x.l['i1']  =  2 ;
 x.l['i2']  =  3 ;
 x.l['i3']  =  5 ;
 x.l['i4']  =  5 ;
 x.l['i5']  =  1 ;
 x.l['i6']  =  2 ;
 x.l['i7']  =  7 ;
 x.l['i8']  =  3 ;
 x.l['i9']  =  6 ;
x.l['i10']  = 10 ;

Model hs113 /all/ ;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs113 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj x c1 c2 c3 c4 c5 c6 c7 c8 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs113 using emp;

obj.l = obj.l - 24.3062091;

display obj.l;
