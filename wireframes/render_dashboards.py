from pathlib import Path
from functools import lru_cache
from zipfile import ZipFile, ZIP_DEFLATED
from PIL import Image, ImageDraw, ImageFont, ImageOps

OUT=Path('outputs')
WORK=Path('work/revised-screens')
WORK.mkdir(exist_ok=True)
W,H,S=1440,1000,2
PAPER,WHITE,INK,SUB,LINE,GREEN,DARK,LIME,MINT,AMBER,RUST=(
    '#F4F7F2','#FFFFFF','#13251E','#53645C','#DEE7DE','#215A42',
    '#142C24','#D8F780','#E6F2E5','#F7EBCF','#803E24')
PALE='#ECF1EA'
TEAL='#36775C'
GEN=Path('C:/Users/mkdm490/.codex/generated_images/01a213aa-26d9-7c92-bc50-ed5ee49b0b3f')
ROAD=Image.open(GEN/'exec-61c3781c-3413-4f83-8260-275bfa5f0b97.png').convert('RGB')
REPAIR=Image.open(GEN/'exec-206d301c-78c2-435b-9b7a-7ecc396f53fe.png').convert('RGB')
SCREENS=[]
DEPT=[('Overview','home'),('Reports','report'),('Maintenance map','map'),('Field employees','people'),('Repair verification','shield')]
ADMIN=[('Overview','home'),('Departments','grid'),('Staff & access','people'),('Locality routing','map'),
       ('AI review','bolt'),('Merge history','copy'),('Complaints','report'),('Analytics','chart'),('Audit log','clock')]

@lru_cache
def font(size,weight='r',scale=S):
    name={'r':'segoeui.ttf','m':'seguisb.ttf','b':'segoeuib.ttf'}[weight]
    path=Path('C:/Windows/Fonts')/name
    return ImageFont.truetype(str(path if path.exists() else path.with_name('segoeuib.ttf')),size*scale)

def xy(values):
    return tuple(round(v*S) for v in values)

