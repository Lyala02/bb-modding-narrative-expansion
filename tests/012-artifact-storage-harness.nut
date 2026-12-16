// Actual native tag serializer/deserializer over an explicit typed stream.
// Byte accounting assumes U16 string lengths; real save framing is not modeled.
local root=vargv[0],catalog=vargv[1],tagFile=vargv[2];
::ArtifactHarnessArgs <- [root,catalog];dofile(root+"/tests/012-artifact-stories-harness.nut");dofile(tagFile);
reset();local N=::NarrativeExpansion,A=N.ArtifactStories,f=clone ::tag_collection;f.m={};::World.Flags=f;
local name="";for(local i=0;i<40;i++)name+=format("%c%c",195,169);
check(name.len()==80,"maximum UTF-8 name uses native byte length");
foreach(index,def in N.ArtifactStoryContent.Rows){local fields={Site=index+1,X=100+index,Y=80,Count=24,Recipient=1};
    for(local i=0;i<24;i++){fields["UID"+i] <- i+1;fields["Name"+i] <- name;}
    A.change(A.capture(),def.key,"kept",fields);
}
A.put(A.capture(),A.Prefix+"LastStarted",100);
A.put(A.capture(),A.prefix("last_yew")+"Followup",100);
local stream={Values=[],Cursor=0,Bytes=0,
    function put(kind,value,bytes){this.Values.push({Kind=kind,Value=value});this.Bytes+=bytes;},
    function take(kind){if(this.Cursor>=this.Values.len() || this.Values[this.Cursor].Kind!=kind)throw "Native tag stream shape changed";return this.Values[this.Cursor++].Value;},
    function writeU16(v){if(typeof v!="integer" || v<0 || v>65535)throw "U16 tag count overflow";this.put("u16",v,2);},
    function writeU8(v){this.put("u8",v,1);},function writeI32(v){this.put("i32",v,4);},function writeF32(v){this.put("f32",v,4);},function writeBool(v){this.put("bool",v,1);},
    function writeString(v){if(typeof v!="string" || v.len()>32760)throw "Native bounded string exceeded";this.put("str",v,2+v.len());},
    function readU16(){return this.take("u16");},function readU8(){return this.take("u8");},function readI32(){return this.take("i32");},function readF32(){return this.take("f32");},function readBool(){return this.take("bool");},function readString(){return this.take("str");}
};
f.onSerialize(stream);local copy=clone ::tag_collection;copy.m={};copy.onDeserialize(stream);
check(f.m.len()==607 && copy.m.len()==607,"eleven maximum 24-participant receipts and one bow recollection have 607 bounded native flags");
check(stream.Cursor==stream.Values.len(),"native tag reader consumes the exact typed stream");
foreach(k,row in f.m)check(copy.get(k)==row.Value,"every native key/value survives roundtrip");
::World.Flags=copy;
foreach(def in N.ArtifactStoryContent.Rows){local r=A.read(def.key);check(r.Status=="kept" && r.Count==24 && r.Participants[23].UID==24 && r.Participants[23].Name==name,"production ledger reopens maximum native UTF-8 receipt");}
check(A.read("last_yew").Followup==100,"earned bow recollection survives actual native flag roundtrip");
print("ARTIFACT STORAGE PASS "+::Checks+" checks; 607 native flags; "+stream.Bytes+" estimated typed bytes; native string framing remains explicit\n");
