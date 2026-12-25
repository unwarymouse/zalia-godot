counter = (counter + 1) & 255;
if (counter)
{
    exit;
}
var _count = 0;
with (NPC)
{
    _count += !!state;
    if (_count >= other.LIMIT)
    {
        exit;
    }
}
var _VER = (rand() & 3) + 1;
var _dir = Input.held & 3;
if (!_dir)
{
    _dir = _VER - 1;
}
_dir &= 1;
if (_dir)
{
    _dir = -1;
}
else
{
    _dir = 1;
}
var _xl;
if (!_dir)
{
    _xl = (viewXR() - 1) + 8;
}
else
{
    _xl = viewXL() - 32;
}
var _yt = cam_yb_max() - 8;
_yt = get_ground_y(_xl + 8, _yt, -1, _yt, 3);
_yt -= 32;
with (GameObject_create(_xl, _yt, 138, 1))
{
    var _use_costume = global.Halloween1_enabled && !irandom(3);
    counter = 0;
    facing_dir = _dir;
    switch (_VER)
    {
        case 1:
            if (g.town_name == "_Bulblin")
            {
                GO_init_palidx(global.PI_MOB_BLU);
                sprite_datakey = "_Geru";
            }
            else
            {
                GO_init_palidx(global.PI_MOB_PUR);
                sprite_datakey = "_Jack";
                if (_use_costume)
                {
                    if (irandom(1))
                    {
                        sprite_datakey = "_Castlevania02_NPC01";
                    }
                    else
                    {
                        sprite_datakey = "_Castlevania02_Enemy01";
                    }
                }
            }
            hspd = 16;
            break;
        case 2:
            if (g.town_name == "_Bulblin")
            {
                GO_init_palidx(global.PI_MOB_RED);
                sprite_datakey = "_Goriya";
            }
            else
            {
                GO_init_palidx(global.PI_MOB_RED);
                sprite_datakey = "_Zoey";
                if (_use_costume)
                {
                    if (irandom(1))
                    {
                        sprite_datakey = "_Castlevania02_NPC02";
                    }
                    else
                    {
                        sprite_datakey = "_Castlevania02_Enemy02";
                    }
                }
            }
            hspd = 12;
            break;
        case 3:
            if (g.town_name == "_Bulblin")
            {
                GO_init_palidx(global.PI_MOB_RED);
                sprite_datakey = "_Daira";
            }
            else
            {
                GO_init_palidx(global.PI_MOB_RED);
                sprite_datakey = "_Barb";
                if (_use_costume)
                {
                    if (irandom(1))
                    {
                        sprite_datakey = "_Castlevania02_NPC03";
                    }
                    else
                    {
                        sprite_datakey = "_Castlevania02_Enemy03";
                    }
                }
            }
            hspd = 8;
            break;
        case 4:
            if (g.town_name == "_Bulblin")
            {
                GO_init_palidx(global.PI_MOB_BLU);
                sprite_datakey = "_Moblin";
            }
            else
            {
                GO_init_palidx(global.PI_MOB_PUR);
                sprite_datakey = "_Jill";
                if (_use_costume)
                {
                    if (irandom(1))
                    {
                        sprite_datakey = "_Castlevania02_NPC04";
                    }
                    else
                    {
                        sprite_datakey = "_Castlevania02_Enemy04";
                    }
                }
            }
            hspd = 12;
            break;
    }
    if (!is_undefined(sprite_datakey))
    {
        GO_sprite_init(val(ds_map_find_value(g.dm_NPC, "_Sprite" + sprite_datakey + "01"), 0));
    }
    if (sprite_datakey == "_Girubokku")
    {
        hspd = 16;
    }
    hspd = (hspd * facing_dir) & 255;
    set_hspd_dir();
    hspd_dir_spawn = hspd_dir;
    dialogue_datakey = "02_";
    if (g.town_name == "_Bulblin")
    {
        dialogue_datakey += "4";
    }
    else
    {
        dialogue_datakey += "0";
    }
    var _val = !is_undefined(g.town_name) && isVal(g.town_name, "_Nabooru", "_Darunia", "_New_Kasuto", "_Old_Kasuto");
    _val = _val << 2;
    _val = string_copy(hex_str((_VER - 1) + _val), 2, 1);
    dialogue_datakey += (_val + "_");
    if (global.Halloween1_enabled)
    {
        dialogue_datakey = val(ds_map_find_value(g.DIALOGUE_WINDOW.dm_dialogue, "_Halloween" + dialogue_datakey), dialogue_datakey);
    }
    var _Y = yt;
    _Y = get_ground_y(x, _Y, 1, _Y, 3);
    _Y -= hh_;
    set_xy(id, x, _Y);
}
