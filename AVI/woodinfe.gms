*! title: LP woodinfe from LINLib, written as an affine VI
*! source: LINLib (GAMS World), woodinfe
*! tags: poly.txt
***********************************************
* written by GAMS/JAMS at 11/08/26 17:24:26
* for more information use JAMS option "Dict"
***********************************************

Variables  x1,x2,x3,x4,x5,x6,x7,x8,x9,x10,x11,x12,x13,x14,x15,x16,x17,x18,x19
          ,x20,x21,x22,x23,x24,x25,x26,x27,x28,x29,x30,x31,x32,x33,x34,x35,x36
          ,x37,x38,x39,x40,x41,x42,x43,x44,x45,x46,x47,x48,x49,x50,x51,x52,x53
          ,x54,x55,x56,x57,x58,x59,x60,x61,x62,x63,x64,x65,x66,x67,x68,x69,x70
          ,x71,x72,x73,x74,x75,x76,x77,x78,x79,x80,x81,x82,x83,x84,x85,x86,x87
          ,x88,x89,u90,u91,u92,u93,u94,u95,u96,u97,u98,u99,u100,u101,u102,u103
          ,u104,u105,u106,u107,u108,u109,u110,u111,u112,u113,u114,u115,u116
          ,u117,u118,u119,u120,u121,u122,u123,u124;

Positive Variables  x1,x2,x3,x4,x5,x6,x7,x8,x9,x10,x11,x12,x13,x14,x15,x16,x17
          ,x18,x39,x40,x41,x42,x43,x44,x45,x46,x47,x48,x49,x50,x51,x52,x53,x54
          ,x55,x56,x57,x58,x59,x60,x61,x62,x63,x64,x65,x66,x67,x68,x69,x70,x71
          ,x72,x73,x74,x75,x76,x77,x78,x79,x80,x81,x82,x83,x84,x85,x86,x87,x88
          ,x89;

Equations  e1,e2,e3,e4,e5,e6,e7,e8,e9,e10,e11,e12,e13,e14,e15,e16,e17,e18,e19
          ,e20,e21,e22,e23,e24,e25,e26,e27,e28,e29,e30,e31,e32,e33,e34,e35,e36
          ,e37,e38,e39,e40,e41,e42,e43,e44,e45,e46,e47,e48,e49,e50,e51,e52,e53
          ,e54,e55,e56,e57,e58,e59,e60,e61,e62,e63,e64,e65,e66,e67,e68,e69,e70
          ,e71,e72,e73,e74,e75,e76,e77,e78,e79,e80,e81,e82,e83,e84,e85,e86,e87
          ,e88,e89,e90,e91,e92,e93,e94,e95,e96,e97,e98,e99,e100,e101,e102,e103
          ,e104,e105,e106,e107,e108,e109,e110,e111,e112,e113,e114,e115,e116
          ,e117,e118,e119,e120,e121,e122,e123,e124;


e1..    eps*x1 - u90 =N= -10;

e2..    eps*x2 - u92 =N= -11;

e3..    eps*x3 - u94 =N= -12;

e4..    eps*x4 - u96 =N= -15;

e5..    eps*x5 - u98 =N= -11;

e6..    eps*x6 - u90 =N= -12;

e7..    eps*x7 - u92 =N= -15;

e8..    eps*x8 - u94 =N= -12;

e9..    eps*x9 - u101 =N= -50;

e10..    eps*x10 - u103 =N= -50;

e11..    eps*x11 - u106 =N= -60;

e12..    eps*x12 - u108 =N= -30;

e13..    eps*x13 - u110 =N= -35;

e14..    eps*x14 - u112 =N= -40;

e15..    eps*x15 - u114 =N= -40;

e16..    eps*x16 - u116 =N= -50;

e17..    eps*x17 - u120 =N= -45;

e18..    eps*x18 - u123 =N= -55;

e19..    eps*x19 + u91 =N= 0;

e20..    eps*x20 + u93 =N= 0;

e21..    eps*x21 + u95 =N= 0;

e22..    eps*x22 + u97 =N= 0;

e23..    eps*x23 + u99 =N= 0;

e24..    eps*x24 + u100 =N= 0;

e25..    eps*x25 + u102 =N= 0;

e26..    eps*x26 + u104 =N= 0;

e27..    eps*x27 + u105 =N= 0;

e28..    eps*x28 + u107 =N= 0;

e29..    eps*x29 + u109 =N= 0;

e30..    eps*x30 + u111 =N= 0;

e31..    eps*x31 + u113 =N= 0;

e32..    eps*x32 + u115 =N= 0;

e33..    eps*x33 + u117 =N= 0;

e34..    eps*x34 + u118 =N= 0;

e35..    eps*x35 + u119 =N= 0;

