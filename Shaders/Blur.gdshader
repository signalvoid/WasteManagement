shader_type canvas_item;

uniform float lod: hint_range(0.0, 5.0) = 2.0;
uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear_mipmap;

void fragment() {
    // SCREEN_TEXTURE reads the pixels behind the ColorRect
    // textureLod applies the blur based on the 'lod' value
    COLOR = textureLod(SCREEN_TEXTURE, SCREEN_UV, lod);
}