class Surface:
    def __init__(self,bg=PAPER):
        self.im=Image.new('RGB',(W*S,H*S),bg)
        self.d=ImageDraw.Draw(self.im)
    def rect(self,x,y,w,h,fill,r=0,stroke=None,sw=1):
        bounds=xy((x,y,x+w,y+h))
        if r: self.d.rounded_rectangle(bounds,r*S,fill,stroke,sw*S)
        else: self.d.rectangle(bounds,fill,stroke,sw*S)
    def line(self,points,c=LINE,width=1):
        self.d.line([xy(p) for p in points],fill=c,width=width*S,joint='curve')
    def dot(self,x,y,r,fill,outline=None,sw=1):
        self.d.ellipse(xy((x-r,y-r,x+r,y+r)),fill,outline,sw*S)
    def text(self,x,y,label,size=15,fill=INK,weight='r',anchor='lt'):
        self.d.text(xy((x,y)),str(label),fill=fill,font=font(size,weight),anchor=anchor)
    def para(self,x,y,label,width=500,size=15,fill=SUB,leading=22,weight='r'):
        line=''
        for word in label.split():
            new=(line+' '+word).strip()
            if line and font(size,weight).getlength(new)>width*S:
                self.text(x,y,line,size,fill,weight)
                y+=leading
                line=word
            else: line=new
        self.text(x,y,line,size,fill,weight)
    def photo(self,x,y,w,h,img=ROAD,r=14,center=(.50,.72)):
        p=ImageOps.fit(img,xy((w,h)),Image.Resampling.LANCZOS,centering=center)
        mask=Image.new('L',p.size)
        ImageDraw.Draw(mask).rounded_rectangle((0,0,p.width-1,p.height-1),r*S,255)
        self.im.paste(p,xy((x,y)),mask)
    def icon(self,name,x,y,sz=20,c=SUB):
        def t(a,b):return (x+a*sz/24,y+b*sz/24)
        def l(*pts):self.line([t(*p) for p in pts],c,2)
        def d(a,b,r=2,solid=False):self.dot(*t(a,b),r*sz/24,c if solid else None,c,1)
        if name=='home':
            l((2,11),(12,3),(22,11));l((5,10),(5,21),(10,21),(10,15),(14,15),(14,21),(19,21),(19,10))
        elif name=='report':
            l((5,3),(15,3),(20,8),(20,21),(5,21),(5,3));l((15,3),(15,8),(20,8));l((8,12),(17,12));l((8,16),(17,16))
        elif name=='map':
            l((3,6),(9,3),(15,6),(21,3),(21,18),(15,21),(9,18),(3,21),(3,6));l((9,3),(9,18));l((15,6),(15,21))
        elif name=='people':
            d(9,7,4);d(18,8,3);l((2,21),(2,17),(5,14),(13,14),(16,17),(16,21));l((17,14),(20,14),(22,17),(22,21))
        elif name=='shield':
            l((12,2),(21,6),(20,15),(16,20),(12,22),(8,20),(4,15),(3,6),(12,2));l((8,12),(11,15),(16,9))
        elif name=='road':
            l((4,22),(9,2));l((20,22),(15,2));l((12,4),(12,8));l((12,11),(12,15));l((12,18),(12,22))
        elif name=='grid':
            for a,b in ((3,3),(14,3),(3,14),(14,14)):l((a,b),(a+7,b),(a+7,b+7),(a,b+7),(a,b))
        elif name=='bolt':
            l((13,2),(5,13),(11,13),(10,22),(19,10),(13,10),(13,2))
        elif name=='copy':
            l((8,8),(21,8),(21,21),(8,21),(8,8));l((4,16),(3,16),(3,3),(16,3),(16,4))
        elif name=='chart':
            l((3,3),(3,21),(22,21));l((8,17),(8,12));l((13,17),(13,8));l((18,17),(18,4))
        elif name=='clock':
            d(12,12,9);l((12,6),(12,12),(16,15))
        elif name=='chev':
            l((8,5),(15,12),(8,19))
        elif name=='down':
            l((5,8),(12,15),(19,8))
        elif name=='search':
            d(10,10,6);l((15,15),(21,21))
        elif name=='plus':
            l((5,12),(19,12));l((12,5),(12,19))
        elif name=='check':
            l((4,12),(9,17),(20,6))
        elif name=='pin':
            l((12,22),(5,13),(5,8),(8,4),(12,3),(16,4),(19,8),(19,13),(12,22));d(12,10)
        elif name=='arrow':
            l((4,12),(20,12));l((14,6),(20,12),(14,18))
        elif name=='back':
            l((4,12),(20,12));l((10,6),(4,12),(10,18))
        elif name=='alert':
            l((12,3),(22,20),(2,20),(12,3));l((12,9),(12,13));d(12,17,1,True)
    def brand(self,x,y,light=False,size=36):
        self.rect(x,y,size,size,LIME,10)
        self.icon('road',x+size*.2,y+size*.2,size*.6,DARK)
        self.text(x+size+11,y+3,'Fixly',28,WHITE if light else INK,'b')
    def pill(self,x,y,copy,tone='green'):
        fg,bg={'green':(GREEN,MINT),'amber':(RUST,AMBER),'neutral':(SUB,PALE),
               'red':('#8B382F','#FAE7DF'),'blue':('#345876','#E6EEF4')}[tone]
        width=font(13,'m').getlength(copy)/S+22
        self.rect(x,y,width,26,bg,13)
        self.text(x+11,y+6,copy,13,fg,'m')
    def button(self,x,y,w,copy,style='primary',icon=None):
        fill,fg,stroke={'primary':(GREEN,WHITE,None),'outline':(WHITE,INK,LINE),
            'lime':(LIME,DARK,None),'warn':('#FAE7DF',RUST,None)}[style]
        self.rect(x,y,w,41,fill,10,stroke)
        self.text(x+w/2+(10 if icon else 0),y+13,copy,14,fg,'m','mt')
        if icon:
            half=font(14,'m').getlength(copy)/(2*S)
            self.icon(icon,x+w/2-half-12,y+12,17,fg)
    def heading(self,title,subtitle,action=None):
        self.text(270,110,title,40,INK,'b')
        self.text(271,163,subtitle,16,SUB)
        if action:
            label,width,icon=action
            self.button(1404-width,125,width,label,'primary',icon)
    def panel(self,x,y,w,h,title=None,sub=None):
        self.rect(x,y,w,h,WHITE,16,LINE)
        if title:self.text(x+22,y+21,title,20,INK,'b')
        if sub:self.text(x+22,y+51,sub,14,SUB)
    def field(self,x,y,w,label,placeholder,dropdown=False):
        self.text(x,y,label,14,INK,'m')
        self.rect(x,y+23,w,44,WHITE,9,LINE)
        self.text(x+13,y+36,placeholder,14,SUB)
        if dropdown:self.icon('down',x+w-28,y+36,16,SUB)
    def facts(self,x,y,w,rows):
        for i,(label,value) in enumerate(rows):
            yy=y+i*42
            self.text(x,yy,label,14,SUB)
            self.text(x+w,yy,value,14,INK,'m','rt')
            if i+1<len(rows):self.line([(x,yy+28),(x+w,yy+28)])
    def save(self,group,name,title):
        SCREENS.append((group,name,title,self.im))
        self.im.save(WORK/f'web-{name}.png',optimize=True)

def frame(role,section):
    admin=role=='admin'
    s=Surface()
    s.rect(0,0,234,H,DARK)
    s.brand(24,27,True)
    s.line([(23,83),(210,83)],'#365347')
    s.text(24,104,'System administration' if admin else 'Roads Department',15,WHITE,'b')
    s.text(24,128,'Fixly administration' if admin else 'Lahore · Department workspace',11,'#B4C8BC')
    for i,(label,ico) in enumerate(ADMIN if admin else DEPT):
        y=165+i*52
        active=label==section
        if active:
            s.rect(12,y,210,43,'#315644',10)
            s.rect(12,y+7,3,29,LIME,2)
        s.icon(ico,24,y+11,19,LIME if active else '#B9CDC0')
        s.text(58,y+12,label,15,WHITE if active else '#D3E0D6','m')
    s.line([(23,906),(210,906)],'#365347')
    s.rect(24,924,36,36,'#315644',10)
    s.text(42,935,'SK' if admin else 'NR',12,LIME,'b','mt')
    s.text(70,926,'Sara Khan' if admin else 'Nadia Raza',14,WHITE,'m')
    s.text(70,947,'System administrator' if admin else 'Department officer',11,'#B4C8BC')
    s.rect(234,0,1206,73,WHITE)
    s.line([(234,73),(1440,73)])
    s.text(271,28,'Administration' if admin else 'Department workspace',15,SUB,'m')
    s.icon('chev',421 if admin else 458,27,16,SUB)
    s.text(445 if admin else 483,28,section,15,INK,'b')
    s.text(1404,30,'25 Nov 2026',14,SUB,'m','rt')
    return s

def status_tone(label):
    return {
      'Pending review':'amber','Unassigned':'amber','Assigned':'blue','In progress':'blue',
      'Awaiting verification':'amber','Verified':'green','Active':'green','On duty':'green',
      'Offline':'neutral','Needs review':'amber','Escalated':'red','Medium':'amber',
      'High':'red','Online':'green','Invited':'blue','Inactive':'neutral','Routed':'green',
      'Open':'amber','Candidate':'blue','Recorded':'green','Low':'neutral','Enabled':'green',
      'Uncertain':'amber','Under review':'amber','Auto-assigned':'green',
    }.get(label,'neutral')

