shader_type spatial;
render_mode unshaded,blend_add,cull_disabled,depth_draw_never;
uniform vec3 tint : source_color;
uniform float strength=.42;
void vertex() {
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz*length(MODEL_MATRIX[0].xyz),0.),
		vec4(INV_VIEW_MATRIX[1].xyz*length(MODEL_MATRIX[1].xyz),0.),INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
void fragment(){
	float d=clamp(1.-length(UV-.5)*2.,0.,1.);
	ALBEDO=tint;
	ALPHA=strength*d*d*d;
}
