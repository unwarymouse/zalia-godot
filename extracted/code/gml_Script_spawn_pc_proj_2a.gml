if ((global.pc.attack_phase - 1) != global.pc.stab_type || global.pc.attack_timer != (global.pc.attack_phase_DURATION1 - 1))
{
    return -4;
}
var _proj = -4;
var _idx = -1;
var _tokens = 1;
if (g.spells_active & 16)
{
    if (f.level_atk >= 4)
    {
        if (!pc_is_cucco() || (g.CUCCO_CAN_FIRE && f.Cucco_skills & f.CuccoSkill_PROJ2))
        {
            _tokens++;
        }
    }
}
else if (f.items & 32768)
{
    _i = ds_list_size(g.go_mgr.dl_goc2) - 1;
    while (_i >= 0)
    {
        if (is_undefined(ds_list_find_value(g.go_mgr.dl_goc2, _i)) || !instance_exists(ds_list_find_value(g.go_mgr.dl_goc2, _i)))
        {
        }
        else
        {
            _proj = ds_list_find_value(g.go_mgr.dl_goc2, _i);
            if (_proj.state && _proj.timeout >= _proj.CUE2)
            {
                _tokens++;
                break;
            }
        }
        _i--;
    }
}
var _i = ds_list_size(g.go_mgr.dl_goc2) - 1;
while (_i >= 0)
{
    if (!_tokens)
    {
        return -4;
    }
    if (is_undefined(ds_list_find_value(g.go_mgr.dl_goc2, _i)) || !instance_exists(ds_list_find_value(g.go_mgr.dl_goc2, _i)))
    {
    }
    else
    {
        _proj = ds_list_find_value(g.go_mgr.dl_goc2, _i);
        if (!_proj.state)
        {
            _idx = _i;
        }
        else if (wINw(_proj.BodyHB_xl, _proj.BodyHB_w, g.view_xl_og, 256))
        {
            _tokens--;
        }
    }
    _i--;
}
if (_tokens && _idx + 1)
{
    return spawn_pc_proj(_idx);
}
return -4;