e36..    eps*x36 + u121 =N= 0;

e37..    eps*x37 + u122 =N= 0;

e38..    eps*x38 + u124 =N= 0;

e39..    eps*x39 + u90 - u93 =N= -10;

e40..    eps*x40 + u108 - u111 =N= -10;

e41..    eps*x41 + u90 - u95 =N= -12;

e42..    eps*x42 + u108 - u113 =N= -12;

e43..    eps*x43 + u90 - u97 =N= -12;

e44..    eps*x44 + u108 - u115 =N= -12;

e45..    eps*x45 + u90 - u99 =N= -15;

e46..    eps*x46 + u108 - u117 =N= -15;

e47..    eps*x47 - u91 + u92 =N= -11;

e48..    eps*x48 - u100 + u101 =N= -11;

e49..    eps*x49 - u109 + u110 =N= -11;

e50..    eps*x50 + u92 - u95 =N= -15;

e51..    eps*x51 + u101 - u104 =N= -15;

e52..    eps*x52 + u110 - u113 =N= -15;

e53..    eps*x53 + u92 - u97 =N= -18;

e54..    eps*x54 + u101 - u105 =N= -18;

e55..    eps*x55 + u110 - u115 =N= -18;

e56..    eps*x56 - u91 + u94 =N= -12;

e57..    eps*x57 - u100 + u103 =N= -12;

e58..    eps*x58 - u109 + u112 =N= -12;

e59..    eps*x59 - u118 + u120 =N= -12;

e60..    eps*x60 - u93 + u94 =N= -15;

e61..    eps*x61 - u102 + u103 =N= -15;

e62..    eps*x62 - u111 + u112 =N= -15;

e63..    eps*x63 - u119 + u120 =N= -15;

e64..    eps*x64 + u94 - u97 =N= -5;

e65..    eps*x65 + u103 - u105 =N= -5;

e66..    eps*x66 + u112 - u115 =N= -5;

e67..    eps*x67 + u120 - u122 =N= -5;

e68..    eps*x68 - u91 + u96 =N= -14;

e69..    eps*x69 - u109 + u114 =N= -14;

e70..    eps*x70 - u93 + u96 =N= -16;

e71..    eps*x71 - u111 + u114 =N= -16;

e72..    eps*x72 - u95 + u96 =N= -5;

e73..    eps*x73 - u113 + u114 =N= -5;

e74..    eps*x74 - u91 + u98 =N= -20;

e75..    eps*x75 - u100 + u106 =N= -20;

e76..    eps*x76 - u109 + u116 =N= -20;

e77..    eps*x77 - u118 + u123 =N= -20;

e78..    eps*x78 - u93 + u98 =N= -18;

e79..    eps*x79 - u102 + u106 =N= -18;

e80..    eps*x80 - u111 + u116 =N= -18;

e81..    eps*x81 - u119 + u123 =N= -18;

e82..    eps*x82 - u95 + u98 =N= -10;

e83..    eps*x83 - u104 + u106 =N= -10;

e84..    eps*x84 - u113 + u116 =N= -10;

e85..    eps*x85 - u121 + u123 =N= -10;

e86..    eps*x86 - u97 + u98 =N= -15;

e87..    eps*x87 - u105 + u106 =N= -15;

e88..    eps*x88 - u115 + u116 =N= -15;

e89..    eps*x89 - u122 + u123 =N= -15;

e90..    x1 + x6 - x39 - x41 - x43 - x45 =E= 0;

e91..  - x19 + x47 + x56 + x68 + x74 =E= 0;

e92..    x2 + x7 - x47 - x50 - x53 =E= 0;

e93..  - x20 + x39 + x60 + x70 + x78 =E= 0;

e94..    x3 + x8 - x56 - x60 - x64 =E= 0;

e95..  - x21 + x41 + x50 + x72 + x82 =E= 0;

e96..    x4 - x68 - x70 - x72 =E= 0;

e97..  - x22 + x43 + x53 + x64 + x86 =E= 0;

e98..    x5 - x74 - x78 - x82 - x86 =E= 0;

e99..  - x23 + x45 =E= 0;

e100..  - x24 + x48 + x57 + x75 =E= 0;

e101..    x9 - x48 - x51 - x54 =E= 0;

e102..  - x25 + x61 + x79 =E= 0;

e103..    x10 - x57 - x61 - x65 =E= 0;

e104..  - x26 + x51 + x83 =E= 0;

e105..  - x27 + x54 + x65 + x87 =E= 0;

e106..    x11 - x75 - x79 - x83 - x87 =E= 0;

e107..  - x28 =E= 0;

e108..    x12 - x40 - x42 - x44 - x46 =E= 0;

e109..  - x29 + x49 + x58 + x69 + x76 =E= 0;

