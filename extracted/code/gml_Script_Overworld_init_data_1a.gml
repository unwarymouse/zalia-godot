var _OWRC = argument[0];
var _OW_CLM = (_OWRC >> 0) & 255;
var _OW_ROW = (_OWRC >> 8) & 255;
var _OWRC_ = hex_str(_OWRC);
_OWRC_ = string_repeat("0", 4 - string_length(_OWRC_)) + _OWRC_;
show_debug_message("_owrc=$" + _OWRC_ + ";" + " _owrc_=hex_str(_owrc,4);");
