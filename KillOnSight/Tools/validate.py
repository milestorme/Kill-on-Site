"""Run from any directory using Python 3 and Lua or texlua. No game installation needed."""
from pathlib import Path
import subprocess,shutil,xml.etree.ElementTree as ET,re,tempfile
root=Path(__file__).resolve().parents[1]
lua=shutil.which('lua') or shutil.which('texlua')
assert lua,'Install Lua or texlua first'
def check(path):
    assert path.is_file(),path
    if path.suffix=='.xml':
        for elem in ET.parse(path).iter():
            if 'file' in elem.attrib: check(path.parent/elem.attrib['file'].replace(chr(92),'/'))
def files(path):
    return [line.strip() for line in path.read_text().splitlines() if line.strip() and not line.startswith('#')]
toc=root/'KillOnSight.toc'
for path in root.glob('*.toc'):
    assert files(toc)==files(path),path
    for line in files(path):check(root/line)
for line in ('Images/icon.tga','Images/logo.tga'):check(root/line)
for tone in ('kos','nearby','stealth','target-high-threat','target-radar','target-siren','target-pulse','target-chime'):
    for level in range(1,11):check(root/'Sounds/Volumes'/('%s-%02d.mp3'%(tone,level)))
def run(script,*args):
    proc=subprocess.run([lua,str(script),*map(str,args)],capture_output=True,text=True)
    if proc.returncode:raise RuntimeError((script,args,proc.stdout,proc.stderr))
    return proc.stdout.strip()
with tempfile.TemporaryDirectory() as tmp:
    script=Path(tmp)/'syntax.lua'
    script.write_text('for i=1,#arg do assert(loadfile(arg[i])) end;print(#arg,"Lua files compiled")')
    print(run(script,*sorted(root.rglob('*.lua'))))
for script in ('test_bounty_performance','test_bounty_regressions'):
    print(run(root/'Tools'/(script+'.lua'),root))
locales=[p.stem for p in (root/'Locale').glob('*.lua') if p.stem!='Bounty']
for build in re.findall(r'\d+',toc.read_text().splitlines()[0]):
    for locale in locales:
        for script in ('test_classic','test_ui','test_pipeline'):
            result=run(root/'Tools'/(script+'.lua'),root,build,locale)
            if locale=='enUS':print(result)
    print(build,len(locales),'locale fixtures passed')