e110..    x13 - x49 - x52 - x55 =E= 0;

e111..  - x30 + x40 + x62 + x71 + x80 =E= 0;

e112..    x14 - x58 - x62 - x66 =E= 0;

e113..  - x31 + x42 + x52 + x73 + x84 =E= 0;

e114..    x15 - x69 - x71 - x73 =E= 0;

e115..  - x32 + x44 + x55 + x66 + x88 =E= 0;

e116..    x16 - x76 - x80 - x84 - x88 =E= 0;

e117..  - x33 + x46 =E= 0;

e118..  - x34 + x59 + x77 =E= 0;

e119..  - x35 + x63 + x81 =E= 0;

e120..    x17 - x59 - x63 - x67 =E= 0;

e121..  - x36 + x85 =E= 0;

e122..  - x37 + x67 + x89 =E= 0;

e123..    x18 - x77 - x81 - x85 - x89 =E= 0;

e124..  - x38 =E= 0;

* set non-default bounds
x1.up = 100;
x2.up = 100;
x3.up = 90;
x4.up = 50;
x5.up = 10;
x6.up = 200;
x7.up = 100;
x9.up = 25;
x10.up = 10;
x12.up = 50;
x13.up = 40;
x14.up = 20;
x15.up = 5;
x17.up = 30;
x19.lo = 100;
x20.lo = 100;
x21.lo = 90;
x22.lo = 50;
x23.lo = 10;
x24.lo = 20;
x25.lo = 25;
x26.lo = 10;
x27.lo = 15;
x28.lo = 5;
x29.lo = 50;
x30.lo = 40;
x31.lo = 20;
x32.lo = 5;
x33.lo = 15;
x34.lo = 20;
x35.lo = 25;
x36.lo = 30;
x37.lo = 20;
x38.lo = 10;

* set non-default levels
x19.l = 100;
x20.l = 100;
x21.l = 90;
x22.l = 50;
x23.l = 10;
x24.l = 20;
x25.l = 25;
x26.l = 10;
x27.l = 15;
x28.l = 5;
x29.l = 50;
x30.l = 40;
x31.l = 20;
x32.l = 5;
x33.l = 15;
x34.l = 20;
x35.l = 25;
x36.l = 30;
x37.l = 20;
x38.l = 10;

Model m / e1.x1,e2.x2,e3.x3,e4.x4,e5.x5,e6.x6,e7.x7,e8.x8,e9.x9,e10.x10
         ,e11.x11,e12.x12,e13.x13,e14.x14,e15.x15,e16.x16,e17.x17,e18.x18
         ,e19.x19,e20.x20,e21.x21,e22.x22,e23.x23,e24.x24,e25.x25,e26.x26
         ,e27.x27,e28.x28,e29.x29,e30.x30,e31.x31,e32.x32,e33.x33,e34.x34
         ,e35.x35,e36.x36,e37.x37,e38.x38,e39.x39,e40.x40,e41.x41,e42.x42
         ,e43.x43,e44.x44,e45.x45,e46.x46,e47.x47,e48.x48,e49.x49,e50.x50
         ,e51.x51,e52.x52,e53.x53,e54.x54,e55.x55,e56.x56,e57.x57,e58.x58
         ,e59.x59,e60.x60,e61.x61,e62.x62,e63.x63,e64.x64,e65.x65,e66.x66
         ,e67.x67,e68.x68,e69.x69,e70.x70,e71.x71,e72.x72,e73.x73,e74.x74
         ,e75.x75,e76.x76,e77.x77,e78.x78,e79.x79,e80.x80,e81.x81,e82.x82
         ,e83.x83,e84.x84,e85.x85,e86.x86,e87.x87,e88.x88,e89.x89,e90.u90
         ,e91.u91,e92.u92,e93.u93,e94.u94,e95.u95,e96.u96,e97.u97,e98.u98
         ,e99.u99,e100.u100,e101.u101,e102.u102,e103.u103,e104.u104
         ,e105.u105,e106.u106,e107.u107,e108.u108,e109.u109,e110.u110
         ,e111.u111,e112.u112,e113.u113,e114.u114,e115.u115,e116.u116
         ,e117.u117,e118.u118,e119.u119,e120.u120,e121.u121,e122.u122
         ,e123.u123,e124.u124 /;

m.limrow=0; m.limcol=0;

* Regenerate this instance's polyhedral row information before solving.
File linlibPolyFile / 'poly.txt' /;
linlibPolyFile.pc = 2;
Scalar linlibPolyRow;
put linlibPolyFile;
for (linlibPolyRow = 90 to 124,
    put 'e' linlibPolyRow:0:0 /;
);
putclose linlibPolyFile '';

Solve m using MCP;
