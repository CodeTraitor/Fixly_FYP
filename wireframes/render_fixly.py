from pathlib import Path
from functools import lru_cache
from zipfile import ZipFile, ZIP_DEFLATED
from PIL import Image, ImageDraw, ImageFont, ImageOps

OUT=Path('outputs')
WORK=Path('work/revised-screens')
WORK.mkdir(exist_ok=True)
S=3
W,H=400,880
PAPER='#F5F7F2'
WHITE='#FFFFFF'
INK='#13251E'
SUB='#52625A'
LINE='#DEE6DE'
GREEN='#215A42'
DARK='#142C24'
LIME='#D8F780'
MINT='#E6F2E5'
AMBER='#F7EBCF'
RUST='#803E24'
STATUS='#A9E2BD'
SCREENS=[]
FONTS=Path('C:/Windows/Fonts')
GEN=Path('C:/Users/mkdm490/.codex/generated_images/01a213aa-26d9-7c92-bc50-ed5ee49b0b3f')
road=Image.open(GEN/'exec-61c3781c-3413-4f83-8260-275bfa5f0b97.png').convert('RGB')
others=[p for p in GEN.glob('*.png') if p.name!='exec-61c3781c-3413-4f83-8260-275bfa5f0b97.png']
repair=Image.open(max(others,key=lambda p:p.stat().st_mtime)).convert('RGB') if others else None

@lru_cache
def font(size,weight='regular',scale=S):
    names={'regular':'segoeui.ttf','medium':'seguisb.ttf','bold':'segoeuib.ttf','display':'bahnschrift.ttf'}
    path=FONTS/names[weight]
    if not path.exists():
        path=FONTS/'segoeuib.ttf'
    return ImageFont.truetype(str(path),size*scale)

def coords(p):
    return tuple(round(v*S) for v in p)

