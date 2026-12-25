if (can_draw_self)
{
    pal_swap_set(global.palette_image, palidx);
    var _ORDER = abs(scrunch_dir) || 1;
    if (!_ORDER)
    {
        var _xoff = sway_dir + sign(sway_dir);
        draw_sprite_(HEAD_SPR, 0, drawX + _xoff, drawY + HEAD_DRAW_YOFF, -1, xScale);
    }
    if (canDraw_segments)
    {
        var _ds_SEGMENT_Y = ds_stack_create();
        var _y = drawY + segmentYOff;
        for (var _i = 0; _i < SEGMENTS; _i++)
        {
            if (_i < addOneY_cnt)
            {
                _y++;
            }
            ds_stack_push(_ds_SEGMENT_Y, _y);
            _y += segmentYOff;
        }
        for (var _i = SEGMENTS; _i > 0; _i--)
        {
            var _xoff;
            if (_i == 1)
            {
                _xoff = sway_dir;
            }
            else
            {
                _xoff = 0;
            }
            _y = ds_stack_pop(_ds_SEGMENT_Y);
            draw_sprite_(SEGMENT_SPR, 0, drawX + _xoff, _y, -1, xScale);
        }
        ds_stack_destroy(_ds_SEGMENT_Y);
        _ds_SEGMENT_Y = undefined;
    }
    if (_ORDER)
    {
        var _xoff = sway_dir + sign(sway_dir);
        draw_sprite_(HEAD_SPR, 0, drawX + _xoff, drawY + HEAD_DRAW_YOFF, -1, xScale);
    }
    pal_swap_reset();
}
if (g.DevTools_state && state && g.can_draw_hb && is_ancestor(object_index, 62) && canDrawScrunchHB)
{
    draw_rect_(p.C_GRN2, scrunchX1, scrunchY1, SCRUNCH_W, scrunch_h, 1, 1);
}
