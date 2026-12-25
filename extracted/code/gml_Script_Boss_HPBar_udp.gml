HPBar_can_draw = 1;
if (HPBar_timer)
{
    HPBar_timer--;
}
if (HPBar_timer & 4)
{
    HPBar_hp_color = p.C_ORG4;
}
else
{
    HPBar_hp_color = p.C_RED3;
}
if (hp)
{
    if (object_index == ShadowLonk01 || object_index == Ganon3)
    {
        _HP_PER_UNIT = ds_list_find_value(g.dl_HP_DEFAULT, HP_IDX);
    }
    else
    {
        _HP_PER_UNIT = ds_list_find_value(g.dl_HP, HP_IDX);
    }
    var _HP_PER_UNIT = _HP_PER_UNIT div HPBar_unit_COUNT;
    HPBar_units_full = hp div _HP_PER_UNIT;
    HPBar_units_full = clamp(HPBar_units_full, 1, HPBar_unit_COUNT);
}
else
{
    HPBar_units_full = 0;
}