class Screen:
    def __init__(self,bg=PAPER):
        self.im=Image.new('RGB',(W*S,H*S),bg)
        self.d=ImageDraw.Draw(self.im)
    def rect(self,x,y,w,h,fill,r=0,outline=None,sw=1):
        box=coords((x,y,x+w,y+h))
        if r:
            self.d.rounded_rectangle(box,r*S,fill,outline,width=sw*S)
        else:
            self.d.rectangle(box,fill,outline,width=sw*S)
    def line(self,points,fill=INK,width=2):
        self.d.line([coords(p) for p in points],fill,width*S,joint='curve')
    def ellipse(self,x,y,w,h,fill=None,outline=None,sw=1):
        self.d.ellipse(coords((x,y,x+w,y+h)),fill,outline,width=sw*S)
    def text(self,x,y,label,size=15,fill=INK,weight='regular',anchor='lt'):
        self.d.text(coords((x,y)),label,font=font(size,weight),fill=fill,anchor=anchor)
    def para(self,x,y,label,width=348,size=15,fill=SUB,leading=23,weight='regular'):
        line=''
        for word in label.split():
            new=(line+' '+word).strip()
            if line and font(size,weight).getlength(new)>width*S:
                self.text(x,y,line,size,fill,weight)
                y+=leading
                line=word
            else:
                line=new
        self.text(x,y,line,size,fill,weight)
        return y+leading
    def pic(self,x,y,w,h,source=road,r=20,center=(.5,.68)):
        if source is None:
            return
        p=ImageOps.fit(source,coords((w,h)),Image.Resampling.LANCZOS,centering=center)
        mask=Image.new('L',p.size)
        ImageDraw.Draw(mask).rounded_rectangle((0,0,p.width-1,p.height-1),r*S,fill=255)
        self.im.paste(p,coords((x,y)),mask)
    def dim(self,opacity=127):
        self.im.paste(Image.new('RGB',self.im.size,'#111914'),(0,0),Image.new('L',self.im.size,opacity))
    def icon(self,name,x,y,size=24,c=INK):
        def t(a,b): return (x+a*size/24,y+b*size/24)
        def l(*pts): self.line([t(*p) for p in pts],c,2)
        def e(a,b,w,h,fill=None): self.ellipse(*t(a,b),w*size/24,h*size/24,fill,c)
        if name=='road':
            l((4,22),(9,2)); l((20,22),(15,2)); l((12,4),(12,8)); l((12,11),(12,15)); l((12,18),(12,22))
        elif name=='camera':
            l((3,7),(7,7),(9,4),(15,4),(17,7),(21,7),(21,20),(3,20),(3,7)); e(8,9,8,8)
        elif name=='image':
            l((3,3),(21,3),(21,21),(3,21),(3,3)); l((3,17),(9,11),(14,16),(17,13),(21,17)); e(14,6,3,3,c)
        elif name=='pin':
            l((12,22),(5,13),(5,8),(8,4),(12,3),(16,4),(19,8),(19,13),(12,22)); e(10,8,4,4)
        elif name=='back':
            l((15,5),(8,12),(15,19)); l((8,12),(21,12))
        elif name=='chevron':
            l((9,5),(16,12),(9,19))
        elif name=='check':
            l((4,12),(9,17),(20,6))
        elif name=='home':
            l((2,11),(12,3),(22,11)); l((5,10),(5,21),(10,21),(10,15),(14,15),(14,21),(19,21),(19,10))
        elif name=='report':
            l((5,3),(15,3),(20,8),(20,21),(5,21),(5,3)); l((15,3),(15,8),(20,8)); l((8,12),(17,12)); l((8,16),(17,16))
        elif name=='user':
            e(8,3,8,8); l((4,21),(4,17),(7,14),(17,14),(20,17),(20,21))
        elif name=='task':
            l((8,5),(4,5),(4,22),(20,22),(20,5),(16,5)); l((8,3),(16,3),(16,8),(8,8),(8,3)); l((8,15),(11,18),(17,12))
        elif name=='cloud':
            l((6,18),(3,16),(3,12),(5,9),(8,9),(10,5),(15,5),(18,9),(21,10),(22,14),(20,18),(6,18))
        elif name=='alert':
            l((12,3),(22,20),(2,20),(12,3)); l((12,9),(12,13)); e(11.5,16,1,1,c)
        elif name=='clock':
            e(3,3,18,18); l((12,7),(12,13),(16,15))
        elif name=='eye':
            l((2,12),(7,7),(12,6),(17,7),(22,12),(17,17),(12,18),(7,17),(2,12)); e(9,9,6,6)
        elif name=='close':
            l((5,5),(19,19)); l((5,19),(19,5))
        elif name=='shield':
            l((12,2),(21,6),(20,15),(16,20),(12,22),(8,20),(4,15),(3,6),(12,2)); l((8,12),(11,15),(16,9))
        elif name=='stop':
            a,b=t(6,6); self.rect(a,b,size/2,size/2,c,2)
        elif name=='bolt':
            l((13,2),(5,13),(11,13),(10,22),(19,10),(13,10),(13,2))
        elif name=='plus':
            l((5,12),(19,12)); l((12,5),(12,19))
        elif name=='help':
            e(3,3,18,18); l((9,9),(10,7),(14,7),(16,9),(15,11),(12,13),(12,14)); e(11.5,17,1,1,c)
    def status(self,dark=False):
        c=WHITE if dark else INK
        self.text(25,17,'9:41',13,c,'bold')
        for i,h in enumerate((4,6,9,12)):
            self.rect(326+i*4,29-h,2,h,c,1)
        for r in (13,8,3):
            self.d.arc(coords((345+(13-r)/2,20+(13-r)/2,345+(13+r)/2,20+(13+r)/2)),220,320,fill=c,width=S)
        self.rect(365,19,16,9,None,2,c)
        self.rect(367,21,11,5,c,1)
        self.rect(382,22,1,3,c)
    def gesture(self,dark=False):
        self.rect(149,865,102,4,'#DAE9E0' if dark else '#29362F',2)
    def button(self,y,label,kind='primary',x=24,w=352,icon=None):
        bg,fg,outline={'primary':(GREEN,WHITE,None),'lime':(LIME,DARK,None),'secondary':(WHITE,INK,LINE),'ghost':(PAPER,GREEN,None),'danger':('#FCEEE7',RUST,None),'disabled':('#E3E9E3','#58655E',None),'dark':(DARK,WHITE,None)}[kind]
        self.rect(x,y,w,52,bg,16,outline)
        self.text(x+w/2+(9 if icon else 0),y+18,label,15,fg,'bold','mt')
        if icon:
            tw=font(15,'bold').getlength(label)/S
            self.icon(icon,x+w/2-tw/2-20,y+16,19,fg)
    def chip(self,x,y,label,bg=MINT,fg=GREEN):
        w=int(font(12,'bold').getlength(label)/S)+24
        self.rect(x,y,w,26,bg,13)
        self.text(x+12,y+7,label,12,fg,'bold')
        return w
    def brand(self,x,y,dark=False,large=False):
        size=76 if large else 34
        self.rect(x,y,size,size,LIME,21 if large else 10)
        self.icon('road',x+size*.22,y+size*.19,size*.56,DARK)
        self.text(x+size+11,y+(11 if large else 4),'Fixly',50 if large else 25,WHITE if dark else INK,'bold')
    def header(self,label=None,back=True,dark=False):
        fg=WHITE if dark else INK
        if back:
            self.rect(24,50,42,42,'#25463A' if dark else WHITE,13,None if dark else LINE)
            self.icon('back',32,59,23,fg)
        if label: self.text(80 if back else 24,63,label,17,fg,'bold')
    def title(self,y,title,subtitle=None):
        self.text(24,y,title,34,INK,'bold')
        if subtitle: self.para(24,y+48,subtitle,350)
    def nav(self,selected,employee=False):
        self.rect(0,781,400,99,WHITE)
        self.line([(0,781),(400,781)],LINE,1)
        items=[('Tasks','task'),('Account','user')] if employee else [('Home','home'),('Reports','report'),('Account','user')]
        for i,(label,ico) in enumerate(items):
            x=(i+.5)*W/len(items)
            if label==selected:
                self.rect(x-25,793,50,31,MINT,15)
            self.icon(ico,x-11,798,22,GREEN if label==selected else SUB)
            self.text(x,833,label,12,GREEN if label==selected else SUB,'bold','mt')
        self.gesture()
    def field(self,y,label,value,eye=False):
        self.text(24,y,label,14,INK,'bold')
        self.rect(24,y+24,352,51,WHITE,13,LINE)
        self.text(38,y+41,value,15,SUB)
        if eye: self.icon('eye',340,y+38,21,SUB)
    def row(self,y,title,sub=None,ico='report',right='chevron',bg=WHITE):
        self.rect(24,y,352,68,bg,16,LINE if bg==WHITE else None)
        self.rect(36,y+13,40,40,MINT,12)
        self.icon(ico,45,y+22,22,GREEN)
        self.text(89,y+(14 if sub else 26),title,15,INK,'bold')
        if sub: self.text(89,y+36,sub,12,SUB)
        if right: self.icon(right,337,y+23,21,SUB)
    def info(self,y,title,body,icon='alert',fill=AMBER):
        self.rect(24,y,352,80,fill,16)
        self.icon(icon,38,y+16,22,RUST if fill==AMBER else GREEN)
        self.text(71,y+14,title,14,INK,'bold')
        self.para(71,y+36,body,285,13,SUB,18)
    def save(self,group,name,label):
        SCREENS.append((group,name,label,self.im))
        self.im.save(WORK/f'{name}.png',optimize=True)

