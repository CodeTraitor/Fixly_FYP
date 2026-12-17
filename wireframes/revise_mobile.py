from pathlib import Path
p=Path('work/render_fixly.py')
s=p.read_text(encoding='utf-8-sig')
def replace(old,new):
    global s
    assert old in s, old
    s=s.replace(old,new)
replace('Your pothole report is available in My Reports and is pending department review.',
        'Your pothole report was assigned to the Roads Department. Follow its progress in My Reports.')
replace("def report_card(s,y,title,meta,status,bg,fg):","def report_card(s,y,title,meta,status,bg,fg,severity=None):")
replace("    s.icon('chevron',339,y+44,18,SUB)\n\ndef tabs", """    if severity is not None:
        s.text(327,y+68,'Severity '+severity,12,GREEN if severity!='pending' else SUB,'bold','rt')
    s.icon('chevron',339,y+44,18,SUB)

def tabs""")
replace("report_card(s,302,'Pothole · FL-1043','Today, 9:38 AM · Dashcam','Queued',AMBER,RUST)\nreport_card(s,422,'Pothole · FL-1042','Today, 9:32 AM · Photo','Pending review',MINT,GREEN)\nreport_card(s,542,'Pothole · FL-1038','Yesterday · Dashcam','Sync blocked','#FCECE4',RUST)",
"""report_card(s,302,'Pothole · FL-1044','Today, 9:41 AM · Dashcam','Queued',AMBER,RUST,'pending')
report_card(s,422,'Pothole · FL-1043','Today, 9:38 AM · Dashcam','Assigned to Roads',MINT,GREEN,'72/100')
report_card(s,542,'Pothole · OBS-2179','Today, 9:26 AM · Dashcam','In review',AMBER,RUST,'pending')
report_card(s,662,'Pothole · FL-1038','Yesterday · Dashcam','Sync blocked','#FCECE4',RUST,'pending')""")
replace("for state in ('queued','synced','blocked'):","for state in ('queued','synced','blocked','review'):")
replace("colors={'queued':('Queued',AMBER,RUST),'synced':('Pending review',MINT,GREEN),'blocked':('Sync blocked','#FCECE4',RUST)}",
        "colors={'queued':('Queued',AMBER,RUST),'synced':('Assigned to Roads',MINT,GREEN),'blocked':('Sync blocked','#FCECE4',RUST),'review':('In review',AMBER,RUST)}")
replace("number={'queued':'1043','synced':'1042','blocked':'1038'}[state]\n    s.text(376,168,'FL-'+number,13,SUB,'medium','rt')",
        "number={'queued':'FL-1044','synced':'FL-1043','blocked':'FL-1038','review':'OBS-2179'}[state]\n    s.text(376,168,number,13,SUB,'medium','rt')")
replace("{'queued':'Today, 9:38 AM · Dashcam','synced':'Today, 9:32 AM · Photo','blocked':'Yesterday, 4:18 PM · Dashcam'}",
        "{'queued':'Today, 9:41 AM · Dashcam','synced':'Today, 9:38 AM · Dashcam','blocked':'Yesterday, 4:18 PM · Dashcam','review':'Today, 9:26 AM · Dashcam'}")
replace("""          'synced':('Sent to Roads Department','The department will review the report.','check',MINT),
          'blocked':('Sign in again to sync','Your report is saved on this device. Sign in to resume syncing.','alert',AMBER)}[state]
    s.info(610,*body)""",
"""          'synced':('Severity score · 72/100','Increased from 56 after 2 reports of this pothole were merged.','bolt',MINT),
          'blocked':('Sign in again to sync','Your report is saved on this device. Sign in to resume syncing.','alert',AMBER),
          'review':('One of two reviews complete','Fixly will show a severity score once both reviews approve the issue.','clock',AMBER)}[state]
    s.info(610,*body)
    if state=='synced':
        s.row(706,'Roads Department','Automatically assigned · 9:39 AM','check',None)""")
replace("""    n={'queued':'23-report-queued','synced':'24-report-synced','blocked':'25-report-blocked'}[state]
    save(s,'Reports and account',n,'Report '+state)""",
"""    n={'queued':('23-report-queued','Report queued'),'synced':('24-report-severity','Merged issue and severity'),
       'blocked':('25-report-blocked','Report blocked'),'review':('36-report-in-review','Report in second review')}[state]
    save(s,'Reports and account',*n)""")
replace("('02-sign-in','06-citizen-home','13-dashcam-live','32-repair-proof-attached')",
        "('06-citizen-home','13-dashcam-live','22-my-reports','24-report-severity')")
p.write_text(s,encoding='utf-8')

p=Path('work/render_dashboards.py')
s=p.read_text(encoding='utf-8-sig')
s=s.replace("code+'  /  Pothole · Model Town, Lahore'","code+('  /  Pothole · Model Town, Lahore' if first else '  /  Pothole · Garden Town, Lahore')")
s=s.replace("s.heading('System overview','Monitor department activity, review exceptions, and track resolution.'","s.heading('System overview','Monitor department activity, review exceptions, and track resolution.'")
p.write_text(s,encoding='utf-8')
