switch (RandoOTHER_state)
{
    case RandoOTHER_state_MAIN:
        var _FONT_SPRITE = RandoOTHER_MAIN_FONT_SPRITE;
        var _char_w = sprite_get_width(_FONT_SPRITE);
        var _dist1 = viewXC() - ds_grid_get(dg_RandoMAIN_Options, 0, 0);
        var _xr = viewXC() + _dist1;
        for (var _i = 0; _i < RandoOTHER_MAIN_cursor_COUNT; _i++)
        {
            var _x = ds_grid_get(dg_RandoOTHER_Options, _i, 0);
            var _y = ds_grid_get(dg_RandoOTHER_Options, _i, 1);
            var _text = ds_grid_get(dg_RandoOTHER_Options, _i, 3);
            var _pi1;
            if (_i == RandoOTHER_MAIN_cursor)
            {
                _pi1 = PI_MENU1;
            }
            else
            {
                _pi1 = PI_MENU2;
            }
            var _pi2;
            if (ds_grid_get(dg_RandoOTHER_Options, _i, 2) < 0)
            {
                _pi2 = PI_DARK3;
            }
            else
            {
                _pi2 = _pi1;
            }
            var _pi3;
            if (ds_grid_get(dg_RandoOTHER_Options, _i, 2) < 1)
            {
                _pi3 = PI_DARK3;
            }
            else
            {
                _pi3 = _pi1;
            }
            switch (_i)
            {
                case RandoOTHER_MAIN_WARP_PENALTY:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    if (ds_grid_get(dg_RandoOTHER_Options, _i, 2))
                    {
                        _text = Text_ON;
                    }
                    else
                    {
                        _text = Text_OFF;
                    }
                    var _pi;
                    if (ds_grid_get(dg_RandoOTHER_Options, _i, 2))
                    {
                        _pi = PI_DARK3;
                    }
                    else
                    {
                        _pi = _pi1;
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi);
                    break;
                case RandoOTHER_MAIN_PALETTE:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    if (ds_grid_get(dg_RandoOTHER_Options, _i, 2))
                    {
                        _text = Text_ON;
                    }
                    else
                    {
                        _text = Text_OFF;
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi3);
                    break;
                case RandoOTHER_MAIN_DUNGEON_TS:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    if (ds_grid_get(dg_RandoOTHER_Options, _i, 2))
                    {
                        _text = Text_ON;
                    }
                    else
                    {
                        _text = Text_OFF;
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi3);
                    break;
                case RandoOTHER_MAIN_cursor_QUEST:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    _text = string(ds_grid_get(dg_RandoOTHER_Options, _i, 2));
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoOTHER_MAIN_cursor_ATTACK:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    _text = string(ds_grid_get(dg_RandoOTHER_Options, _i, 2));
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoOTHER_MAIN_cursor_MAGIC:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    _text = string(ds_grid_get(dg_RandoOTHER_Options, _i, 2));
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoOTHER_MAIN_cursor_LIFE:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    _text = string(ds_grid_get(dg_RandoOTHER_Options, _i, 2));
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoOTHER_MAIN_cursor_ITEMS:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoOTHER_MAIN_cursor_SPELLS:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoOTHER_MAIN_cursor_SKILLS:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoOTHER_MAIN_cursor_REQUIRE:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoOTHER_MAIN_cursor_BACK:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi1);
                    break;
            }
        }
        break;
    case RandoOTHER_state_ITEMS:
        var _FONT_SPRITE = RandoOTHER_SPELLS_FONT_SPRITE;
        var _char_w = sprite_get_width(_FONT_SPRITE);
        var _dist1 = viewXC() - ds_grid_get(dg_RandoMAIN_Options, 0, 0);
        var _xr = viewXC() + _dist1;
        for (var _i = 0; _i < RandoOTHER_ITEMS_cursor_COUNT; _i++)
        {
            var _pi1;
            if (_i == RandoOTHER_ITEMS_cursor)
            {
                _pi1 = PI_MENU1;
            }
            else
            {
                _pi1 = PI_MENU2;
            }
            switch (_i)
            {
                case RandoOTHER_ITEMS_cursor_ITEM:
                    for (var _j = 0; _j < RandoOTHER_ITEMS_item_cursor_COUNT; _j++)
                    {
                        var _dk, _pi;
                        switch (_j)
                        {
                            default:
                                continue;
                            case RandoOTHER_ITEMS_item_cursor_CANDLE:
                                _dk = "_CANDLE";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_FLUTE:
                                _dk = "_FLUTE";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_BAIT:
                                _dk = "_MEAT";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_SHIELD:
                                _dk = "_SHIELD";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_RING:
                                _dk = "_RING";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_PENDANT:
                                _dk = "_PENDANT";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_SWORD:
                                _dk = "_SWORD";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_FEATHER:
                                _dk = "_FEATHER";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_NOTE:
                                _dk = "_NOTE";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_MAP1:
                                _dk = "_MAP1";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_MAP2:
                                _dk = "_MAP2";
                                _pi = global.PI_MOB_ORG;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_DOLLS:
                                _dk = "_1UP";
                                _pi = global.PI_PC1;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_HEART:
                                _dk = "_HEART";
                                _pi = global.PI_MOB_RED;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_MAGIC:
                                _dk = "_MAGIC";
                                _pi = global.PI_MOB_ORG;
                                break;
                        }
                        switch (_j)
                        {
                            default:
                                if (!ds_grid_get(dg_RandoOTHER_ITEMS, _j, 2))
                                {
                                    _pi = PI_DARK0;
                                }
                                break;
                            case RandoOTHER_ITEMS_item_cursor_HEART:
                                if (ds_grid_get(dg_RandoOTHER_ITEMS, _j, 2) == f.CONT_MIN_HP)
                                {
                                    _pi = PI_DARK0;
                                }
                                break;
                            case RandoOTHER_ITEMS_item_cursor_MAGIC:
                                if (ds_grid_get(dg_RandoOTHER_ITEMS, _j, 2) == f.CONT_MIN_MP)
                                {
                                    _pi = PI_DARK0;
                                }
                                break;
                        }
                        var _sprite;
                        switch (_j)
                        {
                            default:
                                _sprite = val(ds_map_find_value(g.dm_ITEM, _dk + "_Sprite"), 562);
                                break;
                            case RandoOTHER_ITEMS_item_cursor_HEART:
                                _sprite = 485;
                                break;
                            case RandoOTHER_ITEMS_item_cursor_MAGIC:
                                _sprite = 492;
                                break;
                        }
                        var _x = ds_grid_get(dg_RandoOTHER_ITEMS, _j, 0);
                        var _y = ds_grid_get(dg_RandoOTHER_ITEMS, _j, 1);
                        draw_sprite_(_sprite, 0, _x, _y, _pi);
                        if (RandoOTHER_ITEMS_cursor == RandoOTHER_ITEMS_cursor_ITEM && RandoOTHER_ITEMS_item_cursor == _j)
                        {
                            _y += (sprite_get_height(_sprite) >> 1);
                            _y += 3;
                            _y += (sprite_get_height(spr_arrow_6_up) >> 1);
                            draw_sprite_(705, 0, _x, _y, PI_MENU1);
                        }
                        if (_j == RandoOTHER_ITEMS_item_cursor_DOLLS || _j == RandoOTHER_ITEMS_item_cursor_HEART || _j == RandoOTHER_ITEMS_item_cursor_MAGIC)
                        {
                            var _text = string(ds_grid_get(dg_RandoOTHER_ITEMS, _j, 2));
                            _x = ds_grid_get(dg_RandoOTHER_ITEMS, _j, 0) - (_char_w >> 1);
                            _y = ds_grid_get(dg_RandoOTHER_ITEMS, _j, 1) - 16;
                            _pi = PI_MENU1;
                            switch (_j)
                            {
                                case RandoOTHER_ITEMS_item_cursor_DOLLS:
                                    if (!ds_grid_get(dg_RandoOTHER_ITEMS, _j, 2))
                                    {
                                        _pi = PI_DARK0;
                                    }
                                    break;
                                case RandoOTHER_ITEMS_item_cursor_HEART:
                                    if (ds_grid_get(dg_RandoOTHER_ITEMS, _j, 2) == f.CONT_MIN_HP)
                                    {
                                        _pi = PI_DARK0;
                                    }
                                    break;
                                case RandoOTHER_ITEMS_item_cursor_MAGIC:
                                    if (ds_grid_get(dg_RandoOTHER_ITEMS, _j, 2) == f.CONT_MIN_MP)
                                    {
                                        _pi = PI_DARK0;
                                    }
                                    break;
                            }
                            draw_text_(_x, _y, _text, _FONT_SPRITE, _pi);
                        }
                    }
                    break;
                case RandoOTHER_ITEMS_cursor_BACK:
                    var _x = RandoOptions_X;
                    var _y = ds_grid_get(dg_RandoOTHER_ITEMS, RandoOTHER_ITEMS_item_cursor_CANDLE, 1);
                    _y += RandoOTHER_ITEMS_cursor_BACK_YOFF;
                    draw_text_(_x, _y, "BACK", -1, _pi1);
                    break;
                    break;
                    continue;
            }
        }
        break;
    case RandoOTHER_state_SPELLS:
        var _FONT_SPRITE = 651;
        var _char_w = sprite_get_width(_FONT_SPRITE);
        var _dist1 = viewXC() - ds_grid_get(dg_RandoMAIN_Options, 0, 0);
        var _xr = viewXC() + _dist1;
        for (var _i = 0; _i < RandoOTHER_SPELLS_cursor_COUNT; _i++)
        {
            var _x = ds_grid_get(dg_RandoOTHER_SPELLS, _i, 0);
            var _y = ds_grid_get(dg_RandoOTHER_SPELLS, _i, 1);
            var _text = string_letters(ds_grid_get(dg_RandoOTHER_SPELLS, _i, 3));
            var _pi1;
            if (_i == RandoOTHER_SPELLS_cursor)
            {
                _pi1 = PI_MENU1;
            }
            else
            {
                _pi1 = PI_MENU2;
            }
            var _pi2;
            if (ds_grid_get(dg_RandoOTHER_SPELLS, _i, 2) < 1)
            {
                _pi2 = PI_DARK3;
            }
            else
            {
                _pi2 = _pi1;
            }
            switch (_i)
            {
                default:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi1);
                    if (ds_grid_get(dg_RandoOTHER_SPELLS, _i, 2))
                    {
                        _text = Text_ON;
                    }
                    else
                    {
                        _text = Text_OFF;
                    }
                    _x = _xr - (string_length(_text) * _char_w);
                    _x -= (_x % _char_w);
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi2);
                    break;
                case RandoOTHER_SPELLS_cursor_BACK:
                    draw_text_(_x, _y, _text, _FONT_SPRITE, _pi1);
                    break;
            }
        }
        break;
    case RandoOTHER_state_SKILLS:
        var _x = ds_grid_get(dg_RandoOTHER_SKILLS, RandoOTHER_SKILLS_cursor_STABDOWN, 0) + (sprite_get_width(spr_Placement_16x32) >> 1);
        var _y = ds_grid_get(dg_RandoOTHER_SKILLS, RandoOTHER_SKILLS_cursor_STABDOWN, 1) + (sprite_get_height(spr_Placement_16x32) >> 1);
        var _pi;
        if (ds_grid_get(dg_RandoOTHER_SKILLS, RandoOTHER_SKILLS_cursor_STABDOWN, 2))
        {
            _pi = global.PI_PC1;
        }
        else
        {
            _pi = PI_DARK1;
        }
        draw_pc_skin(_x, _y, 1, 1, global.pc.behavior_STAB_DOWN, 0, -1, -1, _pi);
        _x = ds_grid_get(dg_RandoOTHER_SKILLS, RandoOTHER_SKILLS_cursor_STABUP, 0) + (sprite_get_width(spr_Placement_16x32) >> 1);
        _y = ds_grid_get(dg_RandoOTHER_SKILLS, RandoOTHER_SKILLS_cursor_STABUP, 1) + (sprite_get_height(spr_Placement_16x32) >> 1);
        if (ds_grid_get(dg_RandoOTHER_SKILLS, RandoOTHER_SKILLS_cursor_STABUP, 2))
        {
            _pi = global.PI_PC1;
        }
        else
        {
            _pi = PI_DARK1;
        }
        draw_pc_skin(_x, _y, 1, 1, global.pc.behavior_STAB_UP, 0, -1, -1, _pi);
        _x = ds_grid_get(dg_RandoOTHER_SKILLS, RandoOTHER_SKILLS_cursor_BACK, 0);
        _y = ds_grid_get(dg_RandoOTHER_SKILLS, RandoOTHER_SKILLS_cursor_BACK, 1);
        var _text = string_letters(ds_grid_get(dg_RandoOTHER_SKILLS, RandoOTHER_SKILLS_cursor_BACK, 3));
        if (RandoOTHER_SKILLS_cursor == RandoOTHER_SKILLS_cursor_BACK)
        {
            _pi = PI_MENU1;
        }
        else
        {
            _pi = PI_MENU2;
        }
        draw_text_(_x, _y, _text, RandoOTHER_SKILLS_FONT_SPRITE, _pi);
        break;
    case RandoOTHER_state_REQUIRE:
        for (var _i = 0; _i < RandoOTHER_REQUIRE_cursor_COUNT; _i++)
        {
            var _pi1;
            if (_i == RandoOTHER_REQUIRE_cursor)
            {
                _pi1 = PI_MENU1;
            }
            else
            {
                _pi1 = PI_MENU2;
            }
            var _pi2;
            if (ds_grid_get(dg_RandoOTHER_REQUIRE, _i, 2) < 0)
            {
                _pi2 = PI_DARK3;
            }
            else
            {
                _pi2 = _pi1;
            }
            switch (_i)
            {
                case RandoOTHER_REQUIRE_cursor_CRYSTALS:
                    var _x = ds_grid_get(dg_RandoOTHER_REQUIRE, _i, 0);
                    _x += 1;
                    var _y = ds_grid_get(dg_RandoOTHER_REQUIRE, _i, 1);
                    _y += 4;
                    var _pi = ds_grid_get(p.dg_PI_SEQ, 0, (g.counter1 >> 1) & 3);
                    draw_sprite_(549, 0, _x, _y, _pi);
                    var _xl = ds_grid_get(dg_RandoOTHER_REQUIRE, _i, 0);
                    _xl += 16;
                    var _yt = ds_grid_get(dg_RandoOTHER_REQUIRE, _i, 1);
                    _yt += 1;
                    draw_text_(_xl, _yt, "*", -1, _pi2);
                    _xl += 12;
                    var _text = string(ds_grid_get(dg_RandoOTHER_REQUIRE, _i, 2));
                    draw_text_(_xl, _yt, _text, -1, _pi2);
                    break;
                case RandoOTHER_REQUIRE_cursor_KAKUSU:
                    var _x = ds_grid_get(dg_RandoOTHER_REQUIRE, _i, 0);
                    var _y = ds_grid_get(dg_RandoOTHER_REQUIRE, _i, 1);
                    var _pi = global.PI_MOB_ORG;
                    draw_sprite_(108, 0, _x, _y, _pi);
                    draw_sprite_(116, 0, _x, _y, _pi);
                    draw_sprite_(525, 0, _x - 1, _y + 3, -1, 2, 1, get_pal_color(p.pal_rm_curr, _pi, "B"));
                    var _xl = ds_grid_get(dg_RandoOTHER_REQUIRE, _i, 0);
                    _xl += 12;
                    var _yt = ds_grid_get(dg_RandoOTHER_REQUIRE, _i, 1);
                    draw_text_(_xl, _yt, "*", -1, _pi2);
                    _xl += 12;
                    var _text = string(ds_grid_get(dg_RandoOTHER_REQUIRE, _i, 2));
                    draw_text_(_xl, _yt, _text, -1, _pi2);
                    break;
                case RandoOTHER_REQUIRE_cursor_BACK:
                    var _xl = ds_grid_get(dg_RandoOTHER_REQUIRE, RandoOTHER_REQUIRE_cursor_BACK, 0);
                    var _yt = ds_grid_get(dg_RandoOTHER_REQUIRE, RandoOTHER_REQUIRE_cursor_BACK, 1);
                    draw_text_(_xl, _yt, "BACK", -1, _pi1);
                    break;
            }
        }
        break;
}
