shader_type spatial;

// The base textures you want to use
uniform sampler2D texture_1 : source_color;
uniform sampler2D texture_2 : source_color;
uniform sampler2D texture_3 : source_color;
uniform sampler2D texture_4 : source_color;

// The splatmap (a texture where R, G, and B channels act as weights for each texture)
uniform sampler2D heat_map : source_color;

// Texture tiling scales
uniform vec2 uv_scale = vec2(10.0);

// Texture tiling scales
uniform vec2 map_scale = vec2(10.0);

void fragment() {
    // Sample the splatmap to get weights for each texture
    vec4 weights = texture(heat_map, UV * map_scale);
    
    // Sample the individual textures with scaled UVs
    vec4 col_1 = texture(texture_1, UV * uv_scale);
    vec4 col_2 = texture(texture_2, UV * uv_scale);
    vec4 col_3 = texture(texture_3, UV * uv_scale);
	vec4 col_4 = texture(texture_4, UV * uv_scale);
    
    // Blend the textures based on the splatmap weight channels
    vec3 final_color = (col_1.rgb * weights.r  * weights.a) + (col_2.rgb * weights.g  * weights.a) + (col_3.rgb * weights.b  * weights.a)  + (col_4.rgb * (1.0-weights.a));
    
    ALBEDO = final_color;
}