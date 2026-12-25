var _ADJ1 = -20;
if (triforce_can_draw)
{
    var _x = viewXC() - 16;
    var _Y = GROUND_Y - 112;
    _Y += _ADJ1;
    for (var _i = 0; _i < 3; _i++)
    {
        _x += 8;
        var _y;
        if (_i == 1)
        {
            _y = _Y - 16;
        }
        else
        {
            _y = _Y;
        }
        draw_sprite_(TRIFORCE_SPR, 0, _x, _y, p.triforce_pi);
    }
}
if (THE_END_can_draw)
{
    var _DIST1 = 12;
    var _DIST2 = 32;
    var _X1 = g.rm_w_ - _DIST2 - _DIST1;
    var _X2 = (g.rm_w_ + _DIST2) - _DIST1;
    _X2 -= 2;
    var _Y = GROUND_Y - 16;
    _Y += 3;
    draw_text_(_X1, _Y, "THE", 0, THE_END_PI);
    draw_text_(_X2, _Y, "END", 0, THE_END_PI);
}
if (ds_grid_get(dg_CREDITS, 0, 0))
{
    var _LAST = ds_grid_get(dg_CREDITS, 0, 0) == (CREDITS_COUNT1 - 1);
    var _ADJ = -40;
    var _Y1 = GROUND_Y - 136 - 2;
    var _Y2 = (GROUND_Y - 128) + _ADJ1;
    var _y;
    if (_LAST)
    {
        _y = _Y2;
    }
    else
    {
        _y = _Y1;
    }
    if (ds_grid_get(dg_CREDITS, 0, 3) & 1)
    {
        var _text = ds_grid_get(dg_CREDITS, ds_grid_get(dg_CREDITS, 0, 0), 5);
        var _x = viewXC();
        _x -= ((string_length(_text) << 3) >> 1);
        draw_text_(_x, _y, _text, 0, CREDITS_STAF_PI);
    }
    if (ds_grid_get(dg_CREDITS, 0, 4) && is_string(ds_grid_get(dg_CREDITS, ds_grid_get(dg_CREDITS, 0, 0), 0)))
    {
        var _x = CREDITS_CLM2 << 3;
        if (_LAST)
        {
            _y += 32;
        }
        else
        {
            _y += 24;
        }
        var _text = ds_grid_get(dg_CREDITS, ds_grid_get(dg_CREDITS, 0, 0), 0);
        draw_text_(_x, _y, _text, 0, CREDITS_TITL_PI);
    }
    if (ds_grid_get(dg_CREDITS, 0, 5))
    {
        var _x = CREDITS_CLM1 << 3;
        if (_LAST)
        {
            _x += _ADJ;
        }
        else
        {
            _x -= 20;
        }
        var _X1 = _x;
        for (var _i = 1; _i < (CREDITS_COUNT2 - 2); _i++)
        {
            var _text = ds_grid_get(dg_CREDITS, ds_grid_get(dg_CREDITS, 0, 0), _i);
            if (_text == 0)
            {
                break;
            }
            _x = _X1;
            if (ds_grid_get(dg_CREDITS, ds_grid_get(dg_CREDITS, 0, 0), 6))
            {
                _x = viewXC() - ((string_length(_text) << 3) >> 1);
            }
            _y += 16;
            draw_text_(_x, _y, _text, 0, CREDITS_NAME_PI);
        }
    }
}
if (triforce_can_draw)
{
    var _TEXT1 = "-CLEAR QUEST TIME-";
    var _x = viewXC();
    _x -= ((sprite_get_width(ds_list_find_value(global.dl_game_font, global.game_font_idx)) * string_length(_TEXT1)) >> 1);
    var _y = GROUND_Y - 48;
    draw_text_(_x, _y, _TEXT1);
    _x = viewXC();
    _x -= ((sprite_get_width(ds_list_find_value(global.dl_game_font, global.game_font_idx)) * string_length(global.QuestTimer_text)) >> 1);
    _y += sprite_get_height(ds_list_find_value(global.dl_game_font, global.game_font_idx));
    _y += 4;
    draw_text_(_x, _y, global.QuestTimer_text, 0, CREDITS_STAF_PI);
}
