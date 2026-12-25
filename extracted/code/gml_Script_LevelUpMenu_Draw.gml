if (!surface_exists(srf_FRAME))
{
    if (!surface_exists(srf_FRAME))
    {
        srf_FRAME = surface_create(CLMS << 3, ROWS << 3);
    }
    surface_set_target(srf_FRAME);
    draw_clear_alpha(c_black, 0);
    for (_i = 0; _i < ROWS; _i++)
    {
        for (var _j = 0; _j < CLMS; _j++)
        {
            var _tsrc = string_char_at(ds_list_find_value(dl_tsrc_data, _i), _j + 1);
            if (_tsrc == "0" || _tsrc == "1" || _tsrc == "2")
            {
                _tsrc = ds_list_find_value(g.dl_MenuFrame_TSRC, real(_tsrc));
                var _ts_x = ((_tsrc >> 0) & 15) << 3;
                var _ts_y = ((_tsrc >> 4) & 15) << 3;
                var _x = _j << 3;
                var _y = _i << 3;
                draw_background_part(g.TS_MENU, _ts_x, _ts_y, 8, 8, _x, _y);
            }
        }
    }
    surface_reset_target();
}
if (!canDrawSections)
{
    exit;
}
if (!cnt_draw_rows)
{
    exit;
}
draw_sprite_(525, 0, drawX, drawY, -1, CLMS << 3, cnt_draw_rows << 3, background_colour);
pal_swap_set(global.palette_image, PI_DEF);
if (surface_exists(srf_FRAME))
{
    if (cnt_draw_rows < ROWS)
    {
        draw_surface_part(srf_FRAME, 0, 0, CLMS << 3, cnt_draw_rows << 3, drawX, drawY);
    }
    else
    {
        draw_surface(srf_FRAME, drawX, drawY);
    }
}
if (cnt_draw_rows > ds_grid_get(dg_DATA, g.level_up_idx, IDX_TEXT_ROW))
{
    var _x = drawX + ((ds_grid_get(dg_DATA, g.level_up_idx, IDX_TEXT_CLM) - 1) << 3);
    var _y = drawY + (ds_grid_get(dg_DATA, g.level_up_idx, IDX_TEXT_ROW) << 3);
    draw_sprite_(ARROW_SPR, 0, _x, _y);
}
for (_i = 0; _i < 3; _i++)
{
    var _row = (ds_grid_get(dg_DATA, _i, IDX_LVLS_ROW) + LVL_SECTION_ROWS) - 1;
    if (cnt_draw_rows <= _row || (g.level_up_idx == _i && !canDrawStatIcon))
    {
        continue;
    }
    var _count;
    switch (_i)
    {
        case 0:
            _count = f.level_atk;
            break;
        case 1:
            _count = f.level_mag;
            break;
        case 2:
            _count = f.level_lif;
            break;
    }
    var _x = drawX + (CLM_LVL_ICON << 3);
    var _y = drawY + (_row << 3);
    _y += 1;
    for (var _j = 0; _j < _count; _j++)
    {
        draw_spr_aligned(ds_grid_get(dg_DATA, _i, IDX_ICON_SPR), _x + (_j << 3), _y, -1, -1);
    }
}
var _i = ds_grid_width(dg_DATA) - 1;
while (_i >= 0)
{
    if (_i == WILL_GO_UP_IDX || _i == (WILL_GO_UP_IDX + 1) || cnt_draw_rows <= ds_grid_get(dg_DATA, _i, IDX_TEXT_ROW))
    {
    }
    else
    {
        var _x = drawX + (ds_grid_get(dg_DATA, _i, IDX_TEXT_CLM) << 3);
        var _y = drawY + (ds_grid_get(dg_DATA, _i, IDX_TEXT_ROW) << 3);
        draw_text_(_x, _y, ds_grid_get(dg_DATA, _i, IDX_TEXT));
    }
    _i--;
}
if (g.level_up_idx == 0 || g.level_up_idx == 1 || g.level_up_idx == 2)
{
    if (ds_grid_get(dg_DATA, g.level_up_idx, IDX_CAN_LVL))
    {
        var _idx = WILL_GO_UP_IDX;
        var _row = ds_grid_get(dg_DATA, _idx, IDX_TEXT_ROW) + (LVL_SECTION_ROWS * g.level_up_idx);
        for (_i = 0; _i < 2; _i++)
        {
            _row += _i;
            if (cnt_draw_rows > _row)
            {
                _idx += _i;
                var _x = drawX + (ds_grid_get(dg_DATA, _idx, IDX_TEXT_CLM) << 3);
                var _y = drawY + (_row << 3);
                draw_text_(_x, _y, ds_grid_get(dg_DATA, _idx, IDX_TEXT));
            }
        }
    }
}
for (_i = 0; _i < 3; _i++)
{
    if (cnt_draw_rows > (ds_grid_get(dg_DATA, _i, IDX_TEXT_ROW) + 1))
    {
        var _x = drawX + (CLM_XP << 3);
        var _y = drawY + ((ds_grid_get(dg_DATA, _i, IDX_TEXT_ROW) + 1) << 3);
        draw_text_(_x, _y, string(ds_list_find_value(dl_xp_next_stat, _i)));
    }
}
pal_swap_reset();
canDrawSections = 0;
cnt_draw_rows = 0;
