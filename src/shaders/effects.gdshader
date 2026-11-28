shader_type spatial;

uniform sampler2D albedo_texture : source_color, filter_linear_mipmap;
uniform float fade_factor : hint_range(0.0, 1.0) = 0.0;

uniform bool outline_enabled = false;
uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float outline_thickness = 10;

// Sprite Sheet Uniforms
uniform int hframes = 1;
uniform int vframes = 1;

// 4x4 Bayer matrix for dithering fade
const float bayer_matrix[16] = {
    0.0/16.0,  8.0/16.0,  2.0/16.0, 10.0/16.0,
    12.0/16.0,  4.0/16.0, 14.0/16.0,  6.0/16.0,
    3.0/16.0, 11.0/16.0,  1.0/16.0,  9.0/16.0,
    15.0/16.0,  7.0/16.0, 13.0/16.0,  5.0/16.0
};

void fragment() {
	ivec2 tex_size = textureSize(albedo_texture, 0);
    vec2 pixel_size = vec2(1.0) / vec2(float(tex_size.x), float(tex_size.y));
	
    int x = int(FRAGCOORD.x) % 4;
    int y = int(FRAGCOORD.y) % 4;
    int index = y * 4 + x;
    
    if (fade_factor > bayer_matrix[index]) {
        discard;
    }
	
    vec4 tex_color = texture(albedo_texture, UV);
	
    // Discard transparent pixels from the texture edges
    if (outline_enabled && tex_color.a < 0.9) {
        float alpha_top = texture(albedo_texture, UV + vec2(0.0, outline_thickness * pixel_size.y)).a;
	    float alpha_bottom = texture(albedo_texture, UV + vec2(0.0, -outline_thickness * pixel_size.y)).a;
	    float alpha_left = texture(albedo_texture, UV + vec2(-outline_thickness * pixel_size.x, 0.0)).a;
	    float alpha_right = texture(albedo_texture, UV + vec2(outline_thickness * pixel_size.x, 0.0)).a;
	    
	    // If any neighbor has opacity, we are on the edge -> draw outline
	    float max_neighbor = max(max(alpha_top, alpha_bottom), max(alpha_left, alpha_right));
	    
	    if (max_neighbor > 0.1) {
	        ALBEDO = outline_color.rgb;
	        ALPHA = outline_color.a;
	    } else {
	        discard; // Completely transparent outside
	    }
    } else {
		if (ALPHA < 0.1) {
			discard;
		}
		ALBEDO = tex_color.rgb;
    	ALPHA = tex_color.a;
	}
}