if (!can_draw_self)
{
    exit;
}
can_draw_self = 0;
var _YOFF = -17;
drawY += _YOFF;
GO_draw_sprite(365, global.PI_MOB_ORG);
drawY += -_YOFF;
xScale = 1;
GO_draw_sprite(sprite, palidx);
