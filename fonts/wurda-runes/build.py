# Draft rune font. Proportions follow the short Gallehus horn (DR 12); outlines are drawn here from scratch.
# Sources of the shapes are named at each line. Usage: python build.py DRAFTDIR [RELEASEDIR]      needs fonttools, brotli, shapely
import sys
from shapely.geometry import LineString, Point, box, Polygon
from shapely.geometry.polygon import orient
from shapely.ops import unary_union
from shapely.affinity import translate
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
H=700
def arc(p0,c,p1,n=14):
    return [((1-t)**2*p0[0]+2*t*(1-t)*c[0]+t*t*p1[0],(1-t)**2*p0[1]+2*t*(1-t)*c[1]+t*t*p1[1]) for t in [i/n for i in range(n+1)]]
def st(x,a=0,b=H): return [(x,a),(x,b)]
D=lambda x,y:('dot',x,y)      # on the stave
P=lambda x,y:('pip',x,y)      # inside or beside
R={}
R['ᚠ']=[st(0),[(0,275),(230,500)],[(0,455),(225,690)]]
u=[(0,0),(0,700),(225,480),(262,0)]      # Jarsberg, Sonder Kirkeby: the right leg leans out
R['ᚢ']=[u]
th=[(0,535),(185,375),(0,215)]          # Noleby, Kylver, Sonder Kirkeby: small pocket, middle of the stave
R['ᚦ']=[st(0),th]
R['ᚨ']=[[(0,0),(0,700),(190,470)],[(0,490),(175,275)]]          # horn: steep branches
R['ᚱ']=[[(0,0),(0,700),(225,475),(135,335),(245,0)]]            # horn, Noleby, Sonder Kirkeby: the waist stays clear of the stave
R['ᚲ']=[[(205,590),(0,350),(205,110)]]                          # horn: about two thirds of the height
R['ᚷ']=[[(0,0),(330,700)],[(0,700),(330,0)]]
R['ᚹ']=[[(0,0),(0,700),(240,500),(0,315)]]                      # horn, as in the logo
R['ᚺ']=[st(0),st(300),[(0,460),(300,205)]]                      # horn
R['ᚾ']=[st(125),[(0,430),(250,270)]]
R['ᛁ']=[st(0)]
R['ᛃ']=[[(165,630),(0,455),(150,295)],[(175,430),(330,265),(170,90)]]
R['ᛇ']=[[(0,95),(115,0),(115,700),(230,605)]]                    # Kylver: short hooks
R['ᛈ']=[[(205,695),(105,580),(0,700),(0,0),(105,120),(205,5)]]   # Kylver
R['ᛉ']=[st(185),[(0,690),(185,430)],[(370,690),(185,430)]]
R['ᛊ']=[[(150,695),(0,525),(140,350),(0,175),(150,5)]]           # Kylver: narrow
R['ᛏ']=[st(175),[(0,495),(175,700),(350,495)]]
R['ᛒ']=[st(0),[(0,700),(200,565),(0,410)],[(0,290),(200,140),(0,0)]]   # Jarsberg, Kylver: two separate pockets
R['ᛖ']=[[(0,0),(0,700),(165,445),(330,700),(330,0)]]             # horn: deep notch
R['ᛗ']=[[(0,0),(0,700),(330,400)],[(330,0),(330,700),(0,400)]]
R['ᛚ']=[[(0,0),(0,700),(180,480)]]                               # horn: steep branch
R['ᛜ']=[[(165,535),(0,355),(165,175),(330,355),(165,535),(0,355)]]
R['ᛟ']=[[(20,0),(290,455),(155,695),(20,455),(290,0)]]           # horn
R['ᛞ']=[[(0,0),(0,700),(340,0),(340,700),(0,0),(0,300)]]
up=[(0,700),(150,560),(270,690)]
R['ᚩ']=[[(0,0),(0,700),(150,545),(275,675)],[(0,490),(150,335),(275,465)]]
R['ᚪ']=[[(0,0),(0,700),(150,545),(275,675)],[(0,490),(205,295)]]
R['ᚫ']=[[(0,0),(0,700),(225,545)],[(0,490),(225,335)]]   # Thames sax: flatter branches
R['ᚳ']=[st(0),[(0,440),(225,0)]]  # Thames sax: the leg starts well above the middle
R['ᚻ']=[st(0),st(300),[(0,590),(300,390)],[(0,330),(300,130)]]
x=lambda c,w=145,y=350,h=110:[[(c-w,y+h),(c+w,y-h)],[(c-w,y-h),(c+w,y+h)]]
R['ᛡ']=[st(145)]+x(145); R['ᚼ']=R['ᛡ']
R['ᛋ']=[[(0,700),(0,290),(200,425),(200,0)]]                     # Sonder Kirkeby
R['ᛝ']=[[(0,695),(300,350),(0,5)],[(300,695),(0,350),(300,5)]]
R['ᚣ']=[[(0,0),(0,700),(255,480),(292,0)],[(0,385),(130,150),(272,350)]]  # Thames sax: a hook inside, not a short stave
R['ᛠ']=[st(210),[(0,690),(105,575),(210,700),(315,575),(420,690)]]
R['ᛣ']=[st(185),arc((0,0),(0,350),(185,375)),arc((370,0),(370,350),(185,375))]  # Bramham Moor ring: curved arms, joined above the middle
R['ᛤ']=[st(215),[(0,695),(430,350),(0,5)],[(430,695),(0,350),(430,5)]]  # no clear photo
R['ᚸ']=[[(60,0),(330,700)],[(60,700),(330,0)],[(128,525),(0,350),(128,175)],[(262,525),(390,350),(262,175)]]  # no clear photo
R['ᚬ']=[st(140),[(0,520),(280,370)],[(0,340),(280,190)]]
R['ᚯ']=[st(140),[(0,370),(280,520)],[(0,190),(280,340)]]
k=[(0,355)]+arc((0,355),(175,430),(200,692))[1:]  # Sonder Kirkeby: branch curves up
R['ᚴ']=[st(0),k]
R['ᛅ']=[st(130),[(0,275),(260,425)]]
R['ᛘ']=[st(185),arc((0,700),(0,400),(185,390)),arc((370,700),(370,400),(185,390))]
R['ᛦ']=[st(185),arc((0,0),(0,300),(185,310)),arc((370,0),(370,300),(185,310))]
R['ᚭ']=[st(0),[(0,545),(150,440)],[(0,275),(150,170)]]  # Rok, short-twig: two short strokes, wide apart
R['ᚽ']=[st(80),[(0,350),(160,350)]]  # Rok: a short bar
R['ᛂ']=[st(0),D(0,350)]  # Lye G 100, Sm 145
R['ᚿ']=[st(0),[(0,445),(165,325)]]  # Rok (very short) and Codex Runicus, Lye G 99 (longer): between the two
R['ᛆ']=[st(165),[(0,300),(165,420)]]  # Codex Runicus, Lye G 99; Rok has the short stroke on the right side
R['ᛌ']=[st(0,430,700)]; R['ᛧ']=[st(0,0,270)]  # Rok: about a third of the height
R['ᛐ']=[[(0,545),(165,700),(165,0)]]  # Rok, Codex Runicus, Lye G 99
R['ᛑ']=R['ᛐ']+[D(165,330)]
R['ᛓ']=[st(0),[(0,440),(150,545)],[(0,170),(150,275)]]  # no clear photo; same strokes as the o-rune, turned
R['ᛙ']=[st(80),[(0,630),(160,630)]]  # Rok: a short bar near the top, not a dot
R['ᚮ']=[st(180),[(0,385),(180,490)],[(0,205),(180,310)]]
R['ᚵ']=[st(0),k,P(85,610)]  # Lye G 99, Sm 145: the k-rune with a dot
R['ᛔ']=[st(0),[(0,700),(300,555),(0,400)],[(0,300),(300,145),(0,0)],P(100,552),P(100,148)]  # Sm 145; Lye G 99 has a dot in the lower pocket only
R['ᚤ']=[u,P(135,330)]  # Lye G 99
R['ᚡ']=[st(0),arc((0,330),(150,400),(175,700)),arc((0,165),(260,270),(300,700)),P(78,600)]  # Lye G 99: curved branches, dot at the top
R['ᚧ']=[st(0),[(0,600),(270,365),(0,130)],P(105,365)]
R['ᚶ']=[st(0),k,D(0,300)]
R['ᛛ']=[[(0,0),(0,700),(180,480)],D(0,330)]
R['ᛄ']=[st(165),[(165,540),(0,350),(165,160),(330,350),(165,540),(0,350)]]  # printed form; the Thames sax has only a bar
R['ᛢ']=[[(0,15),(95,125),(190,0),(190,700),(295,575),(390,695)]]  # printed form
R['ᛥ']=[st(0),st(340),[(0,700),(340,390)],[(340,700),(0,390)],[(0,310),(340,0)],[(340,310),(0,0)]]  # printed form
R['ᛯ']=[st(185),arc((0,700),(0,440),(185,430)),arc((370,700),(370,440),(185,430)),arc((0,0),(0,260),(185,270)),arc((370,0),(370,260),(185,270))]  # font DR 224
R['᛫']=[D(0,350)]; R['᛬']=[D(0,490),D(0,210)]; R['᛭']=[[(0,350),(260,350)],[(130,220),(130,480)]]
# Bindrunes: two runes on one stave. Written in text as rune + U+200D + rune, so the text keeps both letters.
# Medieval rule, read from the slabs G 99, G 100 (Lye), G 3 (Sundre) and the stone G 70 (Sproge): the first rune gives its
# branches to the left of the stave, the second keeps its own on the right.
def mv(L,d): return [(s[0],s[1]+d,s[2]) if s[0] in('dot','pip') else [(a+d,b) for a,b in s] for s in L]
def on(a,b,d): return R[a]+mv(R[b],d)
# The Viking Age stone U 592 does the same. In the font below this rule is used for every pair that Rundata has (bindrunes.tsv).
# A pair that the rule does not cover stays as two runes: we do not know its shape without a picture.
def cut(x0,y0,x1,y1): return [[(x0,y0),(x1,y1)]]
def right(c):
    """strokes of a rune whose stave stands at x=0, without what is left of the stave"""
    if c=='ᚾ': c='ᚿ'
    if c in 'ᚱᛚᚿᚢᚦᚴᚠᚵᛒᛔᚤᚡᚧᛂ': return R[c]
    if c=='ᛅ': return [st(0)]+cut(-120,285,120,415)      # the bar stays whole: Sm 50 (prester)
    if c=='ᛘ': return mv(R['ᛘ'],-165) if R['ᛘ'][0][0][0]==165 else mv(R['ᛘ'],-R['ᛘ'][0][0][0])