def page(label=None,dark=False,back=True):
    s=Screen(DARK if dark else PAPER)
    s.status(dark)
    s.gesture(dark)
    if label: s.header(label,back,dark)
    return s

def save(s,group,n,label):
    s.save(group,n,label)

s=page(dark=True)
s.pic(0,0,400,880,road,0,center=(.49,.62))
s.dim(168)
s.rect(0,521,400,359,DARK,0)
s.line([(24,521),(376,521)],LIME,2)
s.status(True)
s.gesture(True)
s.brand(24,558,True,True)
s.text(24,660,'Civic reporting,',40,WHITE,'bold')
s.text(24,709,'on the road.',40,LIME,'bold')
s.rect(24,799,352,4,'#416052',2)
s.rect(24,799,125,4,LIME,2)
save(s,'Shared access','01-splash','Splash')

for signup in (False,True):
    for employee in (False,True):
        s=page()
        s.brand(24,61)
        s.title(124,'Create your account' if signup else 'Sign in to Fixly',
                'Join Fixly to report issues or complete assigned repairs.' if signup else 'Use your Fixly account to continue.')
        if signup:
            for i,label in enumerate(('Citizen','Field employee')):
                x=24+176*i
                active=employee==bool(i)
                s.rect(x,223,170,42,MINT if active else WHITE,12,GREEN if active else LINE)
                s.text(x+85,236,label,14,GREEN if active else SUB,'bold','mt')
            s.field(292,'Full name','Enter your full name')
            s.field(382,'Email address','you@example.com')
            s.field(472,'Password','Create a password',True)
            if employee:
                s.field(562,'Employee invite code','Enter your department code')
                s.button(666,'Create employee account')
            else:
                s.button(601,'Create citizen account')
            s.text(200,751,'Already registered?  Sign in',15,GREEN,'bold','mt')
            save(s,'Shared access','04-employee-sign-up' if employee else '03-citizen-sign-up','Employee sign-up' if employee else 'Citizen sign-up')
        else:
            s.field(233,'Email address','you@example.com')
            s.field(324,'Password','Enter your password',True)
            s.text(376,422,'Forgot password?',14,GREEN,'bold','rt')
            s.button(463,'Sign in')
            s.text(200,542,'New to Fixly?  Create an account',15,GREEN,'bold','mt')
            s.info(680,'One sign-in for both roles','Fixly opens the home or tasks screen for your account.','shield',MINT)
            save(s,'Shared access','02-sign-in','Sign-in')
            break

