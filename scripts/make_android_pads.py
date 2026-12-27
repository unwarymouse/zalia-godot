# Writes godot/core/android_pads.gd from Godot's own table of controllers: the entries that have Select on 15 only.
# python make_android_pads.py godot/core/android_pads.gd gamecontrollerdb.txt godotcontrollerdb.txt
# Both tables: github.com/godotengine/godot, tag of the version in use, core/input/. After a new Godot, make it anew.
import re, sys
rows={}
for f in sys.argv[2:]:
    for l in open(f,encoding='utf8'):
        l=l.strip().rstrip(',')
        if 'platform:Android' in l: rows[l.split(',')[0]]=l      # a later line of the same pad counts, as in Godot
out=[]
for l in rows.values():
    p=l.split(',')
    # a hash of another program: Godot knows a pad on a phone by the first 16 letters of its name
    name=bytes.fromhex(p[0]).rstrip(b'\0') if re.fullmatch('[0-9a-f]{32}',p[0]) else b''
    if not name or not all(32<=c<127 for c in name) or re.fullmatch(b'[0-9a-f]{16}',name): continue
    if 'back:b15' in p and not any(x.endswith(':b4') for x in p[2:]) and not any('"' in x or '\\' in x for x in p):
        out.append(','.join('back:b4,back:b15' if x=='back:b15' else x for x in p)+',')
head='''class_name AndroidPads
extends RefCounted
## Select (magic, and the rows of the REGISTER page) on a phone. Android's KEYCODE_BUTTON_SELECT is number 4 in Godot
## (GodotInputHandler.java) as in SDL, but %d lines of Godot's table (core/input/gamecontrollerdb.txt) have Select on 15, the
## number of L2: with these pads, of Xbox, PlayStation and 8BitDo among them, Select does nothing. Here it is on both numbers.
## Left out: pads that have something else on 4. They count their buttons in another order, and send 15 for Select.


## Before the first pad is looked at. How many were put right: none but on a phone.
static func mend() -> int:
	if not OS.has_feature("android"):
		return 0
	for line in lines():
		Input.remove_joy_mapping(line.get_slice(",", 0))      # else Godot's own line still counts for pads that come later
		Input.add_joy_mapping(line, true)
	return lines().size()


static func lines() -> PackedStringArray:
	return LINES.replace("\\r", "").split("\\n", false)


## From Godot 4.7 by scripts/make_android_pads.py. The table is SDL_GameControllerDB (zlib licence), with additions by Godot (MIT).
const LINES := """''' % len(out)
open(sys.argv[1],'w',encoding='utf8',newline='\r\n').write(head+'\n'.join(out)+'\n"""\n')
print(len(out),'entries',sum(map(len,out)),'letters')
