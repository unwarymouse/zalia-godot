if (!SwordHB_collidable || g.EnterRoom_control_timer)
{
    exit;
}
var _YOFF_ATKH = 3;
var _YOFF_ATKL = 19;
var _YOFF_THDW = 36;
var _YOFF_THUP = -4;
var _DIST = 20;
switch (behavior)
{
    case behavior_STAB_STAND:
        SCS_x = x + (_DIST * xScale);
        SCS_y = yt + _YOFF_ATKH;
        break;
    case behavior_STAB_CROUCH:
        SCS_x = x + (_DIST * xScale);
        SCS_y = yt + _YOFF_ATKL;
        break;
    case behavior_STAB_DOWN:
        SCS_x = x + 4;
        SCS_y = yt + _YOFF_THDW;
        break;
    case behavior_STAB_UP:
        SCS_x = x + -2 + (4 * hspd_dir);
        SCS_y = yt + _YOFF_THUP;
        break;
}
if (is_cucco)
{
    if (attack_bits & 3)
    {
        SCS_x += ((SwordHB_W - SwordHB_w) * -xScale);
    }
    if (attack_bits & 2)
    {
        SCS_y = (yt + _YOFF_ATKL) - 8;
    }
    if (attack_bits & 4)
    {
        SCS_y = (yt + _YOFF_THDW) - 16;
    }
}
SCS_can_draw = 1;
SCS_draw_x = SCS_x;
SCS_draw_y = SCS_y;
var _scsX = SCS_x;
var _COUNT = 1;
_COUNT += sign(attack_bits & 3);
for (var _i = 0; _i < _COUNT; _i++)
{
    _scsX = SCS_x;
    _scsX += ((_i << 3) * -xScale);
    if (collide_solid_grid(_scsX, SCS_y) == 1)
    {
        break;
    }
    if (attack_bits & 3)
    {
        var _c1 = 0;
        if (collide_solid_inst(_scsX, SCS_y))
        {
            _c1 = 1;
        }
        else if (instance_exists(Ganon1) && point_in_rect(_scsX, SCS_y, Ganon1.xl, Ganon1.yt, Ganon1.ww, Ganon1.hh))
        {
            _c1 = 1;
        }
        if (_c1)
        {
            aud_play_sound(get_audio_theme_track("_StrikeSolid"));
            g.control1_timer = Pushback_DURATION;
            hspd = (12 * -xScale) & 255;
            exit;
        }
    }
    if ((_i + 1) == _COUNT)
    {
        exit;
    }
}
var _C1 = isVal(behavior, behavior_STAB_UP, behavior_STAB_DOWN);
var _clm = _scsX >> 3;
var _row = SCS_y >> 3;
if (is_in_grid(_clm, _row, g.rm_clms, g.rm_rows) && isVal(ds_grid_get(g.dg_RmTile_Break, _clm, _row) & 255, 160, 168) && f.items & 2 && (!is_cucco || (g.CUCCO_CAN_BREAK1 && f.Cucco_skills & f.CuccoSkill_BREAK1)))
{
    if (_clm)
    {
        var _clm2 = _clm - 1;
        while (isVal(ds_grid_get(g.dg_RmTile_Break, _clm2, _row) & 255, 160, 168))
        {
            _clm2--;
            if (!(_clm2 + 1))
            {
                break;
            }
        }
        _clm2++;
        _clm -= ((_clm & 1) != (_clm2 & 1));
    }
    if (_row)
    {
        var _row2 = _row - 1;
        while (isVal(ds_grid_get(g.dg_RmTile_Break, _clm, _row2) & 255, 160, 168))
        {
            _row2--;
            if (!(_row2 + 1))
            {
                break;
            }
        }
        _row2++;
        _row -= ((_row & 1) != (_row2 & 1));
    }
    break_block(_clm, _row);
    if (_C1)
    {
        vspd = 0;
    }
}
else if (!_C1)
{
    aud_play_sound(get_audio_theme_track("_StrikeSolid"));
}
if (!_C1)
{
    g.control1_timer = Pushback_DURATION;
    hspd = (12 * -xScale) & 255;
}