s=page('Reset password')
s.title(126,'Reset password','Enter your account email to receive a reset link.')
s.field(238,'Email address','you@example.com')
s.button(346,'Send reset link')
save(s,'Shared access','05-reset-password','Reset password')

def home():
    s=page()
    s.brand(24,53)
    s.text(24,111,'Make your city',42,INK,'bold')
    s.text(24,159,'better',42,GREEN,'bold')
    s.para(24,224,'Help your city find potholes as you drive.',350)
    s.rect(24,268,352,321,DARK,24)
    s.pic(24,268,352,150,road,24,center=(.5,1))
    s.rect(24,395,352,24,DARK)
    s.rect(40,283,43,43,LIME,12)
    s.icon('road',51,292,22,DARK)
    s.text(42,425,'Dashcam',25,WHITE,'bold')
    s.para(42,464,'Automatically detect and save potholes with GPS.',302,14,'#D1E2D6',19)
    s.button(518,'Start dashcam','lime',42,316,'road')
    s.text(24,616,'Report with a photo',16,INK,'bold')
    for i,(label,ico) in enumerate((('Use camera','camera'),('Upload photo','image'))):
        x=24+i*179
        s.rect(x,651,173,93,WHITE,16,LINE)
        s.icon(ico,x+15,665,24,GREEN)
        s.text(x+15,704,label,15,INK,'bold')
        s.icon('chevron',x+141,702,19,SUB)
    s.nav('Home')
    return s

save(home(),'Citizen home and permissions','06-citizen-home','Citizen home')

for location in (False,True):
    s=home()
    s.dim(145)
    s.rect(30,272,340,333 if location else 290,'#EEF0E9',29)
    s.icon('pin' if location else 'camera',188,297,24,GREEN)
    prompt='Allow Fixly to access this device’s location?' if location else 'Allow Fixly to take pictures and record video?'
    s.para(62,343,prompt,280,20,INK,27,'bold')
    if location:
        s.rect(58,411,132,38,MINT,13,GREEN)
        s.rect(207,411,132,38,WHITE,13,LINE)
        s.text(124,423,'Precise',13,GREEN,'bold','mt')
        s.text(273,423,'Approximate',13,SUB,'bold','mt')
    start=463 if location else 419
    for i,copy in enumerate(('While using the app','Only this time','Don’t allow')):
        s.text(200,start+i*42,copy,15,GREEN if i<2 else INK,'bold','mt')
    save(s,'Citizen home and permissions','08-location-permission' if location else '07-camera-permission','Location permission' if location else 'Camera permission')

s=page('Dashcam setup')
s.title(126,'Access needed','Enable camera and location to capture potholes with an approximate GPS position.')
s.row(249,'Camera','Access denied','camera',None)
s.row(331,'Location','Access denied','pin',None)
s.button(461,'Open Android settings')
s.button(523,'Back to home','secondary')
save(s,'Citizen home and permissions','09-permission-recovery','Permission recovery')

for mode in ('ready','gps','offline','error'):
    s=page('Dashcam setup')
    s.title(119,'Ready to drive' if mode in ('ready','offline') else ('Waiting for GPS' if mode=='gps' else 'Dashcam unavailable'))
    s.pic(24,182,352,220)
    s.rect(37,195,108,25,DARK,12)
    s.text(91,202,'Camera preview',11,WHITE,'bold','mt')
    s.row(421,'Camera','Ready' if mode!='error' else 'Camera unavailable','camera',None)
    s.row(501,'Location','Getting a GPS fix' if mode=='gps' else 'Approximate location ready','pin',None)
    if mode=='gps':
        s.info(587,'Looking for a GPS signal','Keep Fixly open. Start when your location is ready.','pin',MINT)
    elif mode=='offline':
        s.info(587,'You’re offline','Reports will be saved here and sync automatically when the connection returns.','cloud')
    elif mode=='error':
        s.info(587,'Camera could not start','Close other apps using the camera and try again.')
    else:
        s.info(587,'Start while parked','Mount your phone securely and keep Fixly open during the session.','shield',MINT)
    s.button(719,'Try again' if mode=='error' else 'Start detection','disabled' if mode=='gps' else 'primary',icon=None if mode in ('gps','error') else 'road')
    labels={'ready':('10-dashcam-ready','Dashcam setup'),'gps':('11-dashcam-waiting-gps','Waiting for GPS'),'offline':('12-dashcam-offline-ready','Dashcam setup offline'),'error':('16-dashcam-error','Dashcam error')}
    save(s,'Automatic dashcam',*labels[mode])

