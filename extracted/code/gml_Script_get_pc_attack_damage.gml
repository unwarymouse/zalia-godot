var _damage = ds_list_find_value(global.pc.dl_ATTACK_DAMAGE, f.level_atk);
if (g.mod_PC_CUCCO_2 && pc_is_cucco())
{
    _damage += (1 + (f.level_atk >= 4) + (f.level_atk >= 6));
}
return _damage;