LEFT={'ᛆ':cut(-165,300,0,420),'ᚮ':cut(-180,385,0,490)+cut(-180,205,0,310),'ᛐ':cut(-165,545,0,700),'ᛏ':cut(-165,545,0,700),'ᛑ':cut(-165,545,0,700)+[D(0,330)],
 'ᛂ':[D(0,350)],'ᛅ':cut(-150,270,0,350),'ᚬ':cut(-150,355,0,440)+cut(-150,185,0,270),'ᚾ':cut(-150,440,0,350)}      # ᛅ: only its left half, as on U 592
UL=[[(0,0),(0,700),(215,490)],st(215)]                   # G 99 (ur): the right leg of ᚢ is the stave of the next rune
DBL={'ᚿ':[st(0)]+cut(0,520,165,400)+cut(0,340,165,220),'ᛚ':[[(0,0),(0,700),(180,480)]]+cut(0,500,180,280)}
ELD={'ᚺ':300,'ᛖ':330}
def compose(t):
    a,b=t[0],t[1:]
    if a in LEFT and b[0] not in 'ᛆᚮᛐᛑᛏ':
        q=compose(b) if len(b)>1 else right(b)
        if q is None or (a in 'ᛐᛏᛑ' and b=='ᛚ') or a==b[0]: return None      # t + l would look like ᛏ
        if b=='ᛅ' and a in 'ᚮᚬᚾ': return None                                  # the strokes would run into each other
        if b=='ᛘ' and a in 'ᚮᚬ': return q+cut(-180,235,0,325)+cut(-180,75,0,165)
        if a=='ᛂ' and b[0]=='ᛅ' or a=='ᛅ' and b[0]=='ᛂ': return None
        return q+LEFT[a]
    if t in('ᚿᚿ','ᛚᛚ'): return DBL[a]
    if t in('ᚢᚿ','ᚢᚾ'): return R['ᚢ']+cut(236,415,395,300)      # G 99, G 100: the branch sits on the right leg
    if a=='ᚢ' and len(b)==1 and b=='ᛅ': return R['ᚢ']+cut(120,185,370,315)
    if a=='ᚢ' and len(b)==1 and b=='ᛂ': return R['ᚢ']+[D(238,300)]
    if a=='ᚢ' and len(b)==1 and b!='ᛘ' and right(b): return UL+mv(right(b),215)
    if a=='ᛘ' and b in('ᛆ','ᚿ','ᛂ','ᛅ'):
        m=right('ᛘ'); return m+(cut(-165,150,0,270) if b=='ᛆ' else cut(0,270,165,150) if b=='ᚿ' else [D(0,190)] if b=='ᛂ' else cut(-120,130,120,260))
    if a in ELD and len(b)==1 and b in 'ᚨᚱᛚᛖᚲᚾ' :
        e=[[(0,0),(0,700),(165,445),(330,700),(330,0)]] if a=='ᛖ' else R['ᚺ']
        x=[p for p in R[b] if p!=st(0)] if b!='ᚲ' else [[(180,540),(0,350),(180,160)]]
        if b=='ᚾ': x=cut(-110,425,110,280)
        if b==a: return None
        return e+mv(x,ELD[a])                            # Jarsberg: the right stave of the first rune is the stave of the next
    if t=='ᚨᛉ': return [st(160),[(160,700),(330,520)],[(160,520),(310,365)],[(0,40),(160,235),(320,40)]]   # Jarsberg Vr 1
