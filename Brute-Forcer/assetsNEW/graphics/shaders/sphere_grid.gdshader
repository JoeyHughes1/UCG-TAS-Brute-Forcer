shader_type canvas_item;

vec3 vectorToSphere(vec2 uv, float distanceToCenter ){
    vec2 toPixelProject = vec2(uv.x-0.5, uv.y-0.5);
    float zDistance = sqrt(pow(distanceToCenter,2.0) - (pow(toPixelProject.x,2.0)+pow(toPixelProject.y, 2.0)));
    return vec3(toPixelProject.x, toPixelProject.y, zDistance+0.0);
}

void fragment() {
	// Normalized pixel coordinates (from 0 to 1)
    float distanceToCenter = 1.0;
    if( sqrt(pow(UV.x - 0.5, 2.0) + pow(UV.y-0.5, 2.0)) > distanceToCenter ){
        COLOR = vec4(0.0, 0.0, 0.0, 1);
    } else {

    vec3 upAxis = vec3(0.0, -distanceToCenter, 0.0);
    vec3 pixelPoint = vectorToSphere(UV, distanceToCenter);
    vec3 polarPoint = vec3(sin(TIME/7.0)*0.5, 0.0, cos(TIME/7.0)*0.5);

    // I have made mistake, so its fix witout looking on epressions
    vec3 swap = pixelPoint;
    pixelPoint = polarPoint;
    polarPoint  = swap;

    vec3 toPolar = polarPoint - pixelPoint;
    vec3 toPixel = normalize(pixelPoint); // defined just for
    float angleA = acos(dot(toPolar, -toPixel)/(length(toPolar)*length(toPixel)));
    float angleB = radians(90.0) - angleA;
    float projectDistance = sin(angleB)*length(toPolar);
    vec3 projectedPolarPoint = polarPoint + normalize(toPixel)*projectDistance;
    vec3 projectedToPolar = (projectedPolarPoint - pixelPoint);
    vec3 product1 = cross(upAxis, toPixel);
    vec3 product2 = cross(toPixel, product1);
    float angleG = acos(dot(product1, projectedToPolar)/(length(product1)*length(projectedToPolar)));
    float angleSign = dot(product2, projectedToPolar) > 0.0 ? 1.0 : -1.0;
    float turnSign = length(toPolar) > sqrt(length(toPixel)*length(toPixel) + length(toPixel)*length(toPixel)) ? 1.0 : -1.0;

    float polarAngle = ((angleG * angleSign) + PI) / (2.0*PI) + (TIME/30.0*turnSign);
    float polarDistance = acos(dot(pixelPoint, polarPoint)/(length(pixelPoint)*length(polarPoint)))*distanceToCenter;
    COLOR.rg = vec2(polarAngle, polarDistance);
	}
}