if (!g.spells_active)
{
    exit;
}
if (g.spells_active & 256)
{
    g.spells_active &= -257;
}
if (g.spells_active & 128)
{
    g.spells_active &= -129;
    if (g.mod_ScreenShake)
    {
        g.ScreenShake_timer = g.ScreenShake_DUR1;
        g.ScreenShake_strength_x = 3;
        g.ScreenShake_strength_y = 3;
    }
    despawn_all_goc();
    var _i = ds_list_size(g.go_mgr.dl_gob1) - 1;
    while (_i >= 0)
    {
        if (!(ds_list_find_value(g.go_mgr.dl_gob1, _i) + 1))
        {
        }
        else
        {
            with (ds_list_find_value(g.go_mgr.dl_gob1, _i))
            {
                if (state != state_NORMAL || !react_thunder)
                {
                    break;
                }
                var _DAMAGE = 0;
                switch (react_thunder)
                {
                    case 1:
                        if (ocsHV1(id))
                        {
                            _DAMAGE = max(0, hp);
                        }
                        break;
                    case 2:
                        if (ocsHV1(id))
                        {
                            _DAMAGE = 50;
                        }
                        break;
                    case 3:
                        _DAMAGE = 2;
                        break;
                }
                if (_DAMAGE)
                {
                    damage_gob(id, _DAMAGE, 0);
                }
            }
        }
        _i--;
    }
}
if (g.spells_active & 64)
{
    g.spells_active &= -65;
    var _DIFFICULTY = val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_Difficulty"), 1);
    if (g.rm_name == val(ds_map_find_value(g.dm_rm, "_MagicalKeyHouse_SceneName")) && !g.cutscene_house_built)
    {
        g.pc_lock = 16777215;
    }
    var _i = ds_list_size(g.go_mgr.dl_gob1) - 1;
    while (_i >= 0)
    {
        if (!(ds_list_find_value(g.go_mgr.dl_gob1, _i) + 1))
        {
        }
        else
        {
            with (ds_list_find_value(g.go_mgr.dl_gob1, _i))
            {
                if (!state || !react_spell)
                {
                    break;
                }
                GO_update_cam_vars();
                if (!ocsHV3(id))
                {
                    break;
                }
                timer = 0;
                state = 0;
                var _obj, _ver;
                switch (react_spell)
                {
                    default:
                        _obj = 52;
                        _ver = 1;
                        break;
                    case 2:
                        _obj = 40;
                        _ver = 1;
                        break;
                    case 3:
                        _obj = 199;
                        _ver = 1;
                        break;
                }
                if (_obj != 199 && val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Enemy_ENIGMA")))
                {
                    var _difficulty = 0;
                    if (!_difficulty && _DIFFICULTY >= 4 && !irandom(127))
                    {
                        _difficulty = 4;
                    }
                    if (!_difficulty && _DIFFICULTY >= 3 && !irandom(63))
                    {
                        _difficulty = 3;
                    }
                    if (!_difficulty && _DIFFICULTY >= 2 && !irandom(7))
                    {
                        _difficulty = 2;
                    }
                    _difficulty = clamp(_difficulty, 1, g.RandoEnemy_difficulty_MAX);
                    var _datakey = "_ENIGMA_Difficulty" + hex_str(_difficulty);
                    _count = val(ds_map_find_value(g.dm_RandoEnemy, _datakey + "_Count"));
                    if (_count > 1)
                    {
                        var _idx = irandom(_count - 1);
                        _datakey += hex_str(_idx);
                        _obj = val(ds_map_find_value(g.dm_RandoEnemy, _datakey + "_Object"), _obj);
                        _ver = val(ds_map_find_value(g.dm_RandoEnemy, _datakey + "_Version"), 1);
                    }
                }
                var _objver = object_get_name(_obj) + hex_str(_ver);
                var _PI = val(ds_map_find_value(g.dm_go_prop, _objver + "_pal_idx"), palidx_def);
                g.go_mgr.uIdxSwap_gob = update_idx;
                with (GameObject_create(xl, yt, _obj, _ver, -1, _PI))
                {
                    if (is_ver(id, 52, 1))
                    {
                        hp = 0;
                    }
                }
            }
        }
        _i--;
    }
}
if (g.spells_active & 32)
{
}
if (g.spells_active & 16)
{
    if (!pc_is_cucco() || (g.CUCCO_CAN_FIRE && f.Cucco_skills & f.CuccoSkill_PROJ2))
    {
        spawn_pc_proj_2a();
    }
}
if (g.spells_active & 8)
{
}
if (g.spells_active & 4)
{
    g.spells_active &= -5;
    g.StatRestore_timer_hp += g.StatRestore_DURATION1;
    g.StatRestore_timer_hp = min(g.StatRestore_timer_hp, f.HP_MAX);
}
if (g.spells_active & 2)
{
}
if (g.spells_active & 1)
{
}
