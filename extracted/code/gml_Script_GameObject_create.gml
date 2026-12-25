var _arg = 0;
var _XL = argument[_arg++];
var _YT = argument[_arg++];
var _OBJECT = argument[_arg++];
var _VERSION = argument[_arg++];
var _SPAWN_DATAKEY = -1;
if (argument_count > _arg)
{
    _SPAWN_DATAKEY = argument[_arg++];
}
var _PALETTE_IDX = -1;
if (argument_count > _arg)
{
    _PALETTE_IDX = argument[_arg++];
}
var _DIALOGUE_DATAKEY = -1;
if (argument_count > _arg)
{
    _DIALOGUE_DATAKEY = argument[_arg++];
}
with (instance_create(_XL, _YT, _OBJECT))
{
    GameObject_create_1a();
    ver = _VERSION;
    var _OBJ_NAME = object_get_name(object_index);
    var _OBJVER = _OBJ_NAME + hex_str(ver);
    state = state_NORMAL;
    GameObject_create_2a(_SPAWN_DATAKEY);
    if (!is_undefined(dk_spawn))
    {
        var _val = ds_map_find_value(g.dm_spawn, dk_spawn + "_Qualified" + "_Quest" + "_Nums");
        if (!is_undefined(_val) && is_string(_val) && !string_pos(hex_str(f.quest_num), _val))
        {
            state = 0;
            return -4;
        }
    }
    GO_set_prop_values();
    GameObject_create_3a(_OBJVER);
    if (!is_undefined(dk_spawn) && !is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Dialogue" + "_Datakey")))
    {
        dialogue_datakey = ds_map_find_value(g.dm_spawn, dk_spawn + "_Dialogue" + "_Datakey");
    }
    spawn_xl = _XL;
    spawn_yt = _YT;
    set_xy(id, spawn_xl + sprite_index_xoff, spawn_yt + sprite_index_yoff);
    facing_dir = dir_to_pc_1();
    hspd = (8 * facing_dir) & 255;
    if (is_ancestor(object_index, 253))
    {
        scr_step = scr_update;
        facing_dir = 1;
        xScale = facing_dir;
        hspd = 0;
        vspd = 0;
    }
    else if (is_ancestor(object_index, 260))
    {
        scr_step = scr_update;
        challenge_id = _OBJVER;
        facing_dir = 1;
        xScale = facing_dir;
        hspd = 0;
    }
    else if (is_ancestor(object_index, 151))
    {
        var _SPRITE = val(ds_map_find_value(g.dm_ITEM, _OBJVER + "_Sprite"), 562);
        GO_sprite_init(_SPRITE);
        ITEM_BIT = val(ds_map_find_value(g.dm_ITEM, _OBJ_NAME + "_Bit"), ITEM_BIT);
        ITEM_TYPE = val(ds_map_find_value(g.dm_ITEM, object_get_name(object_index) + "_Item" + "_Type"), "undefined");
        IS_HOLD_ITEM = val(ds_map_find_value(g.dm_ITEM, _OBJ_NAME + "_Hold" + "_Item"));
        facing_dir = 1;
        xScale = facing_dir;
        hspd = 0;
        if (!IS_HOLD_ITEM)
        {
            global.pc.Disguise_enabled = 0;
        }
    }
    else if (is_ancestor(object_index, 25))
    {
        facing_dir = dir_to_pc_(id);
    }
    if (is_ancestor(object_index, 23))
    {
        update_idx = add_to_update_list_b1(id);
        if (update_idx == -1 || g.encounter_type & g.ENC_FARY)
        {
            state = 0;
            return -4;
        }
        if (g.mod_REFLECT_more_obj)
        {
            var _DATAKEY = _OBJVER + "_REFLECT" + "_Vulnerable";
            dl_ProjVuln = ds_list_create();
            var _i = 0;
            while (!is_undefined(ds_map_find_value(g.dm_go_prop, _DATAKEY + hex_str(++_i))))
            {
                ds_list_add(dl_ProjVuln, ds_map_find_value(g.dm_go_prop, _DATAKEY + hex_str(_i)));
            }
        }
    }
    else if (is_ancestor(object_index, 116))
    {
        var _COUNT = ds_list_size(g.go_mgr.dl_gob2);
        for (var _i = 0; _i < _COUNT; _i++)
        {
            if (is_undefined(ds_list_find_value(g.go_mgr.dl_gob2, _i)) || !instance_exists(ds_list_find_value(g.go_mgr.dl_gob2, _i)) || !ds_list_find_value(g.go_mgr.dl_gob2, _i).state)
            {
                ds_list_set(g.go_mgr.dl_gob2, _i, id);
                break;
            }
        }
        if (ds_list_find_index(g.go_mgr.dl_gob2, id) == -1)
        {
            ds_list_add(g.go_mgr.dl_gob2, id);
        }
        update_idx = ds_list_find_index(g.go_mgr.dl_gob2, id);
        g.go_mgr.uIdxSwap_gob = -1;
        if (global.pc.Disguise_enabled)
        {
            if (is_ancestor(object_index, 147) || is_ancestor(object_index, 149))
            {
                global.pc.Disguise_enabled = 0;
            }
        }
    }
    if (!is_undefined(scr_init2))
    {
        script_execute(scr_init2);
    }
    if (!is_undefined(dk_spawn) && !is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Depth")))
    {
        GO_depth_init(ds_map_find_value(g.dm_spawn, dk_spawn + "_Depth"));
    }
    if (_PALETTE_IDX != -1)
    {
        GO_init_palidx(_PALETTE_IDX);
    }
    if (!is_undefined(dk_spawn) && !is_undefined(ds_map_find_value(g.dm_spawn, dk_spawn + "_Palette")))
    {
        var _val = ds_map_find_value(g.dm_spawn, dk_spawn + "_Palette");
        change_pal(strReplaceAt(p.pal_rm_new, get_pal_pos(palidx), string_length(_val), _val));
    }
    if (_DIALOGUE_DATAKEY != -1)
    {
        dialogue_datakey = _DIALOGUE_DATAKEY;
    }
    set_hspd_dir();
    hspd_dir_spawn = hspd_dir;
    set_vspd_dir();
    vspd_dir_spawn = vspd_dir;
    setCSOffsets();
    update_draw_xy();
    update_body_hb_1a();
    if (g.town_name == "_Bulblin" && global.pc.Disguise_enabled && is_ancestor(object_index, 23))
    {
        state = 0;
    }
    if (!is_undefined(scr_init3))
    {
        script_execute(scr_init3);
    }
    db_GO_create_1a(id);
    return id;
}
return -4;
