shader_type spatial;
render_mode cull_disabled;
uniform bool spruce;
uniform float frost = 0.;
void vertex(){
 vec3 base = MODEL_MATRIX[3].xyz;
 float wind = sin(TIME*1.8 + base.x*.41+base.z*.22)+.34*sin(TIME*3.1+base.z*.64);
 float weight = spruce ? pow(max(0.,VERTEX.y)*.09,2.)*.13 : max(0.,VERTEX.y)*.23;
 VERTEX.x += wind*weight;
 VERTEX.z += cos(TIME+base.x)*weight*.41;
 float light = spruce ? .68+.39*smoothstep(0.,10.,VERTEX.y) : .45+.65*smoothstep(0.,.39,VERTEX.y);
 COLOR.rgb *= light*(.89+.16*sin(base.x*2.+base.z));
}
void fragment(){
 vec3 normal = FRONT_FACING ? NORMAL : -NORMAL;
 NORMAL = normal;
 float dust = smoothstep(.33,.91,abs((INV_VIEW_MATRIX * vec4(normal,0.)).y));
 ALBEDO = mix(COLOR.rgb,vec3(.64,.69,.74),dust*frost);
 ROUGHNESS = .94;
 BACKLIGHT = ALBEDO*.28;
}
