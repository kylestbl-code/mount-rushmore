# Small helpers for hand-editing one animation in mountain.rml.
import re
EASE=(0.42,0,0.58,1); SNAP=(0.2,0.7,0.2,1); OUT=(0,0,0.58,1)
PATH='mountain.rml'
def load(): return open(PATH,encoding='utf-8').read()
def save(s): open(PATH,'w',encoding='utf-8',newline='\n').write(s)
def prop(name, keys):
    out=f'                <KeyedProperty property="{name}">\n'
    for i,k in enumerate(keys):
        frame,value=k[0],k[1]; ease=k[2] if len(k)>2 else EASE
        if ease=='hold':
            out+=f'                    <KeyFrameDouble value="{value:g}" frame="{frame}" interpolationType="hold"/>\n'
        elif i==len(keys)-1:
            out+=f'                    <KeyFrameDouble value="{value:g}" frame="{frame}" interpolationType="linear"/>\n'
        else:
            out+=(f'                    <KeyFrameDouble value="{value:g}" frame="{frame}" interpolationType="cubic">\n'
                  f'                        <CubicEaseInterpolator x1="{ease[0]:g}" y1="{ease[1]:g}" x2="{ease[2]:g}" y2="{ease[3]:g}"/>\n'
                  f'                    </KeyFrameDouble>\n')
    return out+'                </KeyedProperty>\n'
def obj(object_id, props, comment=None):
    out=''
    if comment: out+=f'            <!-- {comment} -->\n'
    out+=f'            <KeyedObject objectId="{object_id}">\n'
    for name,keys in props: out+=prop(name,keys)
    return out+'            </KeyedObject>\n'
def anim_span(s, name):
    m=re.search(r'        <LinearAnimation [^>]*name="%s"[^>]*>\n.*?        </LinearAnimation>\n'%re.escape(name), s, flags=re.S)
    assert m, name
    return m
def append_to(s, name, text):
    m=anim_span(s,name); block=m.group(0)
    end=block.rindex('        </LinearAnimation>')
    return s[:m.start()]+block[:end]+text+block[end:]+s[m.end():]
def remove_object(s, name, object_id):
    # drop every KeyedObject for object_id from one animation (with its leading comment, if any)
    m=anim_span(s,name); block=m.group(0)
    block2=re.sub(r'(            <!--[^\n]*-->\n)?            <KeyedObject objectId="%s">\n.*?            </KeyedObject>\n'%re.escape(object_id),'',block,flags=re.S)
    return s[:m.start()]+block2+s[m.end():]
def replace_once(s,a,b):
    assert s.count(a)==1,(s.count(a),a[:80]); return s.replace(a,b)
