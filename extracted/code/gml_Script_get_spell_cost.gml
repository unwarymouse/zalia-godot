var _return = 0;
if (argument0 == 8 && g.CuccoSpell2_Acquired && g.CuccoSpell2_Option)
{
    if (g.CuccoSpell2_Active)
    {
        _return = 16;
    }
    else
    {
        _return = 32;
    }
}
else
{
    _return = ds_grid_get(g.dg_spell_cost, bitNum(argument0), f.level_mag - 1);
}
return _return;
