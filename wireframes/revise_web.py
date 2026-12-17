from pathlib import Path
p=Path('work/render_dashboards.py')
s=p.read_text(encoding='utf-8-sig')
def replace(old,new):
    global s
    assert old in s, old
    s=s.replace(old,new)
replace(",('Vehicles & devices','road')","")
replace("('Duplicate review','copy')","('Merge history','copy')")
replace("('Pending review','18','5 from dashcam today','report')","('Auto-assigned','18','Routed to Roads today','report')")
replace("('Unassigned','7','Ready for field assignment','people')","('Needs field assignment','7','Ready for a field employee','people')")
replace("('Source',438),('Received',623),('Status',785)","('Source',411),('Received',548),('Severity',738),('Status',856)")
for rid,sev,old,new,tone in [('1043','72','Pending review','Auto-assigned','green'),('1042','48','Assigned','Field assigned','blue'),('1041','65','In progress','In progress','blue'),('1040','55','Unassigned','Auto-assigned','green'),('1039','60','Awaiting verification','Awaiting verification','amber'),('1037','42','Verified','Verified','green')]:
    lines=s.splitlines(keepends=True)
    for i,line in enumerate(lines):
        if f"('FL-{rid} · Pothole'" in line:
            lines[i]=line.replace(f"('{old}',", f"'{sev}/100',('{new}',").replace(f"('{new}','amber')", f"('{new}','{tone}')")
    s=''.join(lines)
replace("Review incoming observations, track case status, and open reports for assignment.","Track reports assigned to Roads and choose a field employee for each repair.")
replace("s.pill(1261,134,'Unassigned' if assign else 'Pending review','amber')","s.pill(1261,134,'Auto-assigned','green')")
replace("'Assign field repair' if assign else 'Review observation'", "'Assign field repair' if assign else 'Report status'")
replace("'Choose an employee from the Roads Department.' if assign else 'Check evidence before accepting this report.'",
        "'Choose an employee from the Roads Department.' if assign else 'Fixly assigned this report to Roads automatically.'")
replace("""        s.facts(992,310,390,[('AI category','Pothole'),('Model confidence','92%'),('Model version','Pothole pilot v1'),
            ('Location','Approximate phone GPS'),('Related observations','2 nearby')])
        s.button(992,591,390,'Accept for assignment')
        s.button(992,644,390,'Request review','outline')""",
"""        s.facts(992,310,390,[('AI category','Pothole'),('AI confidence','92%'),('Destination','Roads Department'),
            ('Severity score','72 / 100'),('Evidence','2 reports merged')])
        s.button(992,591,390,'Assign field repair')
        s.button(992,644,390,'View merge history','outline')""")
replace("s.text(314,811,'Observation synchronized',14,INK,'b')","s.text(314,811,'Auto-assigned to Roads Department',14,INK,'b')")
replace("s.text(314,837,'9:39 AM · Evidence and capture location received.',14,SUB)","s.text(314,837,'9:39 AM · AI confidence 92% · Duplicate merged at 14 m · Severity increased from 56 to 72.',14,SUB)")
replace("'04-department-report-review','Assign field repair' if assign else 'Report evidence and review'","'04-department-report-details','Assign field repair' if assign else 'Auto-assigned report details'")
replace("('FL-1043','Near Link Road','Pending review'),('FL-1042','Block B','Assigned')","('FL-1043','Near Link Road · Severity 72/100','Auto-assigned'),('FL-1042','Block B · Severity 48/100','Assigned')")
replace("('FL-1039','Block C','Awaiting verification'),('FL-1033','Block C','Verified')","('FL-1039','Block C · Severity 60/100','Awaiting verification'),('FL-1033','Block C · Severity 42/100','Verified')")
replace("'Uncertain':'amber','Under review':'amber'","'Uncertain':'amber','Under review':'amber','Auto-assigned':'green'")
replace("('AI flags to review','18','Uncertain observations','bolt')","('AI reviews pending','18','Confidence at or below 45%','bolt')")
replace("('Duplicate candidates','9','Potential matches','copy')","('Automatic merges','9','Same issue within 100 m','copy')")
replace("('Uncertain detections','18','bolt','Inspect AI evidence'),('Duplicate candidates','9','copy','Compare related observations')",
        "('AI reviews pending','18','bolt','Two approvals required'),('Automatic merges','9','copy','See score increases')")
replace("'Review priorities','Items awaiting an administrator decision'","'Review and merge activity','Review pending items and see automatic merges'")
replace("('Report accepted','Nadia Raza','Report FL-1042','25 Nov · 9:42 AM',('Recorded','green'),'›'),",
        "('Auto-assigned to department','System','Report FL-1043','25 Nov · 9:39 AM',('Recorded','green'),'›'),\n    ('Duplicate automatically merged','System','FL-1036 → FL-1043','25 Nov · 9:39 AM',('Recorded','green'),'›'),")
a=s.index("s=management('Vehicles & devices'")
b=s.index("s=frame('admin','Complaints')",a)
s=s[:a]+'''s=frame('admin','AI review')
s.heading('AI review','Above 45%: automatic department assignment. At 45% or below: two approvals required.')
metric(s,270,210,365,'First review','11','No approvals yet','report',True)
metric(s,654,210,365,'Second review','7','First approval recorded','shield')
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
    s.heading('First AI review' if first else 'Second AI review',code+'  /  Pothole · Model Town, Lahore')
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
    s.button(996,569,386,'Record rejection','warn')
    s.para(996,635,'The report stays in review after the first approval.' if first else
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

'''+s[b:]
p.write_text(s,encoding='utf-8')