import os
B={}; INFO={}
for line in open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'bindrunes.tsv'),encoding='utf8').read().split('\n')[1:]:
    if not line: continue
    t,l,per,n=line.split('\t'); q=compose(t); INFO.setdefault(t,[]).append((l,per,int(n)))
    if q and t not in B:
        x=min([p[0] for s in q if s[0] not in('dot','pip') for p in s]); B[t]=mv(q,-x)
# the same drawing when the text has the other letter form
ALT={}
for t in list(B):
    if t[0] in 'ᚺᛖᚨ': continue
    for x,y in (('ᛐ','ᛏ'),('ᚿ','ᚾ')):
        for u in {t.replace(x,y),t.replace(y,x)}:
            if u not in B: ALT[u]=t
def shape(c,w,style):
    kx=1+(w-62)/330 if w>62 else 1-(62-w)/500
    g=[]; pips=[]
    for s in (R.get(c) or B[c]):
        if s[0]=='dot': g.append(Point(s[1]*kx,s[2]).buffer(44+w*.5,quad_segs=10)); continue
        if s[0]=='pip': pips.append(Point(s[1]*kx,s[2]).buffer(27+w*.13,quad_segs=10)); continue
        p=[(a*kx,b) for a,b in s]
        g.append(LineString(p).buffer(w/2,cap_style=2,join_style=2,mitre_limit=4))
    o=unary_union(g).intersection(box(-900,0,2000,H))
    if style!='cut':
        r=w*.43; o=o.buffer(-r,quad_segs=8).buffer(r,quad_segs=8)
        o=o.buffer(5,quad_segs=4).buffer(-5,quad_segs=4)
    o=unary_union([o.simplify(.4),*pips])   # pips are added after rounding, which would erase them
    if style=='hatched':
        t=13; inner=o.buffer(-t)
        L=unary_union([LineString([(-900,y-900*.45),(2000,y+2000*.45)]).buffer(5.5,cap_style=2) for y in range(-1400,1800,46)])
        cells=inner.difference(L).buffer(-1.5)
        cells=[c.simplify(1) for c in getattr(cells,'geoms',[cells]) if c.area>250]
        o=o.difference(unary_union(cells))
    return o
