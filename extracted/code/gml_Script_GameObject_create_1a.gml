var _OBJ_NAME = object_get_name(object_index);
init_vars_go_1a();
init_vars_go_4a();
if (!is_undefined(ds_map_find_value(g.dm_go_scr, "_ini1" + _OBJ_NAME)))
{
    scr_init1 = ds_map_find_value(g.dm_go_scr, "_ini1" + _OBJ_NAME);
}
if (!is_undefined(scr_init1))
{
    script_execute(scr_init1);
}
if (!is_undefined(ds_map_find_value(g.dm_go_scr, "_ini2" + _OBJ_NAME)))
{
    scr_init2 = ds_map_find_value(g.dm_go_scr, "_ini2" + _OBJ_NAME);
}
if (!is_undefined(ds_map_find_value(g.dm_go_scr, "_updt" + _OBJ_NAME)))
{
    scr_update = ds_map_find_value(g.dm_go_scr, "_updt" + _OBJ_NAME);
}
if (!is_undefined(ds_map_find_value(g.dm_go_scr, "_udp" + _OBJ_NAME)))
{
    scr_udp = ds_map_find_value(g.dm_go_scr, "_udp" + _OBJ_NAME);
}
if (!is_undefined(ds_map_find_value(g.dm_go_scr, "_draw_" + _OBJ_NAME)))
{
    scr_draw = ds_map_find_value(g.dm_go_scr, "_draw_" + _OBJ_NAME);
}
if (!is_undefined(ds_map_find_value(g.dm_go_scr, "_iend" + _OBJ_NAME)))
{
    scr_inst_end = ds_map_find_value(g.dm_go_scr, "_iend" + _OBJ_NAME);
}
if (!is_undefined(ds_map_find_value(g.dm_go_scr, "_dstr" + _OBJ_NAME)))
{
    scr_destroy = ds_map_find_value(g.dm_go_scr, "_dstr" + _OBJ_NAME);
}
if (!is_undefined(ds_map_find_value(g.dm_go_scr, "_rmen_" + _OBJ_NAME)))
{
    scr_room_end = ds_map_find_value(g.dm_go_scr, "_rmen_" + _OBJ_NAME);
}
