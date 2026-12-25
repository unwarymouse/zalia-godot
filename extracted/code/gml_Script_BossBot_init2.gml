ds_list_set(dl_sprites, 1, 119);
ds_list_set(dl_sprites, 0, 118);
GO_set_sprite(id, ds_list_find_value(dl_sprites, 0));
GO_init_palidx(global.PI_MOB_BLU);
VSPD_GRAV = 2;
vspd_grav = VSPD_GRAV;
ATK_DIST = 48;
if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_HP")))
{
    var _MAX_PC_DAMAGE = ds_list_find_value(global.pc.dl_ATTACK_DAMAGE, ds_list_size(global.pc.dl_ATTACK_DAMAGE) - 1);
    if (ds_list_find_value(g.dl_HP, HP_IDX) <= _MAX_PC_DAMAGE)
    {
        var _COUNT = ds_list_size(g.dl_HP);
        var _i = HP_IDX + 1;
        while (_i < _COUNT)
        {
            if (ds_list_find_value(g.dl_HP, _i) > _MAX_PC_DAMAGE)
            {
                HP_IDX = _i;
                hp = ds_list_find_value(g.dl_HP, HP_IDX);
                break;
            }
            _i++;
        }
    }
}
