if (!string_length(p.pal_rm_curr) || !val(ds_map_find_value(SaveFileRandoInfo_dm, "_Need_Surface")))
{
    exit;
}
var _seed = 0;
var _DIST1 = sprite_get_width(FONT_SPRITE1);
var _DIST2 = _DIST1 + 1;
var _DIST3 = 4;
var _DIST4 = _DIST2 + _DIST3;
var _Area_PAD = 2;
var _Area_W = 128;
var _Area_XR = viewW() - 8;
var _Area_YT = 8;
var _Area1_XL = 0;
var _Area1_XC = _Area1_XL + (_Area_W >> 1);
var _Area1_XR = _Area1_XL + _Area_W;
var _Area2_XR = viewW();
var _Area2_XL = _Area2_XR - _Area_W;
var _Area2_XC = _Area2_XL + (_Area_W >> 1);
var _XL1 = _Area1_XL + _Area_PAD;
var _XL2 = _Area2_XL + _Area_PAD;
var _FONT_SPRITE2 = 654;
var _FONT_SPRITE3 = 654;
var _ITEM_PAD = 2;
var _spell_name = undefined;
var _spell_bit = 0;
var _PI1 = global.PI_BGR1;
for (var _i = 0; _i < 3; _i++)
{
    var _file_num = _i + 1;
    var _datakey0 = "_Save_File" + hex_str(_file_num);
    if (val(ds_map_find_value(SaveFileRandoInfo_dm, _datakey0 + "_Need" + "_Surface")))
    {
        if (is_undefined(ds_map_find_value(SaveFileRandoInfo_dm, _datakey0 + "_Surface")) || !surface_exists(ds_map_find_value(SaveFileRandoInfo_dm, _datakey0 + "_Surface")))
        {
            var _data = ds_map_find_value(SaveFileRandoInfo_dm, _datakey0 + "_Rando" + "_Settings");
            if (!is_undefined(_data))
            {
                var _dm_rando_settings = json_decode(_data);
                if (_dm_rando_settings != -1)
                {
                    var _SURF = surface_create(SaveFileRandoInfo_SURF_W, SaveFileRandoInfo_SURF_H);
                    surface_set_target(_SURF);
                    draw_clear_alpha(c_black, 0);
                    _spell_name = undefined;
                    _spell_bit = 0;
                    _seed = 0;
                    pal_swap_set(global.palette_image, PI_MENU1);
                    var _y;
                    for (var _j = 0; _j < 2; _j++)
                    {
                        if (_j)
                        {
                            _x = _XL2;
                        }
                        else
                        {
                            _x = _XL1;
                        }
                        _y = _Area_YT;
                        _font_sprite = FONT_SPRITE1;
                        _text = ds_list_find_value(f.dl_save_names, _file_num - 1);
                        _text += " - RANDO INFO";
                        draw_text_(_x, _y, _text, _font_sprite);
                        _y += _DIST2;
                        _val = sprite_get_width(_font_sprite);
                        _count = (_Area_W - (_Area_PAD << 1)) div _val;
                        _count += 1;
                        _text = string_repeat("-", _count);
                        draw_text_(_x, _y, _text, _font_sprite);
                    }
                    _y += _DIST3;
                    var _YT1 = _y;
                    var _xl0 = _XL1;
                    var _xc0 = _Area1_XC;
                    var _x = _xl0;
                    _y += _DIST2;
                    _y += 1;
                    var _font_sprite = FONT_SPRITE1;
                    var _text = "SEED:";
                    draw_text_(_x, _y, _text, _font_sprite);
                    _y += _DIST3;
                    _x += (string_length(_text) * sprite_get_width(_font_sprite));
                    _x += 6;
                    var _y1 = _y - 1;
                    _seed = val(ds_map_find_value(SaveFileRandoInfo_dm, _datakey0 + "_Seed" + "_Quest" + "01"));
                    Rando_draw_seed(_x, _y1, _seed, 2);
                    _y += _DIST3;
                    if (val(ds_map_find_value(_dm_rando_settings, "_Randomize_Item_Locations")))
                    {
                        _y += _DIST2;
                        _y += 3;
                        _text = "_ITEM RANDO_";
                        _font_sprite = _FONT_SPRITE2;
                        var _char_w = sprite_get_width(_font_sprite);
                        var _char_limit = _Area_W div _char_w;
                        _x = _xc0 - ((string_length(_text) * _char_w) >> 1);
                        draw_text_(_x, _y, _text, _font_sprite);
                        _val = val(ds_map_find_value(_dm_rando_settings, "_LimitObscure"));
                        if (_val)
                        {
                            _text = "LIMIT OBSCURE LOCATIONS";
                            _len = string_length(_text);
                            if (_len > _char_limit)
                            {
                                _text = string_copy(_text, 1, _char_limit - 2) + "..";
                            }
                            _x = _xl0;
                            _y += _DIST2;
                            draw_text_(_x, _y, _text, FONT_SPRITE1);
                        }
                        _val = val(ds_map_find_value(_dm_rando_settings, "_DarkRoom_Difficulty"));
                        _x = _xl0;
                        _y += _DIST2;
                        _text = "DARKROOM DIFFICULTY:";
                        var _len = string_length(_text);
                        if ((_len + 1) > _char_limit)
                        {
                            _text = string_copy(_text, 1, _char_limit - 3) + "..";
                        }
                        _text += string(_val);
                        draw_text_(_x, _y, _text, FONT_SPRITE1);
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Item_Location_Hint"));
                        if (_val)
                        {
                            _x = _xl0;
                            _y += _DIST2;
                            _text = "ITEM LOCATION HINTS";
                            _len = string_length(_text);
                            if (_len > _char_limit)
                            {
                                _text = string_copy(_text, 1, _char_limit - 2) + "..";
                            }
                            draw_text_(_x, _y, _text, FONT_SPRITE1);
                        }
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Zelda_Hint"));
                        if (_val)
                        {
                            _x = _xl0;
                            _y += _DIST2;
                            _text = "ZELDA HINT: ";
                            switch (_val)
                            {
                                case 1:
                                    _text += "FLUTE";
                                    break;
                                case 2:
                                    _text += "ALLKEY";
                                    break;
                                case 3:
                                    _text += "JUMP TOWN";
                                    break;
                            }
                            _len = string_length(_text);
                            if (_len > _char_limit)
                            {
                                _text = string_copy(_text, 1, _char_limit - 2) + "..";
                            }
                            draw_text_(_x, _y, _text, FONT_SPRITE1);
                        }
                        _x = _xl0;
                        _y += _DIST2;
                        _text = "SHUFFLE POOL:";
                        draw_text_(_x, _y, _text, FONT_SPRITE1);
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Item_Locations"));
                        if (_val)
                        {
                            _x = _xl0;
                            _y += _DIST2;
                            _text = " ITEM LOCATIONS";
                            draw_text_(_x, _y, _text, _FONT_SPRITE3, _PI1);
                        }
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_PBAG_Locations"));
                        if (_val)
                        {
                            _x = _xl0;
                            _y += _DIST2;
                            _text = " PBAG LOCATIONS";
                            draw_text_(_x, _y, _text, _FONT_SPRITE3, _PI1);
                        }
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Key_Locations"));
                        if (_val)
                        {
                            _x = _xl0;
                            _y += _DIST2;
                            _text = " KEY LOCATIONS";
                            draw_text_(_x, _y, _text, _FONT_SPRITE3, _PI1);
                        }
                    }
                    _y += _DIST3;
                    if (val(ds_map_find_value(_dm_rando_settings, "_Randomize_Spell_Locations")) || val(ds_map_find_value(_dm_rando_settings, "_Randomize_Spell_Cost")))
                    {
                        _y += _DIST2;
                        _y += 2;
                        _text = "_SPELL RANDO_";
                        _font_sprite = _FONT_SPRITE2;
                        _x = _xc0 - ((string_length(_text) * sprite_get_width(_font_sprite)) >> 1);
                        draw_text_(_x, _y, _text, _font_sprite);
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Spell_Cost"));
                        if (_val)
                        {
                            _x = _xl0;
                            _y += _DIST2;
                            _text = "SPELL COSTS";
                            draw_text_(_x, _y, _text, FONT_SPRITE1);
                        }
                        if (val(ds_map_find_value(_dm_rando_settings, "_Randomize_Spell_Locations")))
                        {
                            _x = _xl0;
                            _y += _DIST2;
                            _text = "SPELL LOCATIONS";
                            draw_text_(_x, _y, _text, FONT_SPRITE1);
                        }
                    }
                    _y += _DIST3;
                    if (val(ds_map_find_value(_dm_rando_settings, "_Randomize_Dungeon_Locations")) || val(ds_map_find_value(_dm_rando_settings, "_Randomize_Dungeon_Boss")) || val(ds_map_find_value(_dm_rando_settings, "_Randomize_Dungeon_Room")))
                    {
                        _y += _DIST2;
                        _y += 2;
                        _text = "_DUNGEON RANDO_";
                        _font_sprite = _FONT_SPRITE2;
                        _x = _xc0 - ((string_length(_text) * sprite_get_width(_font_sprite)) >> 1);
                        draw_text_(_x, _y, _text, _font_sprite);
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Dungeon_Locations"));
                        if (_val)
                        {
                            _x = _xl0;
                            _y += _DIST2;
                            _text = "DUNGEON LOCATIONS";
                            draw_text_(_x, _y, _text, FONT_SPRITE1);
                        }
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Dungeon_Boss"));
                        if (_val)
                        {
                            _x = _xl0;
                            _y += _DIST2;
                            _text = "DUNGEON BOSSES";
                            draw_text_(_x, _y, _text, FONT_SPRITE1);
                        }
                    }
                    _y += _DIST3;
                    if (val(ds_map_find_value(_dm_rando_settings, "_Randomize_Town_Locations")))
                    {
                        _y += _DIST2;
                        _y += 2;
                        _text = "_TOWN RANDO_";
                        _font_sprite = _FONT_SPRITE2;
                        _x = _xc0 - ((string_length(_text) * sprite_get_width(_font_sprite)) >> 1);
                        draw_text_(_x, _y, _text, _font_sprite);
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Town_Locations"));
                        if (_val)
                        {
                            _x = _xl0;
                            _y += _DIST2;
                            _text = "TOWN LOCATIONS";
                            draw_text_(_x, _y, _text, FONT_SPRITE1);
                        }
                    }
                    _y += _DIST3;
                    if (val(ds_map_find_value(_dm_rando_settings, "_Randomize_Enemy_Method")))
                    {
                        _y += _DIST2;
                        _y += 2;
                        _text = "_ENEMY RANDO_";
                        _font_sprite = _FONT_SPRITE2;
                        _x = _xc0 - ((string_length(_text) * sprite_get_width(_font_sprite)) >> 1);
                        draw_text_(_x, _y, _text, _font_sprite);
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Enemy_Difficulty"));
                        _x = _xl0;
                        _y += _DIST2;
                        _text = "ENEMY DIFFICULTY: " + string(_val);
                        draw_text_(_x, _y, _text, FONT_SPRITE1);
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Enemy_Method"));
                        _x = _xl0;
                        _y += _DIST2;
                        switch (_val)
                        {
                            case 1:
                                _text = "SPAWN LOCATIONS";
                                break;
                            case 2:
                                _text = "ENEMY TYPES";
                                break;
                        }
                        draw_text_(_x, _y, _text, FONT_SPRITE1);
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Enemy_Spawner"));
                        if (_val)
                        {
                            _x = _xl0;
                            _y += _DIST2;
                            _text = "SPAWNER LOCATIONS";
                            draw_text_(_x, _y, _text, FONT_SPRITE1);
                        }
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Enemy_ENIGMA"));
                        if (_val)
                        {
                            _x = _xl0;
                            _y += _DIST2;
                            _text = "ENIGMA REACTION";
                            draw_text_(_x, _y, _text, FONT_SPRITE1);
                        }
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Enemy_HP"));
                        if (_val)
                        {
                            _x = _xl0;
                            _y += _DIST2;
                            _text = "HP AMOUNTS";
                            draw_text_(_x, _y, _text, FONT_SPRITE1);
                        }
                        _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Enemy_Damage"));
                        if (_val)
                        {
                            _x = _xl0;
                            _y += _DIST2;
                            _text = "DAMAGE AMOUNTS";
                            draw_text_(_x, _y, _text, FONT_SPRITE1);
                        }
                    }
                    _xl0 = _XL2;
                    _xc0 = _Area2_XC;
                    _y = _YT1;
                    _y += _DIST2;
                    _text = "_VARIOUS RANDO_";
                    _font_sprite = _FONT_SPRITE2;
                    _x = _xc0 - ((string_length(_text) * sprite_get_width(_font_sprite)) >> 1);
                    draw_text_(_x, _y, _text, _font_sprite);
                    var _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Level_Cost"));
                    if (_val)
                    {
                        _x = _xl0;
                        _y += _DIST2;
                        _text = "LEVEL COSTS";
                        draw_text_(_x, _y, _text, FONT_SPRITE1);
                    }
                    _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_XP"));
                    if (_val)
                    {
                        _x = _xl0;
                        _y += _DIST2;
                        _text = "XP AMOUNTS";
                        draw_text_(_x, _y, _text, FONT_SPRITE1);
                    }
                    _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Palette"));
                    if (_val)
                    {
                        _x = _xl0;
                        _y += _DIST2;
                        _text = "COLORS";
                        draw_text_(_x, _y, _text, FONT_SPRITE1);
                    }
                    _val = val(ds_map_find_value(_dm_rando_settings, "_Randomize_Dungeon_Tileset_"));
                    if (_val)
                    {
                        _x = _xl0;
                        _y += _DIST2;
                        _text = "DUNGEON TILESETS";
                        draw_text_(_x, _y, _text, FONT_SPRITE1);
                    }
                    _y += _DIST3;
                    _y += 3;
                    _y += _DIST2;
                    _text = "_REQUIREMENTS_";
                    _font_sprite = _FONT_SPRITE2;
                    _x = _xc0 - ((string_length(_text) * sprite_get_width(_font_sprite)) >> 1);
                    draw_text_(_x, _y, _text, _font_sprite);
                    _x = _xl0;
                    _y += _DIST2;
                    _y += 4;
                    var _x1 = _x + 4;
                    _y1 = _y + 4;
                    ds_map_set(SaveFileRandoInfo_dm, _datakey0 + "_Crystal" + "_X", _x1);
                    ds_map_set(SaveFileRandoInfo_dm, _datakey0 + "_Crystal" + "_Y", _y1);
                    var _pi = ds_grid_get(p.dg_PI_SEQ, 0, (g.counter1 >> 1) & 3);
                    draw_sprite_(549, 0, _x1, _y1, _pi);
                    _x += 8;
                    draw_text_(_x, _y, "*", -1, PI_MENU1);
                    _x += 8;
                    _val = val(ds_map_find_value(_dm_rando_settings, "_Crystal_Required_Count"), global.DungeonCrystals_COUNT);
                    _text = string(_val);
                    draw_text_(_x, _y, _text, ds_list_find_value(global.dl_game_font, global.game_font_idx), PI_MENU1);
                    _x += 24;
                    var _yoff = 1;
                    _pi = global.PI_MOB_ORG;
                    draw_sprite_(108, 0, _x, _y + _yoff, _pi);
                    draw_sprite_(116, 0, _x, _y + _yoff, _pi);
                    draw_sprite_(525, 0, _x - 1, _y + 3 + _yoff, -1, 2, 1, get_pal_color(p.pal_rm_curr, _pi, "B"));
                    _x += 9;
                    draw_text_(_x, _y, "*", -1, PI_MENU1);
                    _x += 8;
                    _val = val(ds_map_find_value(g.dm_spawn, "_Kakusu_Count"), 12);
                    _val = val(ds_map_find_value(_dm_rando_settings, "_Kakusu_Required_Count"), _val);
                    _text = string(_val);
                    draw_text_(_x, _y, _text, ds_list_find_value(global.dl_game_font, global.game_font_idx), PI_MENU1);
                    _y += _DIST3;
                    _y += 2;
                    _y += _DIST2;
                    _y += 2;
                    _text = "_START SETTINGS_";
                    _font_sprite = _FONT_SPRITE2;
                    _x = _xc0;
                    _x -= ((string_length(_text) * sprite_get_width(_font_sprite)) >> 1);
                    draw_text_(_x, _y, _text, _font_sprite);
                    _x = _xl0;
                    _y += _DIST2;
                    _y += 2;
                    _text = "QUEST:";
                    _font_sprite = FONT_SPRITE1;
                    draw_text_(_x, _y, _text, _font_sprite);
                    _x += (string_length(_text) * sprite_get_width(_font_sprite));
                    _x += 4;
                    _text = string(val(ds_map_find_value(_dm_rando_settings, "_File_Start_Quest")));
                    _font_sprite = ds_list_find_value(global.dl_game_font, global.game_font_idx);
                    draw_text_(_x, _y, _text, _font_sprite);
                    _y += _DIST2;
                    var _datakey1 = "_File_Start_Level";
                    _y += 3;
                    _x = _xl0;
                    _text = "LEVELS:";
                    _font_sprite = FONT_SPRITE1;
                    draw_text_(_x, _y, _text, _font_sprite);
                    _x += (string_length(_text) * sprite_get_width(_font_sprite));
                    _x += 4;
                    var _sprite = global.SPR_ICON_ATK;
                    draw_spr_aligned(_sprite, _x, _y, -1, -1, PI_MENU1);
                    _x += sprite_get_width(_sprite);
                    _text = string(val(ds_map_find_value(_dm_rando_settings, _datakey1 + "_Attack")));
                    _font_sprite = ds_list_find_value(global.dl_game_font, global.game_font_idx);
                    draw_text_(_x, _y, _text, _font_sprite);
                    _x += (string_length(_text) * sprite_get_width(_font_sprite));
                    _x += 4;
                    _sprite = global.SPR_ICON_MAG;
                    draw_spr_aligned(_sprite, _x, _y, -1, -1, PI_MENU1);
                    _x += sprite_get_width(_sprite);
                    _text = string(val(ds_map_find_value(_dm_rando_settings, _datakey1 + "_Magic")));
                    _font_sprite = ds_list_find_value(global.dl_game_font, global.game_font_idx);
                    draw_text_(_x, _y, _text, _font_sprite);
                    _x += (string_length(_text) * sprite_get_width(_font_sprite));
                    _x += 4;
                    _sprite = global.SPR_ICON_LIF;
                    draw_spr_aligned(_sprite, _x, _y, -1, -1, PI_MENU1);
                    _x += sprite_get_width(_sprite);
                    _text = string(val(ds_map_find_value(_dm_rando_settings, _datakey1 + "_Life")));
                    _font_sprite = ds_list_find_value(global.dl_game_font, global.game_font_idx);
                    draw_text_(_x, _y, _text, _font_sprite);
                    _x += (string_length(_text) * sprite_get_width(_font_sprite));
                    _y += _DIST4;
                    _y += 4;
                    _x = _xl0;
                    _text = "ITEMS:";
                    _font_sprite = FONT_SPRITE1;
                    draw_text_(_x, _y, _text, _font_sprite);
                    _x = _xl0;
                    _y += _DIST2;
                    _y += 8;
                    _y += 1;
                    var _ITEMS = val(ds_map_find_value(_dm_rando_settings, "_File_Start_Items"));
                    for (var _j = 0; _j < RandoOTHER_ITEMS_item_cursor_COUNT; _j++)
                    {
                        var _datakey2;
                        switch (_j)
                        {
                            default:
                                continue;
                            case RandoOTHER_ITEMS_item_cursor_CANDLE:
                                _datakey2 = "_CANDLE";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_FLUTE:
                                _datakey2 = "_FLUTE";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_SHIELD:
                                _datakey2 = "_SHIELD";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_BAIT:
                                _datakey2 = "_MEAT";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_RING:
                                _datakey2 = "_RING";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_PENDANT:
                                _datakey2 = "_PENDANT";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_SWORD:
                                _datakey2 = "_SWORD";
                                _pi = global.PI_MOB_ORG;
                                _x -= 1;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_FEATHER:
                                _datakey2 = "_FEATHER";
                                _pi = global.PI_MOB_ORG;
                                _x -= 1;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_NOTE:
                                _datakey2 = "_NOTE";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_MAP1:
                                _datakey2 = "_MAP1";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_MAP2:
                                _datakey2 = "_MAP2";
                                _pi = global.PI_MOB_ORG;
                                break;
                        }
                        if (!(_ITEMS & val(ds_map_find_value(g.dm_ITEM, _datakey2 + "_Bit"))))
                        {
                            _pi = global.PI_GUI2;
                        }
                        _sprite = val(ds_map_find_value(g.dm_ITEM, _datakey2 + "_Sprite"), 562);
                        _w = sprite_get_width(_sprite);
                        draw_sprite_(_sprite, 0, _x + (_w >> 1), _y, _pi);
                        _x += (_w + _ITEM_PAD);
                        if (_j != RandoOTHER_ITEMS_item_cursor_MAP1)
                        {
                            _x += 2;
                        }
                    }
                    _y += 19;
                    _x = _xl0;
                    var _count = val(ds_map_find_value(_dm_rando_settings, "_File_Start_Container_HP"), f.CONT_MIN_HP);
                    if (_count > f.CONT_MIN_HP)
                    {
                        _pi = global.PI_MOB_RED;
                    }
                    else
                    {
                        _pi = global.PI_GUI2;
                    }
                    _sprite = 485;
                    var _w = sprite_get_width(_sprite);
                    draw_sprite_(_sprite, 0, _x + (_w >> 1), _y, _pi);
                    _x += _w;
                    _x += 1;
                    draw_text_(_x, _y - 2, "*", -1, PI_MENU1);
                    _x += 4;
                    _text = string(_count);
                    draw_text_((_x + (_w >> 1)) - 4, _y - 2, _text, -1, PI_MENU1);
                    _x += 8;
                    _x += 9;
                    _count = val(ds_map_find_value(_dm_rando_settings, "_File_Start_Container_MP"), f.CONT_MIN_MP);
                    if (_count > f.CONT_MIN_MP)
                    {
                        _pi = global.PI_MOB_ORG;
                    }
                    else
                    {
                        _pi = global.PI_GUI2;
                    }
                    _sprite = 492;
                    _w = sprite_get_width(_sprite);
                    draw_sprite_(_sprite, 0, _x + (_w >> 1), _y, _pi);
                    _x += _w;
                    _x += -1;
                    draw_text_(_x, _y - 2, "*", -1, PI_MENU1);
                    _x += 4;
                    _text = string(_count);
                    draw_text_((_x + (_w >> 1)) - 4, _y - 2, _text, -1, PI_MENU1);
                    _x += 8;
                    _x += 11;
                    _count = val(ds_map_find_value(_dm_rando_settings, "_File_Start_Dolls"));
                    if (_count)
                    {
                        _pi = global.PI_PC1;
                    }
                    else
                    {
                        _pi = global.PI_GUI2;
                    }
                    _sprite = val(ds_map_find_value(g.dm_ITEM, "_1UP_Sprite"), 562);
                    _w = sprite_get_width(_sprite);
                    draw_sprite_(_sprite, 0, _x + (_w >> 1), _y, _pi);
                    _x += _w;
                    _x += 1;
                    draw_text_(_x, _y - 2, "*", -1, PI_MENU1);
                    _x += 8;
                    _text = string(_count);
                    draw_text_((_x + (_w >> 1)) - 4, _y - 2, _text, -1, PI_MENU1);
                    _x += 8;
                    _y += _DIST2;
                    var _SPELLS = val(ds_map_find_value(_dm_rando_settings, "_File_Start_Spells"));
                    if (_SPELLS)
                    {
                        _y += _DIST4;
                        _y += -1;
                        _x = _xl0;
                        _text = "START SPELLS:";
                        _font_sprite = FONT_SPRITE1;
                        draw_text_(_x, _y, _text, _font_sprite);
                        _y += 1;
                        _count = ds_list_size(g.dl_Spell_STR);
                        for (var _j = 0; _j < _count; _j++)
                        {
                            _spell_name = ds_list_find_value(g.dl_Spell_STR, _j);
                            _spell_bit = val(ds_map_find_value(g.dm_Spell, "_Bit" + _spell_name));
                            if (_SPELLS & _spell_bit)
                            {
                                _x = _xl0;
                                _y += _DIST2;
                                draw_text_(_x, _y, " " + string_letters(_spell_name), _FONT_SPRITE3, _PI1);
                            }
                        }
                    }
                    _y += _DIST2;
                    _y += _DIST4;
                    _y += -1;
                    _x = _xl0;
                    _text = "START SKILLS:";
                    _font_sprite = FONT_SPRITE1;
                    draw_text_(_x, _y, _text, _font_sprite);
                    _x += (string_length(_text) * sprite_get_width(_font_sprite));
                    _x += 2;
                    _y += (sprite_get_height(_font_sprite) >> 1);
                    _x += (sprite_get_width(spr_Placement_16x32) >> 1);
                    if (val(ds_map_find_value(_dm_rando_settings, "_File_Start_STABDOWN")))
                    {
                        _pi = global.PI_PC1;
                    }
                    else
                    {
                        _pi = global.PI_GUI2;
                    }
                    draw_pc_skin(_x, _y, 1, 1, global.pc.behavior_STAB_DOWN, 0, -1, -1, _pi);
                    _x += sprite_get_width(spr_Placement_16x32);
                    _x += 6;
                    if (val(ds_map_find_value(_dm_rando_settings, "_File_Start_STABUP")))
                    {
                        _pi = global.PI_PC1;
                    }
                    else
                    {
                        _pi = global.PI_GUI2;
                    }
                    draw_pc_skin(_x, _y, 1, 1, global.pc.behavior_STAB_UP, 0, -1, -1, _pi);
                    pal_swap_reset();
                    ds_map_set(SaveFileRandoInfo_dm, _datakey0 + "_Surface", surface_create(SaveFileRandoInfo_SURF_W, SaveFileRandoInfo_SURF_H));
                    surface_copy(ds_map_find_value(SaveFileRandoInfo_dm, _datakey0 + "_Surface"), 0, 0, _SURF);
                    surface_reset_target();
                    if (!is_undefined(ds_map_find_value(SaveFileRandoInfo_dm, _datakey0 + "_Surface")) && surface_exists(ds_map_find_value(SaveFileRandoInfo_dm, _datakey0 + "_Surface")))
                    {
                        show_debug_message("FileSelect_build_surfaces(). " + _datakey0 + "_Rando" + "_Surface" + " created!");
                    }
                    surface_free(_SURF);
                    ds_map_destroy(_dm_rando_settings);
                    _dm_rando_settings = undefined;
                }
            }
        }
    }
}
