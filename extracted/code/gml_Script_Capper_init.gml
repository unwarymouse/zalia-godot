Bot_init2();
GO_init_palidx(global.PI_MOB_PUR);
VSPD_BOUNCE = 224;
abilities = 2;
abilities |= 8;
var _a = 1;
ST_SUB1_LURK = _a++;
ST_SUB1_DROP = _a++;
ST_SUB1_ATCK = _a++;
sub_state = ST_SUB1_LURK;
AGRO_DIST = 48;
DRAW_YOFF_FLIPPED = 2;
yy_ceil = (yt >> 3) << 3;
switch (ver)
{
    case 1:
        AGRO_DIST = 48;
        DRAW_YOFF_FLIPPED = 2;
        yy_ceil = (yt >> 3) << 3;
        set_xlyt(id, xl, yy_ceil - (DRAW_YOFF_FLIPPED + 1));
        break;
    case 2:
        AGRO_DIST = 48;
        break;
}