for offline in (False,True):
    s=page(dark=True)
    s.text(24,59,'Dashcam',22,WHITE,'bold')
    s.ellipse(317,64,8,8,'#FF9B7D')
    s.text(331,62,'LIVE',12,WHITE,'bold')
    s.text(24,119,'Detecting potholes',32,WHITE,'bold')
    s.text(24,165,'Hands-free session active',14,'#D1E2D6')
    s.pic(24,203,352,294,road,20,center=(.5,.57))
    s.rect(37,215,75,25,DARK,12)
    s.text(75,222,'05:42',11,WHITE,'bold','mt')
    s.rect(165,408,78,34,None,4,LIME,2)
    s.rect(165,389,63,19,LIME,4)
    s.text(171,393,'Pothole',10,DARK,'bold')
    for i,(num,label) in enumerate((('2','Detections'),(('2' if offline else '0'),'In queue'))):
        x=24+180*i
        s.rect(x,514,172,82,'#223F33',16)
        s.text(x+15,526,num,29,LIME,'bold')
        s.text(x+15,566,label,13,WHITE)
    s.icon('pin',25,621,19,STATUS)
    s.text(51,624,'GPS active',13,STATUS,'bold')
    s.icon('cloud',169,621,19,'#F3D19A' if offline else STATUS)
    s.text(195,624,'Offline · saving on device' if offline else 'Sync connected',13,'#F3D19A' if offline else STATUS,'bold')
    s.button(722,'End session','lime',icon='stop')
    s.text(200,794,'Use controls only while parked.',13,'#DAE7DC','regular','mt')
    save(s,'Automatic dashcam','14-dashcam-live-offline' if offline else '13-dashcam-live','Live detection offline' if offline else 'Live detection')

s=page('Dashcam')
s.rect(24,128,67,67,MINT,20)
s.icon('check',43,147,28,GREEN)
s.title(229,'Session complete','Your detections were saved automatically.')
s.rect(24,349,352,103,WHITE,18,LINE)
for x,n,label in ((70,'2','Detected'),(200,'1','Synced'),(329,'1','Queued')):
    s.text(x,368,n,28,GREEN,'bold','mt')
    s.text(x,411,label,13,SUB,'medium','mt')
s.info(475,'1 report waiting to sync','Fixly will send it automatically when the connection returns.','cloud',MINT)
s.button(690,'View my reports')
s.button(754,'Back to home','secondary')
save(s,'Automatic dashcam','15-dashcam-summary','Session summary')

s=page('Camera',True)
s.pic(0,111,400,577,road,0)
for x,y,xx,yy in ((60,222,1,1),(340,222,-1,1),(60,569,1,-1),(340,569,-1,-1)):
    s.line([(x+xx*24,y),(x,y),(x,y+yy*24)],LIME,2)
s.text(200,707,'Center the issue in the frame',14,WHITE,'regular','mt')
s.ellipse(168,748,64,64,None,WHITE,2)
s.ellipse(175,755,50,50,LIME)
s.icon('camera',187,768,26,DARK)
save(s,'Photo reporting','17-photo-camera','Live photo camera')

s=page('Choose a photo')
s.title(126,'Select a photo','Choose a clear photo of the road issue.')
s.text(24,235,'Recent',16,INK,'bold')
s.pic(24,269,171,158,road,13,center=(.5,.85))
s.pic(205,269,171,158,road,13,center=(.75,.15))
s.pic(24,437,171,158,road,13,center=(.02,.33))
s.pic(205,437,171,158,road,13,center=(.5,.99))
s.rect(24,269,171,158,None,13,GREEN,3)
s.ellipse(157,280,27,27,LIME)
s.icon('check',163,286,15,DARK)
s.button(762,'Use selected photo')
save(s,'Photo reporting','18-photo-picker','Gallery picker')

for found in (True,False):
    s=page('Review photo')
    s.title(118,'Review photo' if found else 'Try another photo')
    s.pic(24,176,352,230,road if found else road.crop((0,0,940,640)))
    if found:
        s.info(424,'AI suggestion · Pothole','Check the photo and approximate location before sending.','bolt',MINT)
        s.row(516,'Approximate location','Model Town, Lahore','pin',None)
        s.text(24,606,'Description (optional)',14,INK,'bold')
        s.rect(24,630,352,73,WHITE,13,LINE)
        s.text(38,648,'Add details about the issue',14,SUB)
        s.button(727,'Send report')
        s.text(200,801,'Change photo',14,GREEN,'bold','mt')
    else:
        s.info(424,'No issue identified','Try a clearer photo with the road damage centered.')
        s.button(661,'Use camera','primary',icon='camera')
        s.button(723,'Choose another photo','secondary',icon='image')
    save(s,'Photo reporting','19-photo-ai-review' if found else '20-photo-no-detection','AI photo review' if found else 'No detection in photo')

