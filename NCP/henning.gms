*! title: Consumption Model with Spillover Effects
*! source: MCPLIB, henning
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of henning.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Solver limits commented out.
$title Consumption Model with Spillover Effects                                
option seed = 1003;
 
   set     j       goods           /g1*g5/
           i       household       /h1*h5/
    
   alias (i,r,k), (j,g);
   
   parameter       y(i,j)          Spillover impact parameter,
                         theta(i,j)      Budget share,
                         e(i,j)          Endowment ;
  
   e(i,j) = uniform(0,1);
   y(i,j) = uniform(0,1);
   theta(i,j) = uniform(0,1);
   theta(i,j) = theta(i,j) / sum(g, theta(i,g));
    
   positive
   variables
               c(i,j)          Consumption
               p(j)            Market prices
               pd(i,j)         Demand valuations
               m(i)            Representative agent
              mu(i,j)         Spillover effect
              musqr(i,j)      Squared mu
     
      equations marketc, cost, demand, income, musqrdef, mudef;
      
      marketc(j)..
     
             sum(i, e(i,j) - c(i,j)) =e= 0;
     
     cost(i,j)..
     
              p(j) =g= mu(i,j) * pd(i,j);
     
     demand(i,j)..
    
              (mu(i,j) * c(i,j) + 1 - mu(i,j) ) * pd(i,j) =e= theta(i,j) *
      m(i);
     
     income(i)..
       
              m(i) =e= sum(j, p(j) * e(i,j) + pd(i,j) * (1 - mu(i,j)));
     
      musqrdef(i,j)..
     
             musqr(i,j) * sqr(sum(k$(not sameas(i,k)),  c(k,j)) )
                     =e= sqr( y(i,j) * sum(k$(not sameas(i,k)),  c(k,j))
                                - sum(k$(not sameas(i,k)),  y(k,j) * c(k,j)) );
    
    mudef(i,j)..
     
           sqr(mu(i,j)) =e= musqr(i,j);
    
model spillmcp / marketc.p, cost.c, demand.pd,
                    income.m, musqrdef.musqr, mudef.mu /;
  
*       The starting point is important:

c.l(i,j) = 1;
p.l(j) = 1;
pd.l(i,j) = 1;
m.l(i) = 1;
mu.l(i,j) = 1;
musqr.l(i,j) = 1;

m.fx("h1") = 10; 
* [testing repository: commented out, a solver limit]
* spillmcp.iterlim = 10000;
solve spillmcp using mcp;