def table(s,x,y,w,columns,rows,title=None,search=None,filter_label=None,footer=None):
    start=y+16
    if title:
        start+=50
    if search:
        start+=51
    head=start
    rh=55
    end=head+39+rh*len(rows)
    s.panel(x,y,w,end-y+(52 if footer else 12),title)
    if search:
        cy=head-51
        s.rect(x+20,cy,277,37,WHITE,9,LINE)
        s.icon('search',x+32,cy+9,17)
        s.text(x+59,cy+11,search,14,SUB)
        if filter_label:s.button(x+w-181,cy-2,160,filter_label,'outline','down')
    s.rect(x+1,head,w-2,37,'#F0F4EF')
    for label,offset in columns:s.text(x+offset,head+11,label,13,SUB,'m')
    for i,row in enumerate(rows):
        yy=head+38+i*rh
        for j,(item,(_,offset)) in enumerate(zip(row,columns)):
            if isinstance(item,tuple):
                s.pill(x+offset,yy+13,item[0],item[1])
            elif item=='›':
                s.icon('chev',x+offset,yy+18,16)
            else:
                s.text(x+offset,yy+19,item,14,INK if j==0 else SUB,'m' if j==0 else 'r')
        s.line([(x+20,yy+rh),(x+w-21,yy+rh)])
    if footer:s.text(x+22,end+20,footer,13,SUB)
    return end

def metric(s,x,y,w,label,value,note,icon='report',strong=False):
    bg,fg,muted=(DARK,WHITE,'#C0D5C5') if strong else (WHITE,INK,SUB)
    s.rect(x,y,w,125,bg,15,None if strong else LINE)
    s.rect(x+w-54,y+17,33,33,'#315644' if strong else MINT,9)
    s.icon(icon,x+w-46,y+25,17,LIME if strong else GREEN)
    s.text(x+19,y+18,label,14,muted,'m')
    s.text(x+19,y+43,value,35,LIME if strong else INK,'b')
    s.text(x+19,y+97,note,13,muted)

