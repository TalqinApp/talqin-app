// A page image with its ink black, on the GPU: lib/ui/mushaf/paper.dart's plainPixels, pixel for pixel (the same
// rules and roundings; test/paper_test.dart compares the two). Drawn at the image's own size, a pixel to a pixel.
//   uWords 1 (inside the words' boxes): the darkest channel; grey ink made black, unless black ink is within 2 pixels
//   (a black letter's soft edge stays as printed). uWords 0 (the ornament): its brightness, lighter the more coloured.
#version 460 core

#include <flutter/runtime_effect.glsl>

uniform vec2 uSize; // the image's size, in pixels
uniform float uWords;
uniform sampler2D uImage;

out vec4 fragColor;

// a pixel's channels as 0 to 255 ([p]: its centre, in pixels)
vec3 rgbAt(vec2 p) {
  return floor(texture(uImage, p / uSize).rgb * 255.0 + 0.5);
}

float darkest(vec3 c) {
  return min(c.r, min(c.g, c.b));
}

void main() {
  vec2 p = FlutterFragCoord().xy;
  vec3 c = rgbAt(p);
  float m = darkest(c);
  float v;
  if (uWords > 0.5) {
    // the darkest within 2 pixels (5 by 5); out of the image: its edge, already in the window
    float near = 255.0;
    for (int dy = -2; dy <= 2; dy++) {
      for (int dx = -2; dx <= 2; dx++) {
        vec2 q = clamp(p + vec2(float(dx), float(dy)), vec2(0.5), uSize - 0.5);
        near = min(near, darkest(rgbAt(q)));
      }
    }
    float grey = clamp(floor((m - 158.0) * 255.0 / (242.0 - 158.0) + 0.5), 0.0, 255.0);
    float t = clamp((near - 64.0) / 64.0, 0.0, 1.0);
    float w = floor(t * t * (3.0 - 2.0 * t) * 256.0 + 0.5);
    v = floor((m * (256.0 - w) + grey * w) / 256.0);
  } else {
    float hi = max(c.r, max(c.g, c.b));
    v = floor((77.0 * c.r + 150.0 * c.g + 29.0 * c.b) / 256.0) + floor((hi - m) * 7.0 / 10.0);
    v = min(v, 255.0);
  }
  fragColor = vec4(vec3(v / 255.0), 1.0);
}
