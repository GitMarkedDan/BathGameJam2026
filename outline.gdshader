shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;

uniform sampler2D texture_albedo : source_color, filter_linear_mipmap;
uniform vec4 outline_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float outline_thickness : hint_range(0.0, 0.05) = 0.005;
uniform int samples : hint_range(4, 16) = 100; // Number of directions in the circle

void fragment() {
    vec4 center_color = texture(texture_albedo, UV);
    
    // If the center is transparent, check around it radially for a solid pixel
    if (center_color.a < 0.1) {
        float max_alpha = 0.0;
        float step_angle = 6.28318530718 / float(samples);
        
        // Sample in a circle
        for (int i = 0; i < samples; i++) {
            float angle = float(i) * step_angle;
            vec2 offset = vec2(cos(angle), sin(angle)) * outline_thickness;
            float neighbor_alpha = texture(texture_albedo, UV + offset).a;
            max_alpha = max(max_alpha, neighbor_alpha);
        }
        
        // If we found a neighbor belonging to the sprite, draw the outline
        if (max_alpha > 0.1) {
            ALBEDO = outline_color.rgb;
            ALPHA = outline_color.a;
        } else {
            discard;
        }
    } else {
        // Inside the sprite:
        // Use 'discard;' for just the outline, 
        // Or use the lines below if you want the original texture inside the outline:
        // ALBEDO = center_color.rgb;
        // ALPHA = center_color.a;
        discard;
    }
}