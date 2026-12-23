*! title: Hock and Schittkowski problem 104
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs104
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs104.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 104 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 8
Set i/i1*i%N%/;

Variable x(i) , obj  ;
Equation c1 , c2 , c3 , c4 , c5 , c6 , Def_obj ;

c1.. 1-.0588*x['i5']*x['i7']-0.1*x['i1']=g=0;
c2.. 1-.0588*x['i6']*x['i8']-.1*x['i1']-0.1*x['i2']=g=0;
c3.. 1 - 4*x['i3']/x['i5']-
          2/(exp(log(x['i3'])*(0.71))*x['i5'])-
          0.0588*x['i7']/exp(log(x['i3'])*(1.3)) =g= 0 ;
c4.. 1-4*x['i4']/x['i6']-
        2/(exp(log(x['i4'])*(0.71))*x['i6'])-
        0.0588*x['i8']/exp(log(x['i4'])*(1.3)) =g= 0 ;
c5.. 0.4*exp(log(x['i1'])*(0.67))*exp(log(x['i7'])*(-0.67))+
     0.4*exp(log(x['i2'])*(0.67))*exp(log(x['i8'])*(-0.67))+
                                         10-x['i1']-x['i2'] =g= 0.1;
c6.. 0.4*exp(log(x['i1'])*(0.67))*exp(log(x['i7'])*(-0.67))+
     0.4*exp(log(x['i2'])*(0.67))*exp(log(x['i8'])*(-0.67))+
                                         10-x['i1']-x['i2'] =l= 4.2;
Def_obj.. obj=e=  0.4*exp(log(x['i1'])*(0.67))*exp(log(x['i7'])*(-0.67))+
                  0.4*exp(log(x['i2'])*(0.67))*exp(log(x['i8'])*(-0.67))+
                  10-x['i1']-x['i2'];

x.lo[i] =  0.1 ;
x.up[i] = 10.1 ;
x.l['i1'] = 6.0 ;
x.l['i2'] = 3.0 ;
x.l['i3'] = 0.4 ;
x.l['i4'] = 0.2 ;
x.l['i5'] = 6.0 ;
x.l['i6'] = 6.0 ;
x.l['i7'] = 1.0 ;
x.l['i8'] = 0.5 ;

Model hs104 /all/ ;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs104 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj x c1 c2 c3 c4 c5 c6 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs104 using emp;
obj.l = obj.l - 3.9511634396;
display obj.l;
