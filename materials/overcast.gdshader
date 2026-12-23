shader_type sky;
uniform sampler2D clouds : repeat_enable, filter_linear_mipmap;
uniform float coverage = 0.43;
void sky(){
 vec3 direction = EYEDIR;
 float elevation = max(0.0,direction.y);
 vec3 horizon = vec3(.64,.69,.73);
 vec3 atmosphere = mix(horizon,vec3(.095,.205,.355),sqrt(elevation));
 vec2 plane = direction.xz / (elevation+.14);
 vec2 drift = vec2(TIME*.00058, TIME*.00013);
 vec2 position = plane*.074+drift;
 float body = texture(clouds,position).r*.66 + texture(clouds,position*2.74-drift).r*.25 + texture(clouds,position*9.2).r*.09;
 float mask = smoothstep(coverage,coverage+.22,body)*smoothstep(.015,.2,elevation);
 vec3 layer = mix(vec3(1.08,1.04,.97),vec3(.32,.36,.43),smoothstep(.43,.84,body));
 if(LIGHT0_ENABLED){
  float sun = max(0.,dot(direction,LIGHT0_DIRECTION));
  atmosphere += LIGHT0_COLOR*(pow(sun,19.)*.46+pow(sun,530.)*1.45+smoothstep(.99991,.99998,sun)*5.);
  layer += LIGHT0_COLOR*pow(sun,10.)*.29;
 }
 COLOR = mix(atmosphere,layer,mask);
}