s=page('Report sent')
s.rect(24,134,68,68,MINT,21)
s.icon('check',43,153,30,GREEN)
s.title(240,'Report sent','Your pothole report was assigned to the Roads Department. Follow its progress in My Reports.')
s.row(361,'Pothole · FL-1042','Model Town, Lahore','report',None)
s.button(694,'View my reports')
s.button(757,'Back to home','secondary')
save(s,'Photo reporting','21-photo-report-sent','Photo report sent')

def report_card(s,y,title,meta,status,bg,fg,severity=None):
    s.rect(24,y,352,108,WHITE,16,LINE)
    s.pic(35,y+12,72,82,road,10,center=(.50,.78))
    s.text(120,y+14,title,15,INK,'bold')
    s.text(120,y+37,meta,12,SUB)
    s.chip(120,y+60,status,bg,fg)
    if severity is not None:
        s.text(327,y+68,'Severity '+severity,12,GREEN if severity!='pending' else SUB,'bold','rt')
    s.icon('chevron',339,y+44,18,SUB)

def tabs(s,y,labels,active):
    s.rect(24,y,352,43,WHITE,14,LINE)
    step=352/len(labels)
    for i,label in enumerate(labels):
        x=24+i*step
        if label==active: s.rect(x+4,y+4,step-8,35,MINT,11)
        s.text(x+step/2,y+14,label,12,GREEN if label==active else SUB,'bold','mt')

s=page()
s.title(61,'My Reports','Track reports from dashcam and photos.')
tabs(s,148,('All','Queued','Synced','Blocked'),'All')
s.info(204,'1 report waiting to sync','Fixly sends queued reports when you reconnect.','cloud',MINT)
report_card(s,302,'Pothole · FL-1044','Today, 9:41 AM · Dashcam','Queued',AMBER,RUST,'pending')
report_card(s,422,'Pothole · FL-1043','Today, 9:38 AM · Dashcam','Assigned',MINT,GREEN,'72/100')
report_card(s,542,'Pothole · OBS-2179','Today, 9:26 AM · Dashcam','In review',AMBER,RUST,'pending')
report_card(s,662,'Pothole · FL-1038','Yesterday · Dashcam','Sync blocked','#FCECE4',RUST,'pending')
s.nav('Reports')
save(s,'Reports and account','22-my-reports','My Reports')

for state in ('queued','synced','blocked','review'):
    s=page('Report details')
    s.title(116,'Pothole')
    colors={'queued':('Queued',AMBER,RUST),'synced':('Assigned to Roads',MINT,GREEN),'blocked':('Sync blocked','#FCECE4',RUST),'review':('In review',AMBER,RUST)}
    s.chip(24,162,*colors[state])
    number={'queued':'FL-1044','synced':'FL-1043','blocked':'FL-1038','review':'OBS-2179'}[state]
    s.text(376,168,number,13,SUB,'medium','rt')
    s.pic(24,208,352,220)
    location='Garden Town, Lahore · GPS ±16 m' if state=='review' else 'Model Town, Lahore · GPS ±12 m'
    s.row(444,'Approximate location',location,'pin',None)
    s.row(522,'Captured',{'queued':'Today, 9:41 AM · Dashcam','synced':'Today, 9:38 AM · Dashcam','blocked':'Yesterday, 4:18 PM · Dashcam','review':'Today, 9:26 AM · Dashcam'}[state],'clock',None)
    body={'queued':('Saved on this device','This report will sync automatically when you reconnect.','cloud',MINT),
          'synced':('Severity score · 72/100','Increased from 56 after 2 reports of this pothole were merged.','bolt',MINT),
          'blocked':('Sign in again to sync','Your report is saved on this device. Sign in to resume syncing.','alert',AMBER),
          'review':('One of two reviews complete','Fixly will show a severity score once both reviews approve the issue.','clock',AMBER)}[state]
    s.info(610,*body)
    if state=='synced':
        s.row(706,'Roads Department','Automatically assigned · 9:39 AM','check',None)
    if state=='blocked':
        s.button(747,'Sign in to resume sync')
    n={'queued':('23-report-queued','Report queued'),'synced':('24-report-severity','Merged issue and severity'),
       'blocked':('25-report-blocked','Report blocked'),'review':('36-report-in-review','Report in second review')}[state]
    save(s,'Reports and account',*n)

