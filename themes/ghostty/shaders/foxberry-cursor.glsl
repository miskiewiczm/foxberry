// Foxberry cursor for Ghostty: the block cursor with rounded corners, as a label on the desk slides,
// and a pale patch instead of the hollow frame in a window without focus.
//
// Ghostty draws the cursor itself, with the colors of the theme (cursor-color, cursor-text) or the
// ones a program sets; this shader only shapes it, so without it you get the same cursor, square.
//
//   custom-shader = shaders/foxberry-cursor.glsl
//   custom-shader-animation = false
//   cursor-style = block
//   shell-integration-features = no-cursor
//
// Needs Ghostty 1.3 or newer. Part of Foxberry, a light Nord theme. MIT license; see LICENSE.

const float RADIUS    = 0.27;  // corner radius, as a share of the cell width
const float GAP       = 0.07;  // free space above and below, as a share of the cell height
const float UNFOCUSED = 0.28;  // strength of the color without focus
const int   MAX_FRAME = 16;    // the thickest hollow frame looked for, in pixels

vec4 tex(vec2 p) { return texture(iChannel0, p / iResolution.xy); }
bool same(vec3 a, vec3 b) { return all(lessThan(abs(a - b), vec3(0.02))); }

// Depending on the platform and alpha-blending, the picture comes in linear or in plain sRGB, while
// the colors of the theme are always plain sRGB.
vec3 toLinear(vec3 c) { return mix(c / 12.92, pow((c + 0.055) / 1.055, vec3(2.4)), step(0.04045, c)); }
vec3 toPlain(vec3 c) { return mix(c * 12.92, 1.055 * pow(max(c, 0.0), vec3(1.0 / 2.4)) - 0.055, step(0.0031308, c)); }
float offBackground(vec3 c) {
    return min(distance(c, iBackgroundColor), distance(c, toLinear(iBackgroundColor)));
}

// The cell without the cursor: the pixels beside it, at the same height. Of the two sides, the one
// closer to the background wins, as the other may be a letter.
vec3 beside(vec2 p, vec2 c, vec2 h) {
    vec3 l = tex(vec2(c.x - h.x - 0.5, p.y)).rgb;
    vec3 r = tex(vec2(c.x + h.x + 0.5, p.y)).rgb;
    return offBackground(l) <= offBackground(r) ? l : r;
}

// The width of the hollow frame that Ghostty draws without focus. Along the diagonals of the cell
// the pixels of the frame have one color, and past it comes the background.
float frameWidth(vec2 c, vec2 h) {
    vec2 k = h - 0.5;
    vec3 f = tex(c + k).rgb;
    if (!same(f, tex(c - k).rgb) || !same(f, tex(c + k * vec2(1.0, -1.0)).rgb)
        || !same(f, tex(c + k * vec2(-1.0, 1.0)).rgb)) return 0.0;
    int n = int(min(float(MAX_FRAME), min(h.x, h.y)));
    for (int i = 1; i < n; i++) {
        vec2 d = k - float(i);
        if (!same(f, tex(c + d).rgb) && !same(f, tex(c - d).rgb)) return float(i);
    }
    return 0.0;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    fragColor = tex(fragCoord);
    if (iCursorVisible == 0 || iCurrentCursor.z <= 0.0) return;
    // a bar or an underline stays as Ghostty draws it; without focus every shape is a frame
    if (iFocus != 0 && iCurrentCursorStyle != CURSORSTYLE_BLOCK) return;

    vec2 h = 0.5 * iCurrentCursor.zw;
    vec2 c = iCurrentCursor.xy + vec2(h.x, -h.y);
    vec2 d = abs(fragCoord - c);
    if (d.x > h.x || d.y > h.y) return;

    vec3 empty = beside(fragCoord, c, h);
    vec3 col = fragColor.rgb;
    if (iFocus == 0) {
        // the frame hides the edge of the cell; a letter rarely reaches it
        float w = frameWidth(c, h);
        if (w > 0.0 && (d.x > h.x - w || d.y > h.y - w)) col = empty;
        fragColor.rgb = col;
        // the color goes behind the letter: the closer a pixel is to the background, the more of it.
        // The frame, drawn in the color of the cursor, tells whether the picture is linear
        vec3 hue = iCurrentCursorColor.rgb;
        vec3 seen = tex(c + h - 0.5).rgb;
        bool linear = w > 0.0 && distance(seen, toLinear(hue)) < distance(seen, hue);
        vec3 a = linear ? toPlain(col) : col;
        vec3 b = linear ? toPlain(empty) : empty;
        float ink = clamp(distance(a, b) / max(distance(iForegroundColor, iBackgroundColor), 0.01), 0.0, 1.0);
        a = mix(a, hue, UNFOCUSED * (1.0 - ink));
        col = linear ? toLinear(a) : a;
    }

    // a rounded box
    float r = RADIUS * 2.0 * h.x;
    vec2 q = d - (h - vec2(0.0, GAP * 2.0 * h.y) - r);
    float dist = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
    fragColor.rgb = mix(empty, col, clamp(0.5 - dist, 0.0, 1.0));
}