def chart(s,x,y,w,h,title,subtitle,values,secondary=None,labels=('19 Nov','20 Nov','21 Nov','22 Nov','23 Nov','24 Nov','25 Nov')):
    s.panel(x,y,w,h,title,subtitle)
    x0=x+54
    y0=y+h-50
    cw=w-88
    ch=h-144
    top=max(20,((max(values+(secondary or []))+9)//10)*10)
    for i in range(5):
        yy=y0-i*ch/4
        s.line([(x0,yy),(x0+cw,yy)])
        s.text(x0-11,yy-5,f'{top*i/4:g}',11,SUB,'r','rt')
    for i,label in enumerate(labels):s.text(x0+i*cw/(len(labels)-1),y0+13,label,11,SUB,'m','mt')
    def line(values,color):
        points=[(x0+i*cw/(len(values)-1),y0-v*ch/top) for i,v in enumerate(values)]
        s.line(points,color,3)
        for xx,yy in points:s.dot(xx,yy,4,WHITE,color,2)
    if secondary:line(secondary,'#789EAF')
    line(values,TEAL)

def map_panel(s,x,y,w,h,cluster=True):
    # Draw a schematic map for the fictional report examples.
    tile=Image.new('RGB',xy((w,h)),'#E4ECE1')
    d=ImageDraw.Draw(tile)
    def pt(p):return (round(p[0]*w*S),round(p[1]*h*S))
    def road(coords_,color,width):
        d.line([pt(p) for p in coords_],color,width*S,joint='curve')
    for poly in [[(.02,.36),(.13,.29),(.20,.40),(.10,.55),(-.03,.50)],[(.56,.43),(.79,.49),(.80,.67),(.65,.77),(.51,.58)],[(.90,.17),(1,.11),(1,.47),(.91,.43)]]:
        d.polygon([pt(p) for p in poly],fill='#C6DDC3')
    for i in range(-4,12):
        off=i*.109
        road([(off-.11,-.08),(off+.24,1.08)],'#F4F6F0',5)
    for i in range(-4,13):
        off=i*.12
        road([(-.08,off+.23),(.56,off),(1.1,off-.12)],'#F4F6F0',4)
    for coords_ in [[(-.07,.25),(.22,.20),(.52,.25),(.81,.17),(1.07,.08)],[(-.03,.82),(.24,.66),(.48,.52),(.64,.41),(1.04,.32)],[(.25,-.04),(.40,.25),(.60,.56),(.69,1.04)],[(.73,-.04),(.79,.34),(.91,.71),(.96,1.04)]]:
        road(coords_,'#CAD5C8',14)
        road(coords_,'#FFFFFF',11)
    for coords_ in [[(-.05,.60),(.20,.54),(.37,.63),(.54,.72),(.80,.78),(1.06,.67)],[(.08,-.04),(.18,.29),(.26,.54),(.33,.91),(.37,1.05)]]:
        road(coords_,'#D4CEB8',14)
        road(coords_,'#F8F1D9',11)
    mask=Image.new('L',tile.size)
    ImageDraw.Draw(mask).rounded_rectangle((0,0,tile.width-1,tile.height-1),14*S,255)
    s.im.paste(tile,xy((x,y)),mask)
    for a,b,label in ((.12,.14,'Garden Town'),(.49,.39,'Model Town'),(.64,.85,'Township')):
        s.text(x+a*w,y+b*h,label,13,'#485D51','b')
    if cluster:
        s.dot(x+w*.49,y+h*.53,44,None,'#589874',2)
        for a,b,n,selected in ((.32,.29,'2',False),(.52,.52,'4',True),(.68,.28,'1',False),(.73,.70,'3',False),(.26,.73,'1',False)):
            s.dot(x+w*a,y+h*b,14,GREEN if selected else WHITE,GREEN,2)
            s.text(x+w*a,y+h*b-5,n,12,WHITE if selected else GREEN,'b','mt')
    else:
        s.dot(x+w*.52,y+h*.52,13,GREEN,WHITE,2)
        s.icon('pin',x+w*.52-8,y+h*.52-8,16,WHITE)
    s.rect(x+w-107,y+h-35,95,24,WHITE,6)
    s.text(x+w-60,y+h-28,'Illustrative map',10,SUB,'m','mt')

shared='Web access'
dept='Roads Department'
admin='System administration'
def save(s,g,n,label):s.save(g,n,label)

s=Surface()
s.rect(0,0,648,1000,DARK)
s.photo(0,0,648,560,ROAD,0,center=(.5,.55))
s.rect(0,500,648,500,DARK,0)
s.line([(62,500),(586,500)],LIME,2)
s.brand(63,569,True,44)
s.text(63,655,'From road report',48,WHITE,'b')
s.text(63,714,'to verified repair.',48,LIME,'b')
s.para(65,805,'Review incoming reports, coordinate field repairs, and verify evidence in Fixly.',445,19,'#C8DBCD',28)
s.panel(769,213,535,560)
s.text(816,263,'Sign in to Fixly',42,INK,'b')
s.para(818,323,'Use your work account to open the dashboard for your role.',416,16,SUB)
s.field(818,407,437,'Work email','you@department.gov.pk')
s.field(818,500,437,'Password','Enter your password')
s.text(1255,588,'Forgot password?',14,GREEN,'m','rt')
s.button(818,626,437,'Sign in')
s.icon('shield',818,704,17,GREEN)
s.text(845,704,'Access is set by your organization.',14,SUB)
save(s,shared,'01-web-sign-in','Web sign-in')

s=frame('dept','Overview')
s.heading('Roads Department','Review pothole reports and coordinate the field repair queue.',('Open reports',153,'arrow'))
for i,m in enumerate((('Auto-assigned','18','Routed to Roads today','report'),('Needs field assignment','7','Ready for a field employee','people'),
                      ('In progress','12','Across 3 localities','road'),('To verify','4','Repair photos attached','shield'))):
    metric(s,270+i*287,209,273,*m,strong=i==0)
chart(s,270,358,677,301,'Incoming reports','Reports received over the last 7 days',[9,12,10,16,13,18,20])
s.panel(964,358,440,301,'Maintenance hotspots','Nearby issues grouped for field planning')
map_panel(s,984,434,399,187)
s.text(987,633,'Largest active group · Model Town',13,GREEN,'m')
cols=[('Report',22),('Locality',213),('Source',411),('Received',548),('Severity',738),('Status',856),('',1077)]
table(s,270,683,1134,cols,[('FL-1043 · Pothole','Model Town','Dashcam','Today, 9:38 AM','72/100',('Auto-assigned','green'),'›'),
    ('FL-1042 · Pothole','Model Town','Photo','Today, 9:32 AM','48/100',('Field assigned','blue'),'›'),
    ('FL-1041 · Pothole','Garden Town','Dashcam','Today, 9:14 AM','65/100',('In progress','blue'),'›')],'Recent reports')
save(s,dept,'02-department-overview','Department overview')

REPORTS=[
('FL-1043 · Pothole','Model Town','Dashcam','Today, 9:38 AM','72/100',('Auto-assigned','green'),'›'),
('FL-1042 · Pothole','Model Town','Photo','Today, 9:32 AM','48/100',('Field assigned','blue'),'›'),
('FL-1041 · Pothole','Garden Town','Dashcam','Today, 9:14 AM','65/100',('In progress','blue'),'›'),
('FL-1040 · Pothole','Township','Dashcam','Today, 8:56 AM','55/100',('Auto-assigned','green'),'›'),
('FL-1039 · Pothole','Model Town','Photo','Yesterday, 5:14 PM','60/100',('Awaiting verification','amber'),'›'),
('FL-1037 · Pothole','Garden Town','Dashcam','Yesterday, 3:20 PM','42/100',('Verified','green'),'›')]
s=frame('dept','Reports')
s.heading('Reports','Track reports assigned to Roads and choose a field employee for each repair.')
table(s,270,211,1134,cols,REPORTS,'Department reports','Search reports or localities','All statuses','Showing 6 recent reports')
save(s,dept,'03-department-reports','Department report queue')

for assign in (False,True):
    s=frame('dept','Reports')
    s.heading('Pothole in Model Town','FL-1043  /  Dashcam observation')
    s.pill(1261,134,'Auto-assigned','green')
    s.panel(270,211,680,519,'Captured evidence','25 Nov 2026 at 9:38 AM · Mounted dashcam')
    s.photo(292,294,636,353,ROAD,12,center=(.5,1))
    s.icon('pin',293,673,18,GREEN)
    s.text(321,675,'Model Town, Lahore · GPS accuracy ±12 m',14,SUB)
    s.panel(970,211,434,519,'Assign field repair' if assign else 'Report status',
            'Choose an employee from the Roads Department.' if assign else 'Fixly assigned this report to Roads automatically.')
    if assign:
        s.field(992,307,390,'Field employee','Ayesha Khan · 2 open tasks',True)
        s.field(992,394,390,'Target date','26 Nov 2026')
        s.field(992,481,390,'Assignment notes (optional)','Inspect the road surface before patching.')
        s.button(992,633,390,'Assign repair')
    else:
        s.facts(992,310,390,[('AI category','Pothole'),('AI confidence','92%'),('Destination','Roads Department'),
            ('Severity score','72 / 100'),('Evidence','2 reports merged')])
        s.button(992,591,390,'Assign field repair')
        s.button(992,644,390,'View merge history','outline')
    s.panel(270,751,1134,152,'Report activity')
    s.dot(297,819,5,GREEN)
    s.text(314,811,'Auto-assigned to Roads Department',14,INK,'b')
    s.text(314,837,'9:39 AM · AI confidence 92% · Duplicate merged at 14 m · Severity increased from 56 to 72.',14,SUB)
    save(s,dept,'05-department-assignment' if assign else '04-department-report-details','Assign field repair' if assign else 'Auto-assigned report details')

s=frame('dept','Maintenance map')
s.heading('Maintenance map','Plan field work across nearby issues and inspect the reports in each group.')
s.panel(270,211,780,672,'Pothole groups','Lahore · 100 m grouping radius')
map_panel(s,290,287,739,572)
s.panel(1070,211,334,672,'Model Town group','4 separate issues in this area')
for i,(code,label,status) in enumerate((('FL-1043','Near Link Road · Severity 72/100','Auto-assigned'),('FL-1042','Block B · Severity 48/100','Assigned'),
                                        ('FL-1039','Block C · Severity 60/100','Awaiting verification'),('FL-1033','Block C · Severity 42/100','Verified'))):
    y=286+i*112
    s.text(1092,y,code,16,INK,'b')
    s.text(1092,y+25,label,14,SUB)
    s.pill(1092,y+50,status,status_tone(status))
    s.icon('chev',1364,y+30,15,SUB)
    if i<3:s.line([(1092,y+93),(1382,y+93)])
save(s,dept,'06-department-maintenance-map','Maintenance map')

s=frame('dept','Field employees')
s.heading('Field employees','See who is available and check current repair loads.')
for i,m in enumerate((('Department team','8','Field employees','people'),('On duty','6','Available for assignment','check'),('Open tasks','12','Assigned or in progress','road'))):
    metric(s,270+i*382,211,370,*m,strong=i==0)
table(s,270,361,1134,[('Employee',22),('Assigned area',265),('Open tasks',525),('Verified repairs',687),('Availability',866),('',1077)],[
    ('Ayesha Khan','Model Town','2','14',('On duty','green'),'›'),('Hamza Ali','Garden Town','3','11',('On duty','green'),'›'),
    ('Mariam Iqbal','Township','1','9',('On duty','green'),'›'),('Bilal Ahmed','Model Town','0','13',('Offline','neutral'),'›')],
    'Field roster','Search field employees','All areas','4 employees shown')
save(s,dept,'07-department-employees','Field employee roster')

s=frame('dept','Repair verification')
s.heading('Repair verification','Review submitted proof before a repair task is closed.')
table(s,270,211,1134,[('Repair task',22),('Employee',263),('Locality',468),('Proof received',685),('Status',851),('',1077)],[
  ('T-204 · Pothole repair','Ayesha Khan','Model Town','Today, 11:24 AM',('Awaiting verification','amber'),'›'),
  ('T-201 · Pothole repair','Hamza Ali','Garden Town','Today, 10:56 AM',('Awaiting verification','amber'),'›'),
  ('T-195 · Pothole repair','Mariam Iqbal','Township','Yesterday, 4:17 PM',('Awaiting verification','amber'),'›'),
  ('T-191 · Pothole repair','Bilal Ahmed','Model Town','Yesterday, 3:24 PM',('Verified','green'),'›')],
  'Repair proof queue','Search tasks or employees','All statuses','Showing 4 repairs')
save(s,dept,'08-department-verification-queue','Repair verification queue')

s=frame('dept','Repair verification')
s.heading('Verify pothole repair','T-204  /  Model Town, Lahore')
s.pill(1227,133,'Awaiting verification','amber')
for i,(label,sub,pic) in enumerate((('Before repair','Original evidence · FL-1042',ROAD),('After repair','Ayesha Khan · Submitted today at 11:24 AM',REPAIR))):
    x=270+i*574
    s.panel(x,211,560,405,label,sub)
    s.photo(x+20,289,520,306,pic,12,center=(.5,.88 if i==0 else .61))
s.panel(270,636,1134,240,'Verification decision','Compare the photos and confirm the repair is visible.')
s.field(292,717,1067,'Review note (optional)','Add feedback for the employee')
s.button(1061,806,144,'Request new photo','outline')
s.button(1215,806,145,'Verify and close',icon='check')
save(s,dept,'09-department-verify-repair','Compare and verify repair evidence')

def management(title,section,subtitle,columns,rows,search,fil,action=None,footer=None):
    s=frame('admin',section)
    s.heading(title,subtitle,action)
    table(s,270,211,1134,columns,rows,title,search,fil,footer or f'{len(rows)} records shown')
    return s

s=frame('admin','Overview')
s.heading('System overview','Monitor department activity, review exceptions, and track resolution.',('View analytics',156,'chart'))
for i,m in enumerate((('Open complaints','142','Across 4 active departments','report'),('AI reviews pending','18','Confidence at or below 45%','bolt'),
                      ('Automatic merges','9','Same issue within 100 m','copy'),('Escalations','6','3 need action today','alert'))):
    metric(s,270+i*287,209,273,*m,strong=i==0)
chart(s,270,358,677,310,'Reports received','Daily volume across all departments',[47,53,46,61,66,74,67],[28,33,27,41,44,49,42])
s.panel(966,358,438,310,'Review and merge activity','Review pending items and see automatic merges')
for i,(label,count,ico,copy) in enumerate((('AI reviews pending','18','bolt','Two approvals required'),('Automatic merges','9','copy','See score increases'),
                                             ('Escalated complaints','6','alert','Review overdue or disputed cases'))):
    y=443+i*70
    s.rect(989,y,34,34,MINT,8)
    s.icon(ico,997,y+8,18,GREEN)
    s.text(1039,y,label,15,INK,'b')
    s.text(1039,y+23,copy,13,SUB)
    s.text(1354,y+9,count,17,GREEN,'b','rt')
    s.icon('chev',1367,y+8,15)
table(s,270,694,1134,[('Department',22),('Open',343),('In progress',535),('Verified this week',733),('Status',930),('',1077)],[
  ('Roads Department','51','12','24',('Active','green'),'›'),('Sanitation','36','15','19',('Active','green'),'›'),
  ('Street Lighting','29','10','15',('Active','green'),'›')],'Department activity')
save(s,admin,'10-admin-overview','System administrator overview')

s=management('Departments','Departments','Manage which departments receive and handle Fixly reports.',
    [('Department',22),('Service',272),('Localities',516),('Staff',672),('Status',883),('',1077)],[
    ('Roads Department','Road damage','8','11',('Active','green'),'›'),('Sanitation','Waste and dumping','8','14',('Active','green'),'›'),
    ('Street Lighting','Streetlights','6','9',('Active','green'),'›'),('Drainage','Blocked drains','6','8',('Active','green'),'›')],
    'Search departments','All statuses',('Add department',166,'plus'))
save(s,admin,'11-admin-departments','Department management')

s=management('Staff & access','Staff & access','Manage staff accounts, department scopes, and role permissions.',
    [('Staff member',22),('Email',215),('Role',481),('Department',695),('Access',922),('',1077)],[
    ('Nadia Raza','nadia@example.com','Department officer','Roads Department',('Active','green'),'›'),
    ('Ayesha Khan','ayesha@example.com','Field employee','Roads Department',('Active','green'),'›'),
    ('Hamza Ali','hamza@example.com','Field employee','Roads Department',('Active','green'),'›'),
    ('Zain Malik','zain@example.com','Department officer','Sanitation',('Invited','blue'),'›'),
    ('Sara Khan','sara@example.com','System administrator','All departments',('Active','green'),'›')],
    'Search staff by name or email','All roles',('Invite staff',132,'plus'))
save(s,admin,'12-admin-staff-access','Staff and role permissions')

s=frame('admin','Staff & access')
s.heading('Edit staff access','Ayesha Khan  /  ayesha@example.com')
s.panel(270,211,620,491,'Account permissions','Choose the role and department for this account.')
s.field(292,310,576,'Role','Field employee',True)
s.field(292,411,576,'Department','Roads Department',True)
s.field(292,512,576,'Account status','Active',True)
s.button(728,632,140,'Save changes')
s.panel(910,211,494,309,'Permissions preview','Field employee · Roads Department')
for i,copy in enumerate(('View assigned department tasks','Update progress on assigned repairs','Submit required photographic repair proof')):
    y=298+i*47
    s.icon('check',934,y,18,GREEN)
    s.text(964,y+2,copy,15,INK)
save(s,admin,'13-admin-edit-access','Edit staff access')

s=management('Locality routing','Locality routing','Send reports to the right department using the locality and issue category.',
    [('Locality',22),('Issue category',241),('Destination',493),('Rule status',771),('Priority',946),('',1077)],[
    ('Model Town','Pothole','Roads Department',('Enabled','green'),'1','›'),
    ('Garden Town','Pothole','Roads Department',('Enabled','green'),'1','›'),
    ('Township','Streetlight fault','Street Lighting',('Enabled','green'),'1','›'),
    ('Model Town','Illegal dumping','Sanitation',('Enabled','green'),'1','›'),
    ('Garden Town','Blocked drain','Drainage',('Enabled','green'),'2','›')],
    'Search localities or departments','All categories',('Add routing rule',161,'plus'))
save(s,admin,'14-admin-locality-routing','Locality-to-department routing')

s=frame('admin','AI review')
s.heading('AI review','Above 45%: automatic department assignment. At 45% or below: two approvals required.')
metric(s,270,210,365,'First review','11','First decision pending','report',True)
metric(s,654,210,365,'Second review','7','First decision recorded','shield')
metric(s,1038,210,366,'Auto-assigned today','42','AI confidence above 45%','bolt')
table(s,270,361,1134,[('Observation',22),('AI suggestion',257),('Confidence',460),('Reviews',625),('Routing status',775),('',1077)],[
    ('OBS-2180','Pothole','38%','0 of 2',('First review needed','amber'),'›'),
    ('OBS-2179','Pothole','42%','1 of 2',('Second review needed','amber'),'›'),
    ('OBS-2172','Pothole','45%','0 of 2',('First review needed','amber'),'›'),
    ('OBS-2169','Pothole','92%','Automatic',('Assigned to Roads','green'),'›')],
    'Observations','Search observations','All review stages','4 observations shown')
save(s,admin,'15-admin-ai-review-queue','AI review and automatic assignment')

for review in (1,2):
    first=review==1
    code='OBS-2180' if first else 'OBS-2179'
    confidence='38%' if first else '42%'
    s=frame('admin','AI review')
    s.heading('First AI review' if first else 'Second AI review',code+('  /  Pothole · Model Town, Lahore' if first else '  /  Pothole · Garden Town, Lahore'))
    s.pill(1257,133,'Review '+str(review)+' of 2','amber')
    s.panel(270,211,684,590,'Observation evidence','Dashcam · 25 Nov 2026')
    s.photo(292,293,640,401,ROAD,13,center=(.5,.87))
    s.rect(536,560,182,73,None,4,LIME,2)
    s.rect(536,538,121,22,LIME,4)
    s.text(544,543,'Pothole · '+confidence,12,DARK,'b')
    s.icon('pin',292,721,18,GREEN)
    s.text(320,724,'Approximate phone GPS · ±16 m',14,SUB)
    s.panel(974,211,430,590,'Review decision','Detections at or below 45% require two approvals.')
    s.facts(996,302,386,[('AI confidence',confidence),('First review','Pending' if first else 'Approved'),
          ('Second review','Awaiting first review' if first else 'Pending'),('Department when approved','Roads Department')])
    s.button(996,515,386,'Approve and send to second review' if first else 'Approve and assign to Roads')
    s.button(996,569,386,'Reject and send to second review' if first else 'Reject observation','warn')
    s.para(996,635,'The report stays in review until the second decision is recorded.' if first else
           'Once both approvals are recorded, Fixly assigns the report to Roads.',386,14,SUB)
    save(s,admin,'16-admin-ai-first-review' if first else '17-admin-ai-second-review','First AI review' if first else 'Second AI review')

s=management('Merge history','Merge history','Fixly automatically merges duplicate reports of the same issue within 100 m and raises the severity score.',
    [('Issue',22),('Duplicate merged',224),('Locality',437),('Distance',632),('Severity before and after',769),('',1077)],[
    ('FL-1043','FL-1036','Model Town','14 m','56 → 72 / 100','›'),
    ('FL-1040','FL-1028','Township','22 m','41 → 55 / 100','›'),
    ('FL-1034','FL-1022','Garden Town','37 m','32 → 46 / 100','›')],
    'Search merged reports','All localities',footer='3 automatic merges shown')
save(s,admin,'18-admin-merge-history','Automatic merge history')

s=frame('admin','Merge history')
s.heading('Automatic merge details','FL-1043  /  Pothole · Model Town, Lahore')
s.pill(1254,133,'Auto-merged','green')
for i,(code,caption,center) in enumerate((('FL-1043','Issue record · 25 Nov · Dashcam',(.5,.85)),('FL-1036','Duplicate report · 24 Nov · Photo',(.65,1)))):
    x=270+i*574
    s.panel(x,211,560,414,code,caption)
    s.photo(x+20,286,520,282,ROAD if i==0 else ROAD.crop((402,440,1140,1030)),12,center=center)
    s.text(x+22,587,'Pothole · Approximate GPS ±'+('12' if i==0 else '9')+' m',14,SUB)
s.panel(270,646,1134,190,'Merge result','Fixly matched these reports to the same pothole. The capture locations were 14 m apart.')
s.facts(292,723,620,[('Issue after merge','FL-1043 · 2 reports'),('Severity score','56 → 72 / 100')])
s.pill(1128,727,'Visible to citizens','green')
save(s,admin,'19-admin-merge-details','Merged issue and severity increase')

s=frame('admin','Complaints')
s.heading('Complaints & escalations','Track complaints across departments and review cases needing action.')
s.pill(270,206,'All complaints', 'neutral')
s.pill(392,206,'Escalated · 6','red')
table(s,270,250,1134,[('Complaint',22),('Department',256),('Reason',531),('Age',807),('Status',900),('',1077)],[
    ('FL-1013 · Pothole','Roads Department','Repair overdue','6 days',('Escalated','red'),'›'),
    ('FL-0995 · Blocked drain','Drainage','Reported flooding','4 days',('Escalated','red'),'›'),
    ('FL-0991 · Streetlight','Street Lighting','Repair disputed','3 days',('Escalated','red'),'›'),
    ('FL-0978 · Dumping','Sanitation','Awaiting reassignment','2 days',('Under review','amber'),'›')],
    'Escalated complaints','Search complaints','All departments','4 escalations shown')
save(s,admin,'20-admin-complaints-escalations','Complaints and escalation queue')

s=frame('admin','Complaints')
s.heading('Review escalation','FL-1013  /  Pothole · Model Town, Lahore')
s.pill(1290,133,'Escalated','red')
s.panel(270,211,686,550,'Case activity','Roads Department · Repair overdue by 2 days')
for i,(title,desc) in enumerate((('Escalated to administration','25 Nov · Repair is past its target date.'),
    ('Target repair date passed','23 Nov · The task is still in progress.'),('Repair assigned','21 Nov · Assigned to the Roads Department field team.'),
    ('Complaint accepted','19 Nov · Report and approximate location verified.'))):
    y=310+i*89
    s.dot(301,y+9,5,GREEN)
    s.text(319,y,title,16,INK,'b')
    s.text(319,y+28,desc,14,SUB)
    if i<3:s.line([(301,y+17),(301,y+78)],LINE,2)
s.panel(976,211,428,550,'Escalation decision','Set ownership and record the action taken.')
s.field(998,310,384,'Owning department','Roads Department',True)
s.field(998,399,384,'Action','Request a revised repair date',True)
s.field(998,488,384,'Note','Add context for the department')
s.button(998,627,384,'Save escalation action')
save(s,admin,'21-admin-escalation-detail','Escalation detail and action')

s=frame('admin','Analytics')
s.heading('System analytics','Track reporting, repair throughput, and department response times.')
s.button(1236,123,168,'Last 7 days','outline','down')
for i,m in enumerate((('Reports received','414','All report sources','report'),('Repairs verified','261','Confirmed by departments','shield'),
                      ('Median response','1.8 d','From acceptance to assignment','clock'),('Dashcam share','64%','Of incoming reports','road'))):
    metric(s,270+i*287,209,273,*m,strong=i==0)
chart(s,270,360,724,369,'Reports and repairs','Daily admissions and verified closures',[47,53,46,61,66,74,67],[28,33,27,41,44,49,39])
s.dot(309,708,4,TEAL)
s.text(321,702,'Reports received',12,SUB)
s.dot(441,708,4,'#789EAF')
s.text(453,702,'Repairs verified',12,SUB)
s.panel(1014,360,390,369,'Verified repairs','By department · last 7 days')
for i,(name,val,color) in enumerate((('Roads Department',102,GREEN),('Sanitation',69,TEAL),('Street Lighting',56,'#619077'),('Drainage',34,'#769B82'))):
    y=447+i*63
    s.text(1036,y,name,14,INK,'m')
    s.text(1381,y,val,14,SUB,'b','rt')
    s.rect(1036,y+25,345,9,PALE,4)
    s.rect(1036,y+25,345*val/110,9,color,4)
s.panel(270,753,1134,132,'Reporting sources')
s.rect(292,815,1087,14,'#CDDCCF',7)
s.rect(292,815,696,14,GREEN,7)
s.text(292,844,'Dashcam · 64%',14,GREEN,'b')
s.text(1379,844,'Photo · 36%',14,SUB,'m','rt')
save(s,admin,'22-admin-analytics','System-wide analytics')

s=management('Audit log','Audit log','Review recorded account, routing, and complaint changes.',
    [('Event',22),('Actor',323),('Target',524),('Time',765),('Result',948),('',1077)],[
    ('Repair verified','Nadia Raza','Task T-191','25 Nov · 11:48 AM',('Recorded','green'),'›'),
    ('Routing rule updated','Sara Khan','Model Town · Pothole','25 Nov · 10:22 AM',('Recorded','green'),'›'),
    ('Auto-assigned to department','System','Report FL-1043','25 Nov · 9:39 AM',('Recorded','green'),'›'),
    ('Duplicate automatically merged','System','FL-1036 → FL-1043','25 Nov · 9:39 AM',('Recorded','green'),'›'),
    ('Staff invitation sent','Sara Khan','Zain Malik','25 Nov · 9:04 AM',('Recorded','green'),'›'),
    ('Complaint escalated','System','Report FL-1013','25 Nov · 8:00 AM',('Recorded','green'),'›')],
    'Search actors or events','All event types')
save(s,admin,'23-admin-audit-log','Audit log')

groups=[shared,dept,admin]
with ZipFile(OUT/'Fixly-Web-Dashboard-PNGs-v2.zip','w',ZIP_DEFLATED,compresslevel=4) as z:
    for group,name,title,img in SCREENS:
        folder=f'{groups.index(group)+1:02} {group}'
        z.write(WORK/f'web-{name}.png',f'{folder}/{name}.png')

def label(d,x,y,copy,size=15,color=INK,bold=False):
    d.text((x,y),copy,fill=color,font=font(size,'b' if bold else 'r',1),anchor='lt')

def thumb(im,img,x,y,w,h,r=14):
    pic=img.resize((w,h),Image.Resampling.LANCZOS)
    mask=Image.new('L',(w,h))
    ImageDraw.Draw(mask).rounded_rectangle((0,0,w-1,h-1),r,fill=255)
    im.paste(pic,(x,y),mask)

def board_header(d,w,title,subtitle):
    d.rectangle((0,0,w,128),DARK)
    d.rounded_rectangle((42,38,96,92),14,fill=LIME)
    for point in ((56,79,63,51),(82,79,75,51),(69,52,69,58),(69,62,69,68),(69,72,69,78)):
        d.line(point,fill=DARK,width=3)
    label(d,113,37,'Fixly',42,WHITE,True)
    label(d,252,48,title,24,WHITE,True)
    label(d,254,83,subtitle,15,'#C8DBCD')

cover=Image.new('RGB',(1600,772),'#E8EFE6')
d=ImageDraw.Draw(cover)
board_header(d,1600,'Web dashboards','Department operations and system administration')
for x,i in ((42,1),(814,9)):
    _,_,name,img=SCREENS[i]
    thumb(cover,img,x,179,744,517)
    label(d,x,145,name,23,INK,True)
cover.save(OUT/'Fixly-Web-Dashboards-Preview-v2.png',optimize=True)

cols=3
tw,th,dx,dy=480,333,502,382
w=2*42+cols*tw+(cols-1)*22
h=128+45+sum(65+((sum(g==group for g,_,_,_ in SCREENS)+2)//3)*dy for group in groups)+28
gallery=Image.new('RGB',(w,h),'#E8EFE6')
d=ImageDraw.Draw(gallery)
board_header(d,w,'Web dashboard gallery',f'{len(SCREENS)} PNG mockups  /  Staff access, department operations and administration')
top=153
for group in groups:
    label(d,42,top,group,26,INK,True)
    d.line((42,top+39,w-42,top+39),fill='#BCCBC0',width=1)
    subset=[(name,title,img) for g,name,title,img in SCREENS if g==group]
    for i,(name,title,img) in enumerate(subset):
        x=42+(i%cols)*dx
        y=top+55+(i//cols)*dy
        thumb(gallery,img,x,y,tw,th)
        label(d,x,y+th+10,name[:2],15,GREEN,True)
        label(d,x+28,y+th+8,title,17,INK,True)
    top+=65+((len(subset)+2)//3)*dy
gallery.save(OUT/'Fixly-Web-Dashboard-Gallery-v2.png',optimize=True)
print(f'Created {len(SCREENS)} desktop PNGs at {W*S} × {H*S}')