def build(name,sub,w,style,path):
    order=['.notdef','space']; cm={32:'space'}; gl={}; mt={}
    pen=TTGlyphPen(None); gl['.notdef']=pen.glyph(); gl['space']=TTGlyphPen(None).glyph(); mt['.notdef']=(500,0); mt['space']=(260,0)
    sb=58 if w<=62 else 52
    order.append('uni200D'); cm[0x200d]='uni200D'; gl['uni200D']=TTGlyphPen(None).glyph(); mt['uni200D']=(0,0)
    for c in [*R,*B]:
        n='_'.join('uni%04X'%ord(x) for x in c); order.append(n)
        if len(c)==1: cm[ord(c)]=n
        o=shape(c,w,style); o=translate(o,sb-o.bounds[0],0); p=TTGlyphPen(None)
        for q in getattr(o,'geoms',[o]):
            if q.geom_type!='Polygon' or q.area<20: continue
            q=orient(q,-1)
            for r in [q.exterior,*q.interiors]:
                pts=[(round(a),round(b)) for a,b in list(r.coords)[:-1]]
                pts=[a for i,a in enumerate(pts) if a!=pts[i-1]]
                if len(pts)<3: continue
                p.moveTo(pts[0]); [p.lineTo(z) for z in pts[1:]]; p.closePath()
        gl[n]=p.glyph(); mt[n]=(round(o.bounds[2]+sb),round(sb))
    fb=FontBuilder(1000,isTTF=True); fb.setupGlyphOrder(order); fb.setupCharacterMap(cm); fb.setupGlyf(gl)
    fb.setupHorizontalMetrics({k:(v[0],gl[k].xMin if hasattr(gl[k],'xMin') and gl[k].numberOfContours else 0) for k,v in mt.items()})
    fb.setupHorizontalHeader(ascent=950,descent=-250); fb.setupNameTable({'familyName':name,'styleName':sub}); fb.setupOS2(sTypoAscender=950,sTypoDescender=-250,usWinAscent=950,usWinDescent=250); fb.setupPost()
    u=lambda c:'uni%04X'%ord(c)
    rules='\n'.join(f"sub {' uni200D '.join(map(u,a))} by {'_'.join(map(u,b))};" for a,b in sorted([*((x,x) for x in B),*ALT.items()],key=lambda z:-len(z[0])))
    # ccmp, not liga: browsers switch liga off as soon as text has letter spacing
    fb.addOpenTypeFeatures('languagesystem DFLT dflt; languagesystem runr dflt; feature ccmp {\n'+rules+'\n} ccmp;')
    fb.font.flavor='woff2'; fb.save(path)
