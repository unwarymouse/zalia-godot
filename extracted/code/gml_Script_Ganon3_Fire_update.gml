var _DUR1 = 8;
var _coverage = 0;
var _dl_shuffle = ds_list_create();
for (_i = 0; _i < 9; _i++)
{
    ds_list_add(_dl_shuffle, _i);
}
var _i = ds_grid_width(dg_fire) - 1;
while (_i >= 0)
{
    if (ds_grid_get(dg_fire, _i, 3))
    {
        ds_grid_set_post(dg_fire, _i, 3, ds_grid_get(dg_fire, _i, 3) - 1);
    }
    if (ds_grid_get(dg_fire, _i, 3))
    {
        var _val = 24;
        if (abs8b(hspd) >= _val || abs8b(vspd) >= _val)
        {
            _val = max(abs8b(hspd), abs8b(vspd));
            _val = _val >> 4 >> 1;
            ds_grid_set(dg_fire, _i, 3, ds_grid_get(dg_fire, _i, 3) - !!_val);
        }
    }
    if (!ds_grid_get(dg_fire, _i, 3) && ds_grid_get(dg_fire, _i, 2) != -1)
    {
        ds_grid_set(dg_fire, _i, 2, 1);
    }
    if (!ds_grid_get(dg_fire, _i, 3))
    {
    }
    else if (Attack_id == Attack1_ID)
    {
    }
    else
    {
        var _c1 = inRange(ds_grid_get(dg_fire, _i, 3), Fire_DURATION3, Fire_DURATION1 - Fire_DURATION2);
        _coverage += _c1;
        if (_coverage >= 6)
        {
            var _j = ds_grid_width(dg_fire) - 1;
            while (_j >= 0)
            {
                if (!ds_grid_get(dg_fire, _j, 3))
                {
                }
                else if (ds_grid_get(dg_fire, _j, 3) <= (Fire_DURATION3 + _DUR1))
                {
                }
                else
                {
                    ds_grid_set(dg_fire, _j, 3, Fire_DURATION3);
                    ds_grid_set(dg_fire, _j, 3, ds_grid_get(dg_fire, _j, 3) + (irandom(_DUR1) * sign_(irandom(1))));
                }
                _j--;
            }
            aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
            SlimeChange_timer = SlimeChange_DUR1;
            stun_timer = STUN_DURATION1;
            timer = 0;
            Attack_id = Attack1_ID;
            BattleState = BattleState_Attack1_INIT;
        }
        else if (_c1 && Attack_id != Attack1_ID)
        {
            ds_list_shuffle(_dl_shuffle);
            for (var _j = 0; _j < 9; _j++)
            {
                var _idx = ds_list_find_value(_dl_shuffle, _j);
                switch (_idx)
                {
                    case 0:
                        _idx = _i - Slime_CLMS - 1;
                        break;
                    case 1:
                        _idx = _i - Slime_CLMS;
                        break;
                    case 2:
                        _idx = (_i - Slime_CLMS) + 1;
                        break;
                    case 3:
                        _idx = _i - 1;
                        break;
                    case 5:
                        _idx = _i + 1;
                        break;
                    case 6:
                        _idx = (_i + Slime_CLMS) - 1;
                        break;
                    case 7:
                        _idx = _i + Slime_CLMS;
                        break;
                    case 8:
                        _idx = _i + Slime_CLMS + 1;
                        break;
                }
                _idx = ((ww >> 3) * (hh >> 3)) - 1;
                _idx = max(0, _idx);
                if (ds_grid_get(dg_fire, _idx, 2) == 1 && !irandom(2))
                {
                    Ganon3_Fire_update_1a(_idx, _idx div Slime_CLMS);
                    break;
                }
            }
        }
    }
    _i--;
}
ds_list_destroy(_dl_shuffle);
_dl_shuffle = undefined;
