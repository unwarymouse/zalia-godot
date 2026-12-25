var _brightness = ((argument0 >> 0) & 255) * 0.2126;
_brightness += (((argument0 >> 8) & 255) * 0.7152);
_brightness += (((argument0 >> 16) & 255) * 0.0722);
_brightness = floor(_brightness);
return _brightness;