s=page()
s.title(61,'My Reports','Track reports from dashcam and photos.')
tabs(s,148,('All','Queued','Synced','Blocked'),'All')
s.rect(166,279,68,68,MINT,22)
s.icon('report',185,298,30,GREEN)
s.text(200,369,'No reports yet',22,INK,'bold','mt')
s.text(200,409,'Your dashcam and photo reports appear here.',14,SUB,'regular','mt')
s.button(469,'Go to home')
s.nav('Reports')
save(s,'Reports and account','26-reports-empty','Reports empty')

for employee in (False,True):
    s=page()
    s.title(61,'Account')
    s.rect(24,128,352,112,DARK,20)
    s.rect(41,150,46,46,LIME,14)
    s.icon('user',52,161,24,DARK)
    s.text(101,151,'Ayesha Khan' if employee else 'Ali Raza',20,WHITE,'bold')
    s.text(101,183,'Field employee · Roads Department' if employee else 'Citizen',13,'#D1E2D6')
    s.text(41,214,'ayesha@example.com' if employee else 'ali@example.com',12,'#D1E2D6')
    if not employee:
        s.row(262,'Camera and location','Manage access in Android settings','shield')
    s.button(681,'Sign out','secondary')
    s.nav('Account',employee)
    save(s,'Employee repair workflow' if employee else 'Reports and account','34-employee-account' if employee else '27-citizen-account','Employee account' if employee else 'Citizen account')

s=page()
s.brand(24,53)
s.title(115,'Assigned tasks','Roads Department')
tabs(s,211,('Assigned','In progress','Completed'),'Assigned')
report_card(s,276,'Repair pothole · T-204','Model Town, Lahore','Assigned',MINT,GREEN)
report_card(s,397,'Repair pothole · T-205','Garden Town, Lahore','Assigned',MINT,GREEN)
s.nav('Tasks',True)
save(s,'Employee repair workflow','28-employee-tasks','Employee task list')

s=page('Task details')
s.title(115,'Repair pothole')
s.chip(24,160,'Assigned')
s.text(376,168,'T-204',13,SUB,'medium','rt')
s.pic(24,205,352,238)
s.row(459,'Model Town, Lahore','Approximate issue location','pin')
s.row(539,'Roads Department','Assigned today · 9:35 AM','task',None)
s.button(739,'Start repair')
save(s,'Employee repair workflow','29-task-details','Task details')

s=page('Task details')
s.title(115,'Repair pothole')
s.chip(24,160,'In progress',AMBER,RUST)
s.text(376,168,'T-204',13,SUB,'medium','rt')
s.pic(24,205,352,238)
s.row(459,'Model Town, Lahore','Approximate issue location','pin')
s.info(547,'A photo is required','Take or upload a photo of the finished repair to send for verification.','camera',MINT)
s.button(739,'Add repair proof','primary',icon='camera')
save(s,'Employee repair workflow','30-task-in-progress','Repair in progress')

for applied in (False,True):
    s=page('Repair proof')
    s.title(115,'Add repair proof','Task T-204 · Model Town, Lahore')
    if applied:
        s.pic(24,197,352,241,repair,20,center=(.5,.61))
        s.chip(37,211,'After repair',WHITE,GREEN)
        s.row(457,'Repair photo attached','repair-t204.jpg','check',None)
        s.text(200,549,'Replace photo',14,GREEN,'bold','mt')
        s.para(24,618,'The Roads Department will review your photo before closing the task.',346)
        s.button(742,'Send for verification')
    else:
        s.rect(24,199,352,193,WHITE,19,LINE)
        s.rect(173,229,54,54,MINT,16)
        s.icon('camera',187,243,26,GREEN)
        s.text(200,301,'Photo required',18,INK,'bold','mt')
        s.text(200,331,'Show the completed repair clearly.',14,SUB,'regular','mt')
        s.button(420,'Take repair photo','primary',icon='camera')
        s.button(483,'Upload from gallery','secondary',icon='image')
        s.button(742,'Send for verification','disabled')
    save(s,'Employee repair workflow','32-repair-proof-attached' if applied else '31-repair-proof-required','Repair proof attached' if applied else 'Repair proof required')

for verified in (False,True):
    s=page('Task status')
    s.rect(24,124,65,65,MINT,20)
    s.icon('check' if verified else 'clock',42,142,29,GREEN)
    s.title(221,'Repair verified' if verified else 'Proof submitted','The Roads Department verified your repair and closed the task.' if verified else 'The Roads Department will review your repair photo.')
    s.chip(24,327,'Completed' if verified else 'Awaiting verification',MINT if verified else AMBER,GREEN if verified else RUST)
    s.pic(24,371,352,204,repair,20,center=(.5,.61))
    s.row(595,'Repair pothole · T-204','Model Town, Lahore','task',None)
    s.button(747,'Back to tasks')
    save(s,'Employee repair workflow','35-task-verified' if verified else '33-task-awaiting-verification','Repair verified' if verified else 'Awaiting verification')

