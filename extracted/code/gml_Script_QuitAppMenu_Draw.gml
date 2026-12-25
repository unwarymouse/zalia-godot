if (!cnt_draw_rows)
{
    exit;
}
draw_sprite_(525, 0, drawX, drawY, -1, CLMS << 3, cnt_draw_rows << 3, background_colour);
for (var _i = 0; _i < cnt_draw_rows; _i++)
{
    var _data = ds_list_find_value(dl_tsrc_data, _i);
    var _j = string_length(_data) - 1;
    while (_j >= 0)
    {
        var _tsrc = string_char_at(_data, _j + 1);
        if (_tsrc == "0" || _tsrc == "1" || _tsrc == "2")
        {
            _tsrc = ds_list_find_value(g.dl_MenuFrame_TSRC, real(_tsrc));
            var _ts_x = ((_tsrc >> 0) & 15) << 3;
            var _ts_y = ((_tsrc >> 4) & 15) << 3;
            _x = drawX + (_j << 3);
            _y = drawY + (_i << 3);
            draw_background_part(g.TS_MENU, _ts_x, _ts_y, 8, 8, _x, _y);
        }
        _j--;
    }
}
if (sub_state != sub_state_OPEN1)
{
    exit;
}
var _XC = drawX + ((CLMS << 3) >> 1);
var _CURS_X = _XC - 24;
pal_swap_set(global.palette_image, PI_MENU1);
var _text = TEXT_CONFIRM;
var _x = _XC - ((string_length(_text) << 3) >> 1);
var _y = drawY + 8;
draw_text_(_x, _y, _text);
_text = TEXT_WARNING;
_x = _XC - ((string_length(_text) << 3) >> 1);
_y += 8;
draw_text_(_x, _y, _text);
_x = _CURS_X + 12;
_y += 12;
draw_text_(_x, _y, "YES");
draw_text_(_x, _y + 8, "NO");
_y += ((!cursor_option << 3) + 4);
draw_sprite_(702, 0, _CURS_X + 4, _y);
pal_swap_reset();
