*! title: Generator of mixed LCPs with a known solution and random data
*! source: MCPLIB, afsgcp/afsgcp
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of afsgcp/afsgcp.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* A generator of mixed LCPs with a known solution xstar (random data, seed 101). MCPLIB
* selected
* its variants with GAMS's user1 to user5 parameters; they are now options --user1 to --user5
* (default none: the general case).
* Option --user1 (default none): eq: the second formulation (rows DefPxd with x, Mxc with Pxd)
* Option --user2 (default none): sym: the M part symmetric (umr = uml)
* Option --user3 (default none): psd: 20% of M's diagonal set to 0; ind: random signs (indefinite)
* Option --user4 (default none): sym: the P part symmetric (upr = upl)
* Option --user5 (default none): psd or ind: as user3, for P
$if not set user1 $set user1 none
$if not set user2 $set user2 none
$if not set user3 $set user3 none
$if not set user4 $set user4 none
$if not set user5 $set user5 none
set i /1*500/;

option seed=101;

parameter alpha(i), y(i), z(i), xstar(i);
parameter dm(i), uml(i), umr(i);
parameter nummr, numml;
parameter dp(i), upl(i), upr(i);
parameter numpr, numpl;

alpha(i) = uniform(0,1);
y(i) = uniform(1,10)$(alpha(i)<0.5);
z(i) = uniform(1,10)$(not alpha(i)<0.5);
xstar(i)=uniform(-10,10);
dm(i) = uniform(1,10);
uml(i) = uniform(-1,1);
umr(i) = uniform(-1,1);
numml = sum(i,sqr(uml(i)));

dp(i) = uniform(1,10);
upl(i) = uniform(-1,1);
upr(i) = uniform(-1,1);
numpl = sum(i,sqr(upl(i)));

$if not %user2% == 'sym' $goto notsymM
umr(i) = uml(i);
$label notsymM

$if not %user3% == 'psd' $goto notpsdM
dm(i)$(uniform(0,1)<0.2) = 0;
$label notpsdM

$if not %user3% == 'ind' $goto notindM
dm(i)$(uniform(-1,1)<0) = -dm(i);
$label notindM

$if not %user4% == 'sym' $goto notsymP
upr(i) = upl(i);
$label notsymP

$if not %user5% == 'psd' $goto notpsdP
dp(i)$(uniform(0,1)<0.2) = 0;
$label notpsdP

$if not %user5% == 'ind' $goto notindP
dp(i)$(uniform(-1,1)<0) = -dp(i);
$label notindP

* $if %degen% == '' $goto notdeg
* alpha(i) = uniform(0,1);
* y(i)$(alpha(i) < %degen%) = 0;
* z(i)$(alpha(i) < %degen%) = 0;
* $label notdeg

nummr = sum(i,sqr(umr(i)));
numpr = sum(i,sqr(upr(i)));

variable x(i);
variable umrx, umlDmQmrx, DmQmrx(i);
variable uprx, uplDpQprx, DpQprx(i);
positive variable Pxd(i);

equations
Defumr,
DefumlD,
DefDm(i),
Defupr,
DefuplD,
DefDp(i),
Mxc(i),
DefPxd(i);

Defumr..
umrx =e= sum(i,umr(i)*(x(i)-xstar(i)));

DefumlD..
umlDmQmrx =e= sum(i,uml(i)*DmQmrx(i));

DefDm(i)..
DmQmrx(i) =e= dm(i)*(x(i) - xstar(i) - 2*umrx*umr(i)/nummr);

Defupr..
uprx =e= sum(i,upr(i)*(x(i)-xstar(i)));

DefuplD..
uplDpQprx =e= sum(i,upl(i)*DpQprx(i));

DefDp(i)..
DpQprx(i) =e= dp(i)*(x(i) - xstar(i) - 2*uprx*upr(i)/numpr);

Mxc(i).. 
(DmQmrx(i) - 2*umlDmQmrx*uml(i)/numml) + z(i) =g= 0;

$if %user1% == 'eq' $goto skipM 
DefPxd(i)..
(DpQprx(i) - 2*uplDpQprx*upl(i)/numpl) + y(i) =e= Pxd(i);

model mlcp /Defupr.uprx,DefuplD.uplDpQprx,DefDp.DpQprx,
	Defumr.umrx,DefumlD.umlDmQmrx,DefDm.DmQmrx,DefPxd.x,Mxc.Pxd/;

$label skipM
$if not %user1% == 'eq' $goto skipP 
DefPxd(i)..
(DmQmrx(i) - 2*umlDmQmrx*uml(i)/numml) + y(i) =e= Pxd(i);

model mlcp /Defumr.umrx,DefumlD.umlDmQmrx,DefDm.DmQmrx,DefPxd.x,Mxc.Pxd/;

$label skipP

x.l(i) = uniform(-10,10);

solve mlcp using mcp;

$ontext
file output /afsg.sol/;
output.ap = 1;

scalar err;

err = sum(i,abs(x.l(i)-xstar(i)));
put output '%user1% ':4 '%user2% ':4 '%user3% ':4;
put output '%user4% ':4 '%user5% ':4;
putclose output mlcp.modelstat:2:0 ' ' mlcp.iterusd:5:0 ' ' err:12:8/;
$offtext
