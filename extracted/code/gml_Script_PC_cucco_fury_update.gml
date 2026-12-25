if (!g.mod_PC_CUCCO_3)
{
    exit;
}
if (!Cucco_rage_state && !Cucco_rage_timer && Cucco_rage_tokens)
{
    Cucco_rage_tokens--;
    Cucco_rage_timer = 0;
    Cucco_rage_state = Cucco_RAGE_STATE_STRT1;
}
if (Cucco_rage_timer)
{
    Cucco_rage_timer--;
}
if (!Cucco_rage_state)
{
    exit;
}
var _complete = 0;
var _dist = -1;
var _timing = 8;
var _dur = 0;
switch (Cucco_rage_state)
{
    case Cucco_RAGE_STATE_STRT1:
        _dur = Cucco_RAGE_DUR1;
        _timing = 64;
        break;
    case Cucco_RAGE_STATE_STRT2:
        _dur = Cucco_RAGE_DUR1;
        _timing = 64;
        break;
    case Cucco_RAGE_STATE_ATK1:
        _dur = Cucco_RAGE_DUR1;
        _timing = 64;
        break;
    case Cucco_RAGE_STATE_ATK2:
        _dur = Cucco_RAGE_DUR3;
        _timing = 32;
        break;
    case Cucco_RAGE_STATE_ATK3:
        _dur = Cucco_RAGE_DUR3;
        _timing = 0;
        break;
    case Cucco_RAGE_STATE_ATK4:
        _dur = Cucco_RAGE_DUR1;
        _timing = 16;
        break;
    case Cucco_RAGE_STATE_END1:
        Cucco_rage_timer = 2;
        break;
    case Cucco_RAGE_STATE_END2:
        break;
}
if (Cucco_rage_timer <= 0)
{
    Cucco_rage_timer = _dur;
}
if (Cucco_rage_timer == 1)
{
    Cucco_rage_timer = 0;
    Cucco_rage_state = (Cucco_rage_state + 1) % Cucco_RAGE_STATE_CNT;
}
if (!Cucco_rage_state)
{
    exit;
}
var _DIST = viewW_();
_complete = 1;
_timing = Cucco_rage_timer & (_timing - 1);
var _i = ds_grid_width(dg_Cucco_rage) - 1;
while (_i >= 1)
{
    if (ds_grid_get(dg_Cucco_rage, _i, 0))
    {
        ds_grid_set(dg_Cucco_rage, _i, 1, round(ds_grid_get(dg_Cucco_rage, _i, 1) + hspd));
        var _x = ds_grid_get(dg_Cucco_rage, _i, 1) - (Cucco_W >> 1);
        ds_grid_set(dg_Cucco_rage, _i, 2, round(ds_grid_get(dg_Cucco_rage, _i, 2) + vspd));
        var _y = ds_grid_get(dg_Cucco_rage, _i, 2) - (Cucco_H >> 1);
        if (rectInView(_x, _y, Cucco_W, Cucco_H))
        {
            var _inst = ds_grid_get(dg_Cucco_rage, _i, 6);
            if (is_undefined(_inst) || !instance_exists(_inst) || !_inst.state)
            {
                _dist = _DIST;
                _inst = -4;
                with (Enemy)
                {
                    if (state == state_NORMAL && _dist > point_distance(_x, _y, x, y))
                    {
                        _dist = point_distance(_x, _y, x, y);
                        _inst = id;
                    }
                }
                ds_grid_set(dg_Cucco_rage, _i, 6, _inst);
            }
            if (_inst && _inst.hp && !_inst.stun_timer)
            {
                var _w = 12;
                var _h = 10;
                _x = ds_grid_get(dg_Cucco_rage, _i, 1) - (_w >> 1);
                _y = ds_grid_get(dg_Cucco_rage, _i, 2) - (_h >> 1);
                if (rectInRect(_x, _y, _w, _h, _inst.BodyHB_xl, _inst.BodyHB_yt, _inst.BodyHB_w, _inst.BodyHB_h))
                {
                    damage_gob(id, ds_list_find_value(global.pc.dl_ATTACK_DAMAGE, f.level_atk), 0);
                }
            }
        }
        else
        {
            ds_grid_set(dg_Cucco_rage, _i, 0, 0);
        }
    }
    if (ds_grid_get(dg_Cucco_rage, _i, 0))
    {
        _complete = 0;
    }
    if (!ds_grid_get(dg_Cucco_rage, _i, 0) && !_timing)
    {
        ds_grid_set(dg_Cucco_rage, _i, 0, 1);
        var _val = irandom(3);
        var _x, _y;
        if (_val < 2)
        {
            _x = viewXC();
            _x += ((viewW_() + (Cucco_W >> 1)) * -sign_(_val & 1));
            _y = viewYT() - (Cucco_H >> 1);
            _y += irandom(viewH() + Cucco_H);
        }
        else
        {
            _y = viewYC();
            _y += ((viewH_() + (Cucco_H >> 1)) * -sign_(_val & 1));
            _x = viewXL() - (Cucco_W >> 1);
            _x += irandom(viewW() + Cucco_W);
        }
        ds_grid_set(dg_Cucco_rage, _i, 1, _x);
        ds_grid_set(dg_Cucco_rage, _i, 2, _y);
    }
    _i--;
}
if (_complete)
{
    Cucco_rage_state = 0;
}
