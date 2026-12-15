shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 focus;
uniform bool overview = false;
varying vec3 pos;
varying vec2 category;
void vertex(){
 pos=VERTEX;
 category=UV2;
}
float grain(vec2 p){
 return fract(52.982 * fract(dot(floor(p),vec2(.06711,.005837))));
}
void fragment(){
 vec3 p=floor(pos*20.0)/20.0;
 float k=round(category.x);
 vec3 c=vec3(.54,.51,.47);
 if(k>=4.0 && !overview){
  vec3 ray=pos-focus;
  vec2 aim=ray.xz-vec2(.75,1.)*(ray.y-.9);
  if(ray.y>.18 && length(aim)<3.2 && dot(ray.xz,vec2(.75,1.))>0.0) discard;
 }
 if(k<4.0){
  if(k==1.0) c=vec3(.34,.46,.29);
  if(k==2.0) c=vec3(.69,.64,.56);
  if(k==3.0) c=vec3(.78,.72,.62);
  vec2 slab=p.xz*vec2(1.,2.);
  slab.x+=mod(floor(slab.y),2.)*.5;
  c*=.93+.12*grain(slab);
  if(k!=1.0 && (fract(slab.x)<.045 || fract(slab.y)<.06)) c*=.81;
  if(k==3.0 && min(mod(p.x,6.),mod(p.z,6.))<.2) c*=.78;
 }else if(k==4.0){
  c=mix(vec3(.52,.23,.17),vec3(.76,.39,.24),grain(p.xz*vec2(4.,3.)));
  if(mod(p.x,.25)<.06) c*=.76;
 }else{
  vec2 u=floor(UV*vec2(60.,20.))/vec2(60.,20.);
  float x=abs(fract(u.x)-.5);
  float y=mod(u.y,3.15);
  c=vec3(.84,.76,.62);
  if(k==6.0) c=vec3(.75,.59,.46);
  if(k==7.0) c=vec3(.87,.85,.75);
  if(k==8.0) c=vec3(.69,.71,.62);
  if(u.y<3.15 || k==10.0){
   vec2 brick=vec2(u.x*4.,u.y*2.5);
   brick.x+=.5*mod(floor(brick.y),2.);
   c=vec3(.68,.62,.53)*(.9+.16*grain(brick));
   if(fract(brick.y)<.09 || fract(brick.x)<.057) c*=.75;
  }
  if(y<.19) c*=.62;
  if(k<10.0){
   if(u.y<3.15){
    float arch=length(vec2(x*3.,max(y-1.6,0.)));
    if(arch<1.38) c*=1.13;
    if(arch<1.14) c=vec3(.20,.15,.15);
    if(x<.31 && y<1.95) c=vec3(.35,.22,.16)*(.78+.25*step(.12,fract(x*19.)));
    if(x<.25 && y>1.2 && y<1.85) c=vec3(.93,.65,.32);
   }else{
    if(x<.28 && y>.32 && y<2.71) c=vec3(.52,.46,.39);
    if(x<.22 && y>.46 && y<2.54) c=vec3(.15,.26,.26);
    if(x<.16 && x>.013 && y>.55 && y<2.43 && abs(y-1.58)>.06)
     c=mix(vec3(.28,.39,.44),vec3(.91,.70,.41),step(.74,grain(vec2(u.x,u.y/3.15))));
    if(x<.35 && y>.22 && y<1.11 && (y<.34 || y>1. || fract(x*24.)<.31)) c=vec3(.15,.15,.18);
   }
  }
  c*=category.y;
 }
 ALBEDO=c*(.96+.06*grain(p.xz*10.+p.y));
}