def release(out):
    """The files for the products: same height (714) and line box as Noto Sans Runic, so that layouts do not move."""
    import os
    from fontTools.ttLib import TTFont,newTable
    from fontTools.ttLib.scaleUpem import scale_upem
    for sub,w,s,cls in [('Light',26,'horn',300),('Regular',60,'horn',400),('Bold',104,'horn',700)]:
        t=f'{out}/WurdaRunes-{sub}'; build('Wurda Runes',sub,w,s,t+'.woff2')
        f=TTFont(t+'.woff2'); f.flavor=None
        scale_upem(f,1020); f['head'].unitsPerEm=1000      # 700 -> 714
        n=f['name']; n.names=[]
        for i,v in {0:'Copyright 2026 Wurda contributors',1:'Wurda Runes' if sub!='Light' else 'Wurda Runes Light',2:sub if sub!='Light' else 'Regular',3:f'1.000;WurdaRunes-{sub}',4:f'Wurda Runes {sub}',5:'Version 1.000',6:f'WurdaRunes-{sub}',13:'MIT License',**({16:'Wurda Runes',17:'Light'} if sub=='Light' else {})}.items(): n.setName(v,i,3,1,0x409)
        o=f['OS/2']; o.version=4; o.usWeightClass=cls; o.sCapHeight=714; o.sxHeight=714; o.fsSelection={'Bold':0x20}.get(sub,0x40)|0x80; o.sTypoAscender=1069; o.sTypoDescender=-293; o.sTypoLineGap=0; o.usWinAscent=1069; o.usWinDescent=293; o.ulUnicodeRange3=(1<<15); o.fsType=0; o.achVendID='WRDA'
        f['hhea'].ascent=1069; f['hhea'].descent=-293; f['hhea'].lineGap=0; f['head'].macStyle=int(sub=='Bold'); f['head'].fontRevision=1.0
        g=newTable('gasp'); g.version=1; g.gaspRange={65535:15}; f['gasp']=g
        f.save(t+'.ttf'); f.flavor='woff2'; f.save(t+'.woff2')
if __name__=='__main__':
    out=sys.argv[1]
    for n,w,s in [('horn-light',26,'horn'),('horn-regular',60,'horn'),('horn-bold',104,'horn'),('horn-hatched',128,'hatched'),('cut-light',26,'cut'),('cut-regular',60,'cut'),('cut-bold',104,'cut')]:
        build('Wurda Runes Draft '+n,'Regular',w,s,f'{out}/{n}.woff2')
    if len(sys.argv)>2: release(sys.argv[2])
    print(len(R),'signs,',len(B),'bindrunes')
