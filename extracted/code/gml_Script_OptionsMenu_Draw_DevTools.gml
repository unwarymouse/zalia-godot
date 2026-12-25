var _YT0 = argument[0];
var _DIST1 = 4;
var _dg_state_text = ds_grid_create(3, 2);
ds_grid_set(_dg_state_text, 0, 0, "OFF");
ds_grid_set(_dg_state_text, 0, 1, "ON");
ds_grid_set(_dg_state_text, 1, 0, "HIDE");
ds_grid_set(_dg_state_text, 1, 1, "SHOW");
ds_grid_set(_dg_state_text, 2, 0, "NO");
ds_grid_set(_dg_state_text, 2, 1, "YES");
var _yt1 = _YT0;
_yt1 += _DIST1;
for (var _i = 0; _i < 19; _i++)
{
    if (!OptionsMenu_option_is_avail(menu_state_DEV_TOOLS, _i))
    {
        continue;
    }
    var _text = ds_grid_get(DevTools_dg, _i, 0);
    var _font = ds_grid_get(DevTools_dg, _i, 1);
    var _font_w = sprite_get_width(_font);
    var _font_h = sprite_get_height(_font);
    switch (_i)
    {
        case 2:
            _yt1 += _DIST1;
            break;
        case 10:
            _yt1 += _DIST1;
            break;
        case 18:
            _yt1 += _DIST1;
            break;
    }
    if ((_yt1 + _font_h) >= MenuWindow_yb)
    {
        break;
    }
    var _pi;
    if (_i == DevTools_cursor)
    {
        _pi = PI_MENU1;
    }
    else
    {
        _pi = PI_MENU2;
    }
    var _xl = TextArea1_xl;
    draw_text_(_xl, _yt1, _text, _font, _pi);
    _text = 0;
    switch (_i)
    {
        case 0:
            _text = ds_grid_get(_dg_state_text, 0, sign(g.DevTools_state));
            break;
        case 2:
            _text = ds_grid_get(_dg_state_text, 1, sign(g.can_show_debug_overlay));
            break;
        case 3:
            _text = ds_grid_get(_dg_state_text, 1, sign(g.can_draw_hb));
            break;
        case 4:
            _text = ds_grid_get(_dg_state_text, 1, sign(g.can_draw_cs));
            break;
        case 5:
            _text = ds_grid_get(_dg_state_text, 1, sign(g.canDraw_ogXY));
            break;
        case 6:
            _text = ds_grid_get(_dg_state_text, 1, sign(g.can_draw_og_cam_outline));
            break;
        case 7:
            _text = ds_grid_get(_dg_state_text, 1, sign(g.can_draw_hp));
            break;
        case 8:
            _text = string(g.canDrawSprOutline);
            break;
        case 9:
            _text = ds_grid_get(_dg_state_text, 1, sign(global.App_frame_count_can_draw));
            break;
        case 10:
            _text = ds_grid_get(_dg_state_text, 1, sign(g.can_draw_Exit_hb));
            break;
        case 11:
            _text = ds_grid_get(_dg_state_text, 1, sign(g.can_show_t_solid));
            break;
        case 12:
            _text = ds_grid_get(_dg_state_text, 1, sign(g.can_show_t_unique));
            break;
        case 13:
            _text = ds_grid_get(_dg_state_text, 2, sign(g.dev_DungeonMapShowAll));
            break;
        case 14:
            _text = ds_grid_get(_dg_state_text, 0, sign(g.use_StabToCheat));
            break;
        case 15:
            _text = ds_grid_get(_dg_state_text, 0, sign(g.DevDash_state));
            break;
    }
    if (_text != 0)
    {
        _xl = TextArea2_xr;
        _xl -= (string_length(_text) * _font_w);
        if (_i == DevTools_cursor)
        {
            _pi = PI_MENU1;
        }
        else if (_text == ds_grid_get(_dg_state_text, 0, 0) || _text == ds_grid_get(_dg_state_text, 1, 0) || _text == ds_grid_get(_dg_state_text, 2, 0))
        {
            _pi = PI_DARK1;
        }
        else
        {
            _pi = PI_MENU2;
        }
        draw_text_(_xl, _yt1, _text, _font, _pi);
    }
    if (_i == DevTools_cursor)
    {
        var _x = Cursor_xl + (Cursor_W >> 1);
        var _y = _yt1 + (_font_h >> 1);
        draw_sprite_(Cursor_SPRITE, 0, _x, _y, PI_MENU1);
    }
    _yt1 += _font_h;
    _yt1 += _DIST1;
}
ds_grid_destroy(_dg_state_text);
_dg_state_text = undefined;
