if (!can_draw_self)
{
    exit;
}
var _can_draw_self = 0;
switch (phase)
{
    case 1:
        _can_draw_self = 1;
        break;
    case 2:
        if (ocsH1(id) && reboB && instance_exists(reboB))
        {
            if (reboB.state == state_NORMAL)
            {
                _can_draw_self = 1;
                break;
            }
            if (reboB.state == state_EXPLODE && reboB.timer >= g.BOSS_DEATH_FLASH_CUE)
            {
                _can_draw_self = 1;
                break;
            }
        }
        break;
}
if (_can_draw_self && Explode_counter < (Explode_DURATION >> 1))
{
    pal_swap_set(global.palette_image, palidx);
    draw_sprite_(Rider_sprite, 0, drawX + Back_xoff, drawY + Rider_yoff, -1, xScale);
    draw_sprite_(Back_sprite, 0, drawX + Back_xoff, drawY, -1, xScale);
    draw_sprite_(Front_SPRITE, 0, drawX + Front_xoff, drawY, -1, xScale);
    pal_swap_reset();
}
if (phase == 2 && Explode_counter < Explode_DURATION && reboB && instance_exists(reboB) && reboB.state == state_EXPLODE)
{
    var _is_exploding = 0;
    with (BossExplosion)
    {
        if (state && source_inst && instance_exists(source_inst))
        {
            _is_exploding = 1;
            var _x = other.x - (x - source_inst.x);
            var _y = other.y - (y - source_inst.y);
            with (other.id)
            {
                draw_sprite_(other.sprite, 0, _x, _y, other.palidx, 1);
                draw_sprite_(other.sprite, 0, _x, _y, other.palidx, -1);
            }
        }
    }
    Explode_counter += _is_exploding;
}
