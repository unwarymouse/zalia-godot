var _YT0 = argument[0];
var _NO_ACTION_TEXT = "---";
var _FONT = FONT2;
var _FONT_SIZE = sprite_get_width(FONT2);
var _LEADING1 = 6;
var _LEADING2 = 4;
var _PAD1 = 2;
var _DIST1 = _FONT_SIZE + _LEADING1;
var _DIST2 = _DIST1 - 1;
var _BLINK_TIMING = 64;
var _Window_W = draw_clms_count << 3;
var _Info_H = 24;
var _ScrollArea_YB = drawY + Window_H;
_ScrollArea_YB -= 8;
_ScrollArea_YB -= _Info_H;
_ScrollArea_YB -= 8;
_ScrollArea_YB -= 6;
var _ScrollArea_YT = drawY + ScrollArea_Y_MIN;
var _ScrollArea_H = _ScrollArea_YB - _ScrollArea_YT;
var _ScrollArea_YC = _ScrollArea_YT + (_ScrollArea_H >> 1);
var _Option_ROWS = _ScrollArea_H div _DIST1;
var _Text_Y_MAX = _ScrollArea_YB - _FONT_SIZE;
var _OpenSubMenu_IDX = -1;
var _SUB_MENU_IS_OPEN = 0;
for (_i = 0; _i < AudioCustom_COUNT; _i++)
{
    if (ds_grid_get(dg_AudioCustom, _i, 2))
    {
        _OpenSubMenu_IDX = _i;
        _SUB_MENU_IS_OPEN = 1;
        break;
    }
}
var _IS_CURSOR_BLINK_PERIOD = (g.counter0 & (_BLINK_TIMING - 1)) < (_BLINK_TIMING div 3);
var _CURSOR_ON_THEME = inRange(AudioCustom_cursor, AudioCustom_Themes_IDX, AudioCustom_Themes_IDX + val(ds_map_find_value(Audio.dm, "_Theme_Count_Music")));
var _CURSOR_HAS_SUBMENU = _CURSOR_ON_THEME || AudioCustom_cursor == AudioCustom_TOGGLE_SET;
var _TextArea1_XL = drawX;
_TextArea1_XL += 8;
_TextArea1_XL += 0;
_TextArea1_XL += 8;
_TextArea1_XL += 8;
var _Cursor1_XL = _TextArea1_XL;
_Cursor1_XL -= 8;
_Cursor1_XL -= 8;
var _TextArea2_XL = _TextArea1_XL;
_TextArea2_XL += 8;
_TextArea2_XL += 8;
_TextArea2_XL += 4;
var _Cursor2_XL = _TextArea2_XL;
_Cursor2_XL -= 8;
_Cursor2_XL -= 8;
var _count = 0;
if (_OpenSubMenu_IDX + 1)
{
    if (_OpenSubMenu_IDX == AudioCustom_TOGGLE_SET)
    {
        _count = Audio.AudioSets_COUNT;
    }
    else
    {
        _count = val(ds_map_find_value(Audio.dm, ds_grid_get(dg_AudioCustom, _OpenSubMenu_IDX, 0) + "_Track" + "_Count" + "_Music"));
    }
}
_count += (AudioCustom_COUNT - 1);
_count += 1;
var _y2 = _ScrollArea_YB - _FONT_SIZE;
_y2 -= (_count * _DIST1);
_count = AudioCustom_cursor;
_count += (AudioCustom_cursor2 * (_OpenSubMenu_IDX >= 0));
var _y1 = _ScrollArea_YT + ((_Option_ROWS >> 1) * _DIST1);
_y1 -= (_count * _DIST1);
var _y0 = clamp(_y1, _y2, _ScrollArea_YT);
var _tsrc = ds_list_find_value(g.dl_MenuFrame_TSRC, 0);
var _i = draw_clms_count - 2;
while (_i >= 1)
{
    var _ts_x = ((_tsrc >> 0) & 15) << 3;
    var _ts_y = ((_tsrc >> 4) & 15) << 3;
    _x = drawX + (_i << 3);
    _y = Info_Divider_yt;
    draw_background_part(g.TS_MENU, _ts_x, _ts_y, 8, 8, _x, _y);
    _i--;
}
var _pi;
for (_i = 0; _i < AudioCustom_COUNT; _i++)
{
    if (_i == AudioCustom_Themes_IDX)
    {
        var _val = _Window_W - 36;
        _x = drawX + (_Window_W >> 1);
        _x -= (_val >> 1);
        _y = _y0 + (_DIST1 >> 1);
        _y -= 4;
        if (_y >= _ScrollArea_YT && _y <= (_ScrollArea_YB - 1))
        {
            draw_rect(p.C_GRY2, _x, _y, _val, 1);
        }
        _y0 += _DIST1;
    }
    _text = ds_grid_get(dg_AudioCustom, _i, 4);
    _x = _TextArea1_XL;
    _y = _y0;
    if (_y >= _ScrollArea_YT && _y <= _Text_Y_MAX)
    {
        if (_SUB_MENU_IS_OPEN && !ds_grid_get(dg_AudioCustom, _i, 2))
        {
            _pi = PI_DARK2;
        }
        else
        {
            _pi = PI_MENU1;
        }
        draw_text_(_x, _y, _text, _FONT, _pi);
        if (ds_grid_get(dg_AudioCustom, _i, 3))
        {
            var _state;
            if (_i == AudioCustom_TOGGLE_ALL)
            {
                _state = val(ds_map_find_value(dm_AudioCustom, "_Indicator_State_ToggleAll"));
            }
            else
            {
                _state = val(ds_map_find_value(dm_AudioCustom, "_Indicator_State" + ds_grid_get(dg_AudioCustom, _i, 0)));
            }
            var _x1 = _x - 4;
            _x1 -= _PAD1;
            _y1 = _y + (_FONT_SIZE >> 1);
            _x1--;
            _y1--;
            if (_state == 1)
            {
                draw_rect_(p.C_WHT2, _x1, _y1, 2, 2);
            }
            _x1--;
            _y1--;
            if (_state == 2)
            {
                draw_rect_(p.C_WHT1, _x1, _y1, 4, 4);
            }
            _x1--;
            _y1--;
            draw_rect_(p.C_GRY2, _x1, _y1, 6, 6, 1, 1);
        }
        if (_i == AudioCustom_cursor)
        {
            if (_SUB_MENU_IS_OPEN || !_IS_CURSOR_BLINK_PERIOD)
            {
                var _sprite;
                if (ds_grid_get(dg_AudioCustom, _i, 2))
                {
                    _sprite = 704;
                    _pi = PI_DARK2;
                }
                else
                {
                    _sprite = 702;
                    _pi = PI_MENU1;
                }
                _x -= 12;
                _x -= 1;
                _y += (_FONT_SIZE >> 1);
                draw_sprite_(_sprite, 0, _x, _y, _pi);
            }
        }
    }
    _y0 += _DIST1;
    if (ds_grid_get(dg_AudioCustom, _i, 2))
    {
        if (_i == AudioCustom_TOGGLE_SET)
        {
            _count = Audio.AudioSets_COUNT;
        }
        else
        {
            _count = val(ds_map_find_value(Audio.dm, ds_grid_get(dg_AudioCustom, _i, 0) + "_Track" + "_Count" + "_Music"));
        }
        for (var _j = 0; _j < _count; _j++)
        {
            _x = _TextArea2_XL;
            _y = _y0;
            if (_y >= _ScrollArea_YT && _y <= _Text_Y_MAX)
            {
                var _state;
                if (_i == AudioCustom_TOGGLE_SET)
                {
                    var _set = ds_list_find_value(Audio.dl_AUDIO_SETS, _j);
                    _text = val(ds_map_find_value(Audio.dm, "_Audio_Set_Creator_Name" + _set), _set);
                    _state = val(ds_map_find_value(dm_AudioCustom, "_Indicator_State" + _set));
                }
                else
                {
                    var _set = val(ds_map_find_value(Audio.dm, ds_grid_get(dg_AudioCustom, _i, 0) + "_Track" + "_Music" + hex_str(_j + 1) + "_Set"), "undefined");
                    _set = string(_set);
                    _text = val(ds_map_find_value(Audio.dm, "_Audio_Set_Creator_Name" + _set), _set);
                    _state = val(ds_map_find_value(Audio.dm_random_custom, ds_grid_get(dg_AudioCustom, _i, 0) + hex_str(_j + 1) + "_Qualified"));
                    _state = min(_state + sign(_state), 2);
                }
                if (_j == AudioCustom_cursor2)
                {
                    _color = p.C_WHT2;
                }
                else
                {
                    _color = p.C_GRY1;
                }
                draw_text_(_x, _y, _text, _FONT, -1, _color);
                var _x1 = _x - 4;
                _x1 -= _PAD1;
                _y1 = _y + (_FONT_SIZE >> 1);
                _x1--;
                _y1--;
                if (_state == 1)
                {
                    draw_rect_(p.C_WHT2, _x1, _y1, 2, 2);
                }
                _x1--;
                _y1--;
                if (_state == 2)
                {
                    draw_rect_(p.C_WHT1, _x1, _y1, 4, 4);
                }
                _x1--;
                _y1--;
                draw_rect_(p.C_GRY2, _x1, _y1, 6, 6, 1, 1);
                if (_j == AudioCustom_cursor2 && !_IS_CURSOR_BLINK_PERIOD)
                {
                    var _sprite = 702;
                    _x -= 8;
                    _x -= 4;
                    _x -= 1;
                    _y += (_FONT_SIZE >> 1);
                    draw_sprite_(_sprite, 0, _x, _y, PI_MENU1);
                }
            }
            _y0 += _DIST1;
        }
    }
    if (_y0 > _Text_Y_MAX)
    {
        break;
    }
}
var _DIST3 = Info_FONT_H;
_DIST3 += 3;
var _color = p.C_WHT2;
var _color1 = p.C_GRY2;
var _text = "START: ";
switch (AudioCustom_cursor)
{
    case AudioCustom_BACK:
        _text += "BACK";
        break;
    case AudioCustom_TOGGLE_ALL:
        _text += "TOGGLE ALL TRACKS";
        break;
    case AudioCustom_TOGGLE_SET:
        if (_SUB_MENU_IS_OPEN)
        {
            var _set = ds_list_find_value(Audio.dl_AUDIO_SETS, AudioCustom_cursor2);
            _text += "TOGGLE ALL TRACKS FOR ";
            _text += "'";
            _text += val(ds_map_find_value(Audio.dm, "_Audio_Set_Creator_Name" + _set), _set);
            _text += "'";
        }
        else
        {
            _text += _NO_ACTION_TEXT;
            _color = _color1;
        }
        break;
    default:
        if (_SUB_MENU_IS_OPEN)
        {
            _text += "TOGGLE TRACK";
        }
        else
        {
            _text += "TOGGLE ALL TRACKS FOR ";
            _text += "'";
            _text += ds_grid_get(dg_AudioCustom, AudioCustom_cursor, 4);
            _text += "'";
        }
        break;
}
var _x0 = drawX;
_x0 += 8;
_x0 += 2;
_y0 = Info_yt;
var _x = _x0;
var _y = _y0;
draw_text_(_x, _y, _text, Info_FONT, -1, _color);
_y0 += _DIST3;
_x = _x0;
_y = _y0;
_text = "XBOX-Y/";
_text += "SPACEBAR";
_text += ": ";
if (_CURSOR_ON_THEME)
{
    _text += "PLAY TRACK";
}
else
{
    _text += _NO_ACTION_TEXT;
}
if (_CURSOR_ON_THEME)
{
    _color = p.C_WHT1;
}
else
{
    _color = _color1;
}
draw_text_(_x, _y, _text, Info_FONT, -1, _color);
_y0 += _DIST3;
if (_CURSOR_HAS_SUBMENU)
{
    _color = p.C_WHT1;
    _pi = PI_MENU1;
}
else
{
    _color = _color1;
    _pi = PI_DARK2;
}
_x = _x0;
_x += (ARROW_SPRITE_W >> 1);
_y = _y0;
_y += (ARROW_SPRITE_H >> 1);
_y -= 1;
draw_sprite_(ARROW_SPRITE, 0, _x - 1, _y, _pi, -1);
_x += (ARROW_SPRITE_W >> 1);
_y = _y0;
_text = ",";
draw_text_(_x, _y, _text, Info_FONT, -1, _color);
_x += 8;
_x += (ARROW_SPRITE_W >> 1);
_y = _y0;
_y += (ARROW_SPRITE_H >> 1);
_y -= 1;
draw_sprite_(ARROW_SPRITE, 0, _x - 1, _y, _pi);
_x += (ARROW_SPRITE_W >> 1);
_y = _y0;
_text = ": ";
if (_CURSOR_HAS_SUBMENU)
{
    _text += "OPEN/CLOSE SUB-MENU";
}
else
{
    _text += _NO_ACTION_TEXT;
}
draw_text_(_x, _y, _text, Info_FONT, -1, _color);
_y0 += _DIST3;
