*! title: KKT system of a small semidefinite program with the matrix written as L'L
*! source: MCPLIB, sdp_mcp
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars, nonlinear-equations
* Testing repository version of sdp_mcp.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Unchanged apart from this header.
set i /1*4/;

alias(i,ii);
alias(i,j);

set k /1*2/;

variables x(k);
variables L(i,j);
variables obj;

parameter c(k)
/
    1 10,
    2 20
/;

parameter F(k,i,j)
/
    1.1.1 1,
    1.2.2 1,
    2.2.2 1,
    2.3.3 5,
    2.3.4 2,
    2.4.3 2,
    2.4.4 6
/;

parameter F0(i,j)
/
     1.1 1,
     2.2 2,
     3.3 3,
     4.4 4
/;

equations cost;
equations semidef(i,j);

cost.. obj =e= sum(k, 0.5*x(k)*x(k));

semidef(i,j)$(ord(j) <= ord(i)).. sum(k, F(k,i,j)*x(k)) - F0(i,j) =e= 
               sum(ii, L(ii,i)*L(ii,j));

x.l(k) = 1;
L.fx(i,j)$(ord(i) < ord(j)) = 0;
L.l(i,j) = 1;

model sdp /all/;

* solve sdp using nlp minimizing obj;


alias(k,a_k);
alias(i,a_i);
alias(j,a_j);


equations
    d_x(a_k),
    d_L(a_i,a_j);

variables
    m_semidef(i,j);


d_x(a_k) .. sum(k,0.5*(1$((sameas(a_k,k))))*x(k)+0.5*x(k)*(1
 $((sameas(a_k,k)))))-

 sum((i,j)$((ord(j) <= ord(i))),m_semidef(i,j)*sum(k,f(k,i,j
 )*(1$((sameas(a_k,k)))))) 

 =e= 0;

d_L(a_i,a_j) .. -

 sum((i,j)$((ord(j) <= ord(i))),m_semidef(i,j)*(-sum(ii,(1$
 ((sameas(a_i,ii) and sameas(a_j,i))))*l(ii,j)+l(ii,i)*(1$((sameas
 (a_i,ii) and sameas(a_j,j))))))) =e= 0;


model m_sdp /
    d_x.x,
    d_L.L,
    semidef.m_semidef
/;


solve m_sdp using mcp;


