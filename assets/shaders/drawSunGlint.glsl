uniform Image drawData;
uniform float radius;
uniform vec3 transform;
uniform vec2 scale;

vec4 position(mat4 transformProjection, vec4 vertexPosition)
{
    vec2 origin = vec2(128.0);

    vec3 positionData = Texel(drawData, vec2(0, 0)).rgb;
    float percentage = 1-positionData.x*positionData.x;
    vec2 offset = (positionData.yz-0.5)*2;

    float x = transform.x + offset.x*radius;
    float y = transform.y + offset.y*radius;
    float rotation = transform.z;

    float c = cos(rotation);
    float s = sin(rotation);

    vec2 p = vertexPosition.xy - origin;
    p *= scale * vec2(
        (1 + abs(offset.y*1.0))*percentage,
        (1 + abs(offset.x*1.5))*percentage
    );
    p = vec2(
        p.x * c - p.y * s,
        p.x * s + p.y * c
    );
    p += vec2(x, y);
    vertexPosition.xy = p;

    return transformProjection * vertexPosition;
}