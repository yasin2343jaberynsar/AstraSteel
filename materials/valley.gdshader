shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform int arena_id = 0;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec2 p=world.xz;
 float field=texture(grain,p*.022).r;
 float grit=texture(grain,p*.37).r;
 float road=abs(p.x+sin(p.y*.09)*1.65)+.48*(grit-.5);
 vec3 meadow=mix(vec3(.055,.075,.033),vec3(.31,.265,.125),field);
 vec3 gravel=mix(vec3(.112,.095,.078),vec3(.28,.24,.19),grit);
 gravel*=1.-.37*(1.-smoothstep(.12,.32,abs(road-1.12)));
 ALBEDO=mix(gravel,meadow,smoothstep(2.3,3.4,road+field*.62))*(.61+grit*.75);
 if(arena_id==1 || arena_id==4){
  vec2 seams=abs(fract(p/5.)-.5);
  float joint=smoothstep(.486,.499,max(seams.x,seams.y));
  float stripe=1.-smoothstep(.055,.078,abs(abs(p.x)-2.25));
  ALBEDO=mix(vec3(.17,.185,.19),vec3(.68,.42,.1),stripe)*(.58+grit*.64-joint*.25);
 }
 if(arena_id==2){
  ALBEDO=mix(vec3(.25,.29,.31),vec3(.82,.87,.91),smoothstep(0.,3.,road+field))*(.74+.36*grit);
 }
 ROUGHNESS=.97-.24*grit;
 NORMAL_MAP=vec3(.5+(grit-.5)*.29,.5+(texture(grain,p.yx*.47).r-.5)*.28,1.);
}
