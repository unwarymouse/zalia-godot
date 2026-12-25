var _area_name_copy = g.area_name;
var _rm_num_copy = g.rm_num;
var _enc_type_copy = g.encounter_type;
var _STR_Enc_Strong = "";
g.area_name = "_PalcG_";
var _area = g.area_name;
show_debug_message("");
show_debug_message("");
var _str = "var _area, _rm;";
show_debug_message(_str);
show_debug_message("");
show_debug_message("");
show_debug_message("");
show_debug_message("// *****************************************************************************");
_str = "// ";
_str += "-----------------------------";
_str += ("  _Area" + _area + "  ");
_str += "-----------------------------";
show_debug_message(_str);
show_debug_message("// *****************************************************************************");
show_debug_message("");
_str = "_area = Area";
_str += string_copy(_area, 1, string_length(_area) - 1);
_str += ";";
show_debug_message(_str);
show_debug_message("");
show_debug_message("");
show_debug_message("");
for (var i = 0; i < 256; i++)
{
    g.rm_num = i;
    db_spawnData_Automate_code_1b(1);
}
g.area_name = _area_name_copy;
g.rm_num = _rm_num_copy;
g.encounter_type = _enc_type_copy;
