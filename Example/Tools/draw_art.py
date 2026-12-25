#!/usr/bin/env python3
"""Writes the example app's artwork as SVG: eight travel posters of places that don't exist."""
import math,random,sys,os
W,H=900,1200
def grad(id,stops,x2=0,y2=1):
    return f'<linearGradient id="{id}" x1="0" y1="0" x2="{x2}" y2="{y2}">'+''.join(f'<stop offset="{o}" stop-color="{c}"/>' for o,c in stops)+'</linearGradient>'
def ridge(seed,base,amp,rough=.55,n=65):
    r=random.Random(seed);h=[0.0]*n;h[0]=r.uniform(-1,1);h[-1]=r.uniform(-1,1);step=n-1;s=1
    while step>1:
        for i in range(step//2,n-1,step): h[i]=(h[i-step//2]+h[i+step//2])/2+r.uniform(-s,s)
        s*=rough;step//=2
    return [(W*i/(n-1),base+a*amp) for i,a in enumerate(h)]
def smooth(pts):
    d=f'M{pts[0][0]:.1f} {pts[0][1]:.1f}'
    for (x0,y0),(x1,y1) in zip(pts,pts[1:]): d+=f'Q{x0:.1f} {y0:.1f} {(x0+x1)/2:.1f} {(y0+y1)/2:.1f}'
    return d+f'L{pts[-1][0]:.1f} {pts[-1][1]:.1f}'
def land(pts,fill,soft=True):
    d=smooth(pts) if soft else 'M'+'L'.join(f'{x:.1f} {y:.1f}' for x,y in pts)
    return f'<path d="{d}L{W} {H}L0 {H}Z" fill="{fill}"/>'
def hills(base,amp,waves,phase,fill):
    return land([(x,base+math.sin(x/W*math.tau*waves+phase)*amp) for x in range(0,W+1,30)],fill)
def stars(seed,n,y,c='#fff'):
    r=random.Random(seed);return ''.join(f'<circle cx="{r.uniform(0,W):.0f}" cy="{r.uniform(0,y):.0f}" r="{r.choice([1.3,1.8,2.6])}" fill="{c}" opacity="{r.uniform(.4,1):.2f}"/>' for _ in range(n))
def pine(x,y,h,c):
    w=h*.42;return ''.join(f'<path d="M{x} {y-h+h*.2*i:.1f}L{x+w*(.42+.2*i)/1.6:.1f} {y-h+h*(.42+.2*i):.1f}L{x-w*(.42+.2*i)/1.6:.1f} {y-h+h*(.42+.2*i):.1f}Z" fill="{c}"/>' for i in range(3))+f'<rect x="{x-h*.03:.1f}" y="{y-h*.2:.1f}" width="{h*.06:.1f}" height="{h*.22:.1f}" fill="{c}"/>'
def waves(seed,y0,y1,c,n=60):
    r=random.Random(seed);o=''
    for _ in range(n):
        t=r.random();y=y0+(y1-y0)*t*t if False else y0+(y1-y0)*t;l=(20+140*t)*r.uniform(.5,1.2);x=r.uniform(-40,W)
        o+=f'<rect x="{x:.0f}" y="{y:.0f}" width="{l:.0f}" height="{2+5*t:.1f}" rx="3" fill="{c}" opacity="{r.uniform(.2,.75):.2f}"/>'
    return o
A={}
# lighthouse
A['lighthouse']=(grad('s',[(0,'#27305E'),(.4,'#8A4E86'),(.62,'#F08A6B'),(.72,'#FFD08A')])+grad('b',[(0,'#FFE9A8'),(1,'#FFE9A8')])+'<linearGradient id="beam" x1="1" y1="0" x2="0" y2="0"><stop offset="0" stop-color="#FFF1BF" stop-opacity=".75"/><stop offset="1" stop-color="#FFF1BF" stop-opacity="0"/></linearGradient>',
 f'<rect width="{W}" height="{H}" fill="url(#s)"/>'+stars(4,70,420)+'<circle cx="250" cy="815" r="96" fill="#FFE7B0"/>'+f'<rect y="830" width="{W}" height="400" fill="#2A3F73"/>'+waves(3,836,1200,'#FFC79A',80)
 +'<path d="M0 250L632 360L632 392L0 560Z" fill="url(#beam)"/>'
 +'<path d="M430 1200C470 1010 520 930 600 905C680 880 760 900 900 860V1200Z" fill="#1B2140"/><path d="M560 1200C580 1050 660 960 900 930V1200Z" fill="#12172F"/>'
 +'<path d="M618 910L640 440H700L722 910Z" fill="#FFF6E9"/><path d="M632.500 600L636.700 510H703.300L707.500 600Z" fill="#E4533F"/><path d="M623.500 790L628 700H712L716.500 790Z" fill="#E4533F"/><path d="M670 440H700L722 910H670Z" fill="#1B2140" opacity=".16"/>'
 +'<rect x="622" y="426" width="96" height="16" rx="5" fill="#1B2140"/><rect x="640" y="350" width="60" height="78" fill="#FFE9A8"/><path d="M640 350H700M640 428H700M655 350V428M685 350V428" stroke="#1B2140" stroke-width="6"/><path d="M628 352L670 300L712 352Z" fill="#E4533F"/><circle cx="670" cy="298" r="8" fill="#1B2140"/>'
 +'<path d="M722 910V850L770 815L818 850V910Z" fill="#FFF6E9"/><path d="M710 856L770 808L830 856Z" fill="#E4533F"/><rect x="752" y="862" width="34" height="48" fill="#1B2140"/>')
# desert
def cactus(x,y,s,c): return f'<g transform="translate({x} {y}) scale({s})" fill="none" stroke="{c}" stroke-linecap="round" stroke-linejoin="round"><path d="M0 0V-190" stroke-width="38"/><path d="M0 -70H-52V-128" stroke-width="24"/><path d="M0 -96H50V-160" stroke-width="24"/></g>'
A['desert']=(grad('s',[(0,'#1E7F8C'),(.35,'#6CC3B4'),(.62,'#FCE3AE')]),
 f'<rect width="{W}" height="{H}" fill="url(#s)"/><circle cx="640" cy="330" r="110" fill="#FFF3D0"/>'
 +land([(0,760),(90,760),(120,610),(260,600),(290,770),(520,770),(548,560),(600,540),(760,545),(790,690),(900,700)],'#E9A06B',False)
 +land([(0,800),(330,800),(360,690),(480,680),(505,810),(900,800)],'#D67F50',False)
 +hills(880,34,1.1,.6,'#C4623D')+hills(985,40,.9,3.4,'#A8492F')+cactus(200,990,1.35,'#23584F')+cactus(700,1050,1.9,'#1B4A44')+hills(1105,26,1.3,5.1,'#7C3125')+cactus(430,1140,.8,'#143B38'))
# aurora
def aurora():
    o=''
    for i,(c,y,a,ph) in enumerate([('#3CF2B4',470,70,0),('#4BD0F5',380,60,1.7),('#A56BFF',300,55,3.0)]):
        pts=[(x,y+math.sin(x/W*5+ph)*a+math.sin(x/W*11+ph*2)*18) for x in range(-60,W+61,20)]
        up=[(x,yy-300-60*math.sin(x/W*4+ph)) for x,yy in pts]
        o+=f'<path d="M'+'L'.join(f'{x:.0f} {v:.0f}' for x,v in pts)+'L'+'L'.join(f'{x:.0f} {v:.0f}' for x,v in reversed(up))+f'Z" fill="url(#a{i})" opacity=".62"/>'
    return o
r=random.Random(11)
A['aurora']=(grad('s',[(0,'#070B24'),(.6,'#12305A'),(.75,'#1E5A74')])+''.join(f'<linearGradient id="a{i}" x1="0" y1="1" x2="0" y2="0"><stop offset="0" stop-color="{c}"/><stop offset="1" stop-color="{c}" stop-opacity="0"/></linearGradient>' for i,c in enumerate(['#3CF2B4','#4BD0F5','#A56BFF'])),
 f'<rect width="{W}" height="{H}" fill="url(#s)"/>'+stars(8,130,640)+aurora()+land(ridge(5,770,70),'#1B3C5E')+land(ridge(9,850,46),'#142C4B')
 +f'<rect y="930" width="{W}" height="270" fill="#1D5068"/>'+waves(6,940,1200,'#58E6C0',46)+f'<path d="M0 940C200 925 420 950 900 930V900H0Z" fill="#0B1C34"/>'
 +''.join(pine(x,940+r.uniform(-4,8),r.uniform(90,170),'#0B1C34') for x in range(10,900,46))+''.join(pine(x,1215,h,'#060F20') for x,h in [(30,360),(140,280),(800,400),(890,300),(700,240)]))
# balloons
def balloon(x,y,s,a,b): return (f'<g transform="translate({x} {y}) scale({s})"><path d="M0 -150C92 -150 132 -86 132 -26C132 52 52 104 30 150H-30C-52 104 -132 52 -132 -26C-132 -86 -92 -150 0 -150Z" fill="{a}"/>'
 f'<path d="M0 -150C40 -150 66 -86 66 -26C66 52 26 104 15 150H-15C-26 104 -66 52 -66 -26C-66 -86 -40 -150 0 -150Z" fill="{b}"/><path d="M0 -150C14 -150 22 -86 22 -26C22 52 9 104 5 150H-5C-9 104 -22 52 -22 -26C-22 -86 -14 -150 0 -150Z" fill="{a}"/>'
 f'<path d="M-24 150L-17 196M24 150L17 196" stroke="#4A2B2B" stroke-width="3"/><rect x="-22" y="194" width="44" height="34" rx="7" fill="#6B3F2E"/></g>')
def cloudp(x,y,s,o=.9): return f'<g transform="translate({x} {y}) scale({s})" fill="#fff" opacity="{o}"><ellipse cx="0" cy="0" rx="110" ry="34"/><circle cx="-34" cy="-24" r="42"/><circle cx="26" cy="-34" r="54"/></g>'
A['balloons']=(grad('s',[(0,'#3F8FD9'),(.5,'#A9DBF2'),(.75,'#FDEFD3')]),
 f'<rect width="{W}" height="{H}" fill="url(#s)"/>'+cloudp(160,240,1.1)+cloudp(760,470,1.3,.8)+cloudp(120,640,.9,.7)
 +land(ridge(21,850,60),'#8FB7C9')+hills(930,40,1.3,.4,'#7DBB7A')+hills(1010,46,1,2.6,'#559D62')+hills(1110,36,1.6,4.4,'#33774C')
 +balloon(560,330,1.55,'#E8483F','#FFC94D')+balloon(230,560,.95,'#2F5FA8','#F7F1E3')+balloon(760,720,.62,'#F28A2E','#7A3B8F'))
# city
r=random.Random(5)
def tower(x,w,h,c,win,seed,base=1010):
    q=random.Random(seed);o=f'<rect x="{x}" y="{base-h}" width="{w}" height="{h}" fill="{c}"/>'
    for yy in range(int(base-h+22),base-20,30):
        for xx in range(int(x+14),int(x+w-20),26):
            if q.random()<.5: o+=f'<rect x="{xx}" y="{yy}" width="12" height="16" fill="{win}" opacity="{q.uniform(.55,1):.2f}"/>'
    return o
A['city']=(grad('s',[(0,'#150F38'),(.45,'#5B2A86'),(.75,'#F0567A'),(.86,'#FFB36B')]),
 f'<rect width="{W}" height="{H}" fill="url(#s)"/>'+stars(2,60,380)+'<circle cx="450" cy="640" r="190" fill="#FF9E7A" opacity=".9"/>'
 +''.join(tower(x,w,h,'#4A2470','#FFB9A0',i) for i,(x,w,h) in enumerate([(-10,110,330),(110,90,430),(330,120,360),(640,100,470),(780,140,350)]))
 +''.join(tower(x,w,h,'#22123F','#FFD873',i+20) for i,(x,w,h) in enumerate([(30,130,260),(190,110,560),(300,90,300),(420,150,640),(590,110,390),(700,130,520),(840,90,280)]))
 +'<path d="M495 370V250" stroke="#22123F" stroke-width="9"/><path d="M455 372L495 330L535 372Z" fill="#22123F"/><path d="M190 450L245 400L300 450Z" fill="#22123F"/>'
 +f'<rect y="1005" width="{W}" height="200" fill="#1A0E33"/>'+waves(12,1015,1200,'#F0567A',40)+waves(13,1015,1200,'#FFD873',30))
# sailing
A['sailing']=(grad('s',[(0,'#F9C74F'),(.5,'#F9844A'),(.66,'#F3722C')])+grad('w',[(0,'#1F8A9E'),(1,'#0C4A6B')]),
 f'<rect width="{W}" height="{H}" fill="url(#s)"/><circle cx="450" cy="560" r="230" fill="#FFF0B8"/>'+f'<rect y="760" width="{W}" height="440" fill="url(#w)"/>'
 +land([(0,764),(0,700),(120,690),(210,735),(330,764),(900,764)],'#A3452F',False).replace(f'L{W} {H}L0 {H}Z',f'L{W} 764L0 764Z')+waves(17,768,1200,'#FFE08A',90)
 +'<path d="M470 210V830" stroke="#5A2A1E" stroke-width="12"/><path d="M486 230C640 420 700 600 716 760H486Z" fill="#FFFDF5"/><path d="M454 270C360 450 300 610 280 760H454Z" fill="#E4533F"/><path d="M486 540C590 560 660 590 700 660L716 760H486Z" fill="#1F8A9E" opacity=".25"/>'
 +'<path d="M230 800H760C740 880 690 920 640 930H350C290 920 250 880 230 800Z" fill="#7A3324"/><path d="M230 800H760L752 828H238Z" fill="#FFFDF5"/><path d="M0 930C120 900 240 960 380 926S640 900 900 940V1200H0Z" fill="#0F5877" opacity=".9"/>'+waves(18,950,1200,'#8FE0E6',36))
# volcano
def palm(x,y,s,f=1):
    leaves=''.join(f'<path d="M0 -300Q{90*math.cos(a)*f:.0f} {-300+90*math.sin(a)-60:.0f} {190*math.cos(a)*f:.0f} {-300+130*math.sin(a):.0f}Q{80*math.cos(a)*f:.0f} {-300+70*math.sin(a)-10:.0f} 0 -300Z"/>' for a in [-.7,-.15,.45,.95,2.2,2.7,3.3,3.85])
    return f'<g transform="translate({x} {y}) scale({s})" fill="#0D3B36"><path d="M-14 0Q-20 -160 -6 -300H8Q4 -160 16 0Z"/>{leaves}</g>'
A['volcano']=(grad('s',[(0,'#2B1B52'),(.4,'#9C2F6B'),(.7,'#FF7A59')])+grad('m',[(0,'#5E2445'),(1,'#2B1B3F')]),
 f'<rect width="{W}" height="{H}" fill="url(#s)"/>'+stars(6,50,300)+'<g fill="#3A2359" opacity=".85"><circle cx="450" cy="300" r="70"/><circle cx="520" cy="230" r="90"/><circle cx="620" cy="170" r="100"/><circle cx="740" cy="130" r="110"/><circle cx="860" cy="100" r="120"/></g>'
 +'<path d="M-40 860C180 780 300 560 392 400H508C600 560 720 780 940 860Z" fill="url(#m)"/><path d="M392 400H508L488 430L470 415L450 440L425 418L408 432Z" fill="#FFD65C"/>'
 +'<path d="M440 420C430 520 470 560 452 660C446 720 470 760 460 850H500C504 770 486 730 492 670C500 590 470 540 476 420Z" fill="#FF8A3C"/><path d="M425 418C400 520 380 560 350 640C340 680 330 700 322 720C350 690 372 640 392 600C410 560 430 500 440 425Z" fill="#FF6B3C"/>'
 +f'<rect y="850" width="{W}" height="350" fill="#1C5A6B"/>'+waves(22,856,1200,'#FF9A6B',80)+'<path d="M0 1200V1080C140 1040 300 1090 420 1200Z" fill="#0A2B2C"/><path d="M900 1200V1010C760 1020 650 1110 600 1200Z" fill="#0A2B2C"/>'+palm(170,1090,1.15)+palm(800,1060,1.4,-1))
# tulips
def tulips():
    o='';rows=[('#E8483F',0),('#FFC94D',1),('#C64BA0',2),('#F28A2E',3),('#E8483F',4),('#FFC94D',5)]
    for i in range(12):
        c=['#E8483F','#FFC94D','#C94F9E','#F7F1E3'][i%4];x0=450+(i-6)*26;x1=450+(i-6)*320
        o+=f'<path d="M{x0} 800L{x0+26} 800L{x1+320} 1200L{x1} 1200Z" fill="{c}"/><path d="M{x0+20} 800L{x0+26} 800L{x1+320} 1200L{x1+250} 1200Z" fill="#3E8E4F"/>'
    return o
A['tulips']=(grad('s',[(0,'#5DB7E8'),(.66,'#E9F6F2')]),
 f'<rect width="{W}" height="{H}" fill="url(#s)"/>'+cloudp(210,210,1.3)+cloudp(700,320,1)+cloudp(90,470,.8,.8)+hills(790,10,2,.5,'#6FB06A')+f'<rect y="798" width="{W}" height="402" fill="#3E8E4F"/>'+tulips()
 +'<path d="M520 806L556 470H664L700 806Z" fill="#8A4B32"/><path d="M610 470H664L700 806H610Z" fill="#6E3826"/><path d="M546 474C556 400 664 400 674 474Z" fill="#3B2A2A"/><rect x="586" y="720" width="48" height="86" rx="6" fill="#3B2A2A"/><rect x="580" y="570" width="28" height="36" fill="#FFE9A8"/><rect x="622" y="570" width="28" height="36" fill="#FFE9A8"/>'
 +'<g transform="translate(610 462) rotate(24)" fill="#FFFDF5" stroke="#3B2A2A" stroke-width="7">'+''.join(f'<g transform="rotate({a})"><path d="M0 0V-262" /><rect x="0" y="-262" width="58" height="196"/><path d="M0 -213H58M0 -164H58M0 -115H58M29 -262V-66" stroke-width="4"/></g>' for a in (0,90,180,270))+'<circle r="15" fill="#3B2A2A"/></g>')
out=sys.argv[1];os.makedirs(out,exist_ok=True)
for k,(d,b) in A.items(): open(f'{out}/{k}.svg','w').write(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}"><defs>{d}</defs>{b}</svg>')
