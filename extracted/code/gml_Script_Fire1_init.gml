scr_draw = 1343;
switch (ver)
{
    case 1:
        GO_sprite_init(566);
        break;
    case 2:
        GO_sprite_init(365);
        break;
    case 3:
        GO_sprite_init(593);
        break;
}
ANIM_SPEED = 8;
GO_depth_init(177);
GO_init_palidx(global.PI_MOB_ORG);
can_draw_self = 1;
