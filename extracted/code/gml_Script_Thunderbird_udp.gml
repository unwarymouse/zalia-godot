can_draw_self = 1;
Face_sprite = 0;
if (hp < HP)
{
    if (!(g.counter1 & 24))
    {
        Face_sprite = 335;
    }
    else
    {
        Face_sprite = 336;
    }
    if (palidx_def != global.PI_MOB_BLU)
    {
        GO_init_palidx(global.PI_MOB_BLU);
    }
}
Wings_yoff = (g.counter1 & 6) >> 1;
Wings_yoff += 12;
