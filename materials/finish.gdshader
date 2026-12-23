shader_type spatial;
uniform sampler2D wear : repeat_enable, filter_linear_mipmap;
uniform vec4 tint : source_color;
uniform bool equipment;
varying vec3 coords;
varying vec3 face;
void vertex(){
 coords=equipment?VERTEX:(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 face=abs(NORMAL);
}
void fragment(){
 vec2 p=face.x>.65?coords.zy:(face.y>.65?coords.xz:coords.xy);
 float grain=texture(wear,p*(equipment?2.7:.68)).r;
 float stains=texture(wear,p*vec2(.118,.034)).r;
 float patina=smoothstep(.31,.74,stains*.6+grain*.4);
 float footing=equipment?1.:mix(.53,1.,smoothstep(-.5,1.4,coords.y+stains*.56));
 ALBEDO=tint.rgb*(.72+patina*.37+grain*.19)*footing;
 ROUGHNESS=(equipment?.47:.76)+.19*grain;
 METALLIC=equipment?.42:0.;
 NORMAL_MAP=vec3(.5+(grain-.5)*.16,.5+(stains-.5)*.14,1.);
}
