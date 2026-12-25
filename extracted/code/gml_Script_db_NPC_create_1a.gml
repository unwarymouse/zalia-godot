var _e = argument0;
sdm("");
var _str = "";
_str += ("SPAWN NPC, id " + string(_e.id) + ".  ");
_str += ("x $" + hex_str(_e.xl) + "  y $" + hex_str(_e.yt) + ".  ");
_str += ("sprite_index '" + sprite_get_name(_e.sprite_index) + "'  ");
sdm(_str);
sdm("");
sdm("---------------------------------------");
