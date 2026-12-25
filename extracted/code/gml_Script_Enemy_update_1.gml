if (cs & 16)
{
    enemy_collide_pc_body();
}
updateY();
if (cs & 4)
{
    solid_clip_correction(vspd && vspd < 128);
    vspd = 0;
}
var _hspdPB_COPY = hspd_pushback;
GOB_update_1(1);
GO_update_cs();
if (!(cs & 3))
{
    updateX();
}
if (_hspdPB_COPY)
{
    exit;
}
facing_dir = dir_to_pc(id);
var _D1 = 0;
var _D2 = 0;
var _G1 = 0;
var _G2 = 0;
var _G3 = 0;
var _M1 = 0;
var _M2 = 0;
var _M3 = 0;
switch (object_index)
{
    case DairA:
        _D1 = ver == 1;
        _D2 = ver == 2;
        break;
    case GoriA:
        _G1 = ver == 1;
        _G2 = ver == 2;
        _G3 = ver == 3;
        break;
    case MoblA:
        _M1 = ver == 1;
        _M2 = ver == 2;
        _M3 = ver == 3;
        break;
}
var _InAttackDist_ORIG = ((goDist1() + attack_dist) & 255) < ((attack_dist << 1) & 255);
var _InAttackDist_WIDE = abs(x - global.pc.x) < attack_dist;
var _InAggroDist_ORIG = ((goDist1() + 80) & 255) < 160;
var _InAggroDist_WIDE = ocsH1(id);
var _CAN_AGGRO = (_D1 || _M1 || _M2 || _M3) && _InAggroDist_WIDE && !behavior;
var _RAND = rand();
var _val = 1;
if (_InAttackDist_ORIG)
{
    counter = (counter + 1) & 255;
    _val = 63;
    if (_M3)
    {
        _val = 31;
    }
    if (_G1)
    {
        _val = 127;
    }
    _val &= counter;
    if (!_val)
    {
        var _num = 1;
        if (_M1 || _G3 || _D1)
        {
            _num = 3;
        }
        if (_G2 || _D2)
        {
            _num = 7;
        }
        if (_G1)
        {
            _num = 15;
        }
        if (!(_RAND & _num))
        {
            counter = 224;
        }
    }
}
if (_InAttackDist_ORIG || _CAN_AGGRO)
{
    if (!_val || _CAN_AGGRO)
    {
        if (_D1 || _D2)
        {
            behavior = 1;
        }
        else if (_M1)
        {
            behavior = 3;
        }
        else if (Input.dHeld)
        {
            if (isVal(_RAND & 7, 0, 2))
            {
                behavior = 1;
            }
            else
            {
                behavior = 3;
            }
        }
        else if (isVal(_RAND & 7, 4, 6))
        {
            behavior = 3;
        }
        else
        {
            behavior = 1;
        }
        timer = 24;
    }
}
var _HSPD1 = (4 * sign_(g.counter1 & 64)) & 255;
if (!_InAggroDist_WIDE)
{
    hspd = _HSPD1;
    facing_dir = byte_dir(hspd);
}
else if (_InAttackDist_WIDE)
{
    if (global.pc.cs & 3)
    {
        hspd = 0;
    }
    else if (Input.hHeld && global.pc.hspd)
    {
        hspd = global.pc.hspd;
    }
    else
    {
        hspd = _HSPD1;
    }
    hspd = (hspd >> 1) | (hspd & 128);
}
else
{
    facing_dir = dir_to_pc_(id);
    hspd = (16 * facing_dir) & 255;
}
