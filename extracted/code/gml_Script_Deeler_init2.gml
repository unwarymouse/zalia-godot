ds_list_set(dl_sprites, 0, 141);
counter = 0;
drawYOff_DROPPED = 2;
HANG_DIST_DEF = 96;
var _spawn_datakey = dk_spawn;
if (!is_undefined(dk_spawn))
{
    _spawn_datakey = val(ds_map_find_value(f.dm_rando, "_Randomize_Enemy_Spawn" + dk_spawn + "_Spawn" + "_Datakey" + "_Randomized"), dk_spawn);
}
if (!is_undefined(_spawn_datakey))
{
    for (var _i = 1; _i <= 15; _i++)
    {
        var _val = val(ds_map_find_value(g.dm_spawn, _spawn_datakey + "_Data" + hex_str(_i)));
        if (is_string(_val))
        {
            var _pos = string_pos("_Distance", _val);
            if (_pos)
            {
                _pos += string_length("_Distance");
                _val = string_copy(_val, _pos, string_length(_val) - (_pos - 1));
                HANG_DIST_DEF = str_hex(_val);
                break;
            }
        }
    }
}
HANG_DIST_DEF -= drawYOff_DROPPED;
hangDist = HANG_DIST_DEF;
SPAWN_Y = yt;
targetY_up = SPAWN_Y;
targetY_dw = targetY_up + hangDist;
set_xlyt(id, xl, targetY_up);
Web_can_draw = 0;
dl_Web_y = ds_list_create();
ds_list_add(dl_Web_y, targetY_up);
ds_list_add(dl_Web_y, targetY_up);
ds_list_add(dl_Web_y, targetY_up);
switch (ver)
{
    case 1:
        switch (g.area_name)
        {
            case "_EastA_":
                ATTACK_LEVEL = 3;
                attack_level = ATTACK_LEVEL;
                break;
        }
        switch (g.area_name)
        {
            case "_EastA_":
                HP_IDX = 8;
                hp = ds_list_find_value(g.dl_HP, HP_IDX);
                break;
        }
        switch (g.area_name)
        {
            case "_EastA_":
                XP_IDX = 5;
                xp = ds_list_find_value(g.dl_XP, XP_IDX);
                break;
        }
        break;
    case 2:
        switch (g.area_name)
        {
            case "_EastA_":
                HP_IDX = 8;
                hp = ds_list_find_value(g.dl_HP, HP_IDX);
                break;
        }
        switch (g.area_name)
        {
            case "_EastA_":
                XP_IDX = 10;
                xp = ds_list_find_value(g.dl_XP, XP_IDX);
                break;
        }
        break;
}
