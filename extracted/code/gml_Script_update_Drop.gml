if (collisionProjCS(0, 0))
{
    if (!control && available_update_idx_gob(32) != -1 && from_spawner_count() < 6)
    {
        var _obj = 52;
        var _ver = 1;
        var _DATAKEY = "_Randomize_Enemy";
        var _IS_RANDO = val(ds_map_find_value(global.dm_save_file_settings, _DATAKEY + "_Spawner"));
        if (_IS_RANDO)
        {
            var _DIFFICULTY = val(ds_map_find_value(global.dm_save_file_settings, _DATAKEY + "_Difficulty"), 1);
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
            var _datakey = "_Dripper_Difficulty" + hex_str(_difficulty);
            var _COUNT = val(ds_map_find_value(g.dm_RandoEnemy, _datakey + "_Count"));
            if (_COUNT > 1)
            {
                _datakey += hex_str(irandom(_COUNT - 1));
                _obj = val(ds_map_find_value(g.dm_RandoEnemy, _datakey + "_Object"), _obj);
                _ver = val(ds_map_find_value(g.dm_RandoEnemy, _datakey + "_Version"), 1);
            }
        }
        with (GameObject_create(0, 0, _obj, _ver))
        {
            var _OBJVER = object_get_name(object_index) + hex_str(ver);
            is_from_spawner = 1;
            var _dir = Input.heldH;
            if (!_dir)
            {
                _dir = rand();
            }
            _dir &= 1;
            if (!_dir)
            {
                _dir = 1;
            }
            else
            {
                _dir = -1;
            }
            var _CARRY = (global.pc.yt & 255) > 2;
            var _xl = g.view_xl_og + ((8 * _dir) & 255) + _CARRY;
            var _yt = global.pc.yt - 2;
            set_xlyt(id, _xl, _yt);
            facing_dir = dir_to_pc(id);
            _xl = other.xl;
            _yt = (other.y >> 3) << 3;
            _yt = get_ground_y(other.x, other.y, -1, _yt);
            _yt -= hh;
            set_xlyt(id, _xl, _yt);
            if (_IS_RANDO)
            {
                set_xy(id, other.x, y);
            }
            if (_IS_RANDO)
            {
                facing_dir = dir_to_pc_(id);
            }
            if (is_ancestor(object_index, 84))
            {
                var _Y1 = global.pc.yt + hh_;
                _dir = sign_(y < _Y1);
                hspd = (HSPD * facing_dir) & 255;
                vspd = 0;
                vspd_change = VSPD_CHANGE * _dir;
                var _val = abs(y - _Y1);
                if (_val < SPAWN_YOFF)
                {
                    _val = SPAWN_YOFF - _val;
                    _val = _val / SPAWN_YOFF;
                    vspd = round(VSPD_MAX * _val);
                    vspd = (vspd >> 1) << 1;
                    vspd = (vspd * _dir) & 255;
                    vspd_change = VSPD_CHANGE * _dir;
                }
            }
            else
            {
                if (ds_list_find_index(g.dl_RandoEnemy_OBJVER2, _OBJVER) == -1 && !is_ancestor_(object_index, 61, 96))
                {
                    hspd = (8 * facing_dir) & 255;
                    vspd = 224;
                    if (!uses_vspd_sub)
                    {
                        vspd = 254;
                    }
                    if (is_ancestor_(object_index, 77))
                    {
                        vspd = 251 + (rand() & 1);
                    }
                    if (_IS_RANDO)
                    {
                        set_xy(id, x, y - 1);
                    }
                }
                if (is_ancestor(object_index, 52))
                {
                    HP_IDX = 4;
                    hp = ds_list_find_value(g.dl_HP, HP_IDX);
                    counter = 255;
                }
                else if (is_ancestor(object_index, 88))
                {
                    spawn_xl = xl;
                    spawn_yt = yt;
                    counter = 1;
                }
            }
        }
        state = 0;
        exit;
    }
    else
    {
        state = state_EXPLODE;
        disintegrate_counter = 242;
    }
}
else
{
    vspd = (vspd + vspd_adj) & 255;
    updateX();
    updateY();
    GO_update_cam_vars();
    if (!ocsH1(id) || (yt + 8) > cam_yb_max())
    {
        state = 0;
        exit;
    }
    Projectile_udd();
    Projectile_collision_1a();
}