SCREENS.sort(key=lambda entry: entry[1])
ordered_groups=list(dict.fromkeys(group for group,_,_,_ in SCREENS))
archive=OUT/'Fixly-Android-PNG-Screens-v2.zip'
with ZipFile(archive,'w',ZIP_DEFLATED,compresslevel=4) as z:
    for group,name,label,img in SCREENS:
        folder=f'{ordered_groups.index(group)+1:02} {group}'
        z.write(WORK/f'{name}.png',f'{folder}/{name}.png')

def overview():
    cell_width,cell_height=234,501
    columns=max(sum(entry[0]==group for entry in SCREENS) for group in ordered_groups)
    width=2*48+cell_width*columns
    height=154+len(ordered_groups)*(cell_height+75)+45
    im=Image.new('RGB',(width,height),'#E8EDE5')
    d=ImageDraw.Draw(im)
    def text(x,y,copy,size,fg=INK,weight='regular'):
        d.text((x,y),copy,fill=fg,font=font(size,weight,1),anchor='lt')
    d.rectangle((0,0,width,130),DARK)
    d.rounded_rectangle((47,34,107,94),16,LIME)
    for x1,x2 in ((66,73),(88,81)):
        d.line((x1,79,x2,49),fill=DARK,width=3)
    for y in (51,62,73):
        d.line((77,y,77,y+5),fill=DARK,width=2)
    text(128,40,'Fixly',44,WHITE,'bold')
    text(287,51,'Android screen gallery',24,WHITE,'medium')
    text(289,82,f'{len(SCREENS)} PNG mockups  /  Citizen and field employee',15,'#D1E2D6')
    for idx,group in enumerate(ordered_groups):
        top=154+idx*(cell_height+75)
        text(48,top+8,group,28,INK,'bold')
        d.line((48,top+49,width-48,top+49),fill='#BFCDC1',width=1)
        for j,(_,name,label,img) in enumerate(entry for entry in SCREENS if entry[0]==group):
            x=48+j*cell_width
            y=top+72
            w,h=192,422
            pane=img.resize((w,h),Image.Resampling.LANCZOS)
            mask=Image.new('L',(w,h),0)
            ImageDraw.Draw(mask).rounded_rectangle((0,0,w-1,h-1),18,fill=255)
            d.rounded_rectangle((x-1,y-1,x+w,y+h),19,fill='#ABBDAF')
            im.paste(pane,(x,y),mask)
            text(x,y+h+12,name[:2],13,GREEN,'bold')
            text(x+25,y+h+10,label,15,INK,'medium')
    im.save(OUT/'Fixly-Android-Screen-Gallery-v2.png',optimize=True)

def cover():
    w,h=1392,900
    im=Image.new('RGB',(w,h),DARK)
    d=ImageDraw.Draw(im)
    d.rounded_rectangle((43,45,105,107),17,LIME)
    for x1,x2 in ((63,70),(87,80)):
        d.line((x1,91,x2,60),fill=DARK,width=3)
    for y in (61,72,83):
        d.line((75,y,75,y+5),fill=DARK,width=2)
    d.text((126,47),'Fixly',font=font(48,'bold',1),fill=WHITE,anchor='lt')
    d.text((1319,66),'ANDROID  /  CITIZEN + FIELD EMPLOYEE',font=font(18,'medium',1),fill='#D1E2D6',anchor='rt')
    by_name={name:(label,image) for _,name,label,image in SCREENS}
    for x,name in zip((44,378,712,1046),('06-citizen-home','13-dashcam-live','22-my-reports','24-report-severity')):
        label,img=by_name[name]
        pw,ph=291,640
        pane=img.resize((pw,ph),Image.Resampling.LANCZOS)
        mask=Image.new('L',(pw,ph),0)
        ImageDraw.Draw(mask).rounded_rectangle((0,0,pw-1,ph-1),23,fill=255)
        d.rounded_rectangle((x-1,141,x+pw,143+ph),24,fill='#68927C')
        im.paste(pane,(x,142),mask)
        d.text((x,807),label,font=font(22,'bold',1),fill=WHITE,anchor='lt')
    d.line((46,862,w-46,862),fill='#547967',width=1)
    im.save(OUT/'Fixly-Android-Preview-v2.png',optimize=True)

overview()
cover()
print(f'{len(SCREENS)} screens in {len(ordered_groups)} groups')

