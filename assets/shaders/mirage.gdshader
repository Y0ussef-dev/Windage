shader_type canvas_item;
// Heat mirage: each texel row slides sideways by a whole texel, so the shimmer
// stays pixel-art crisp instead of smearing. strength = max offset in texels.
uniform float strength = 0.0;

void fragment() {
	float row = floor(UV.y / TEXTURE_PIXEL_SIZE.y);
	// long, slow wave: neighbouring rows move together, so it reads as haze, not glitch
	float off = round(sin(row * 0.32 + TIME * 2.6) * strength);
	COLOR = texture(TEXTURE, UV + vec2(off * TEXTURE_PIXEL_SIZE.x, 0.0));
}
