init_vars_Challenge_2a();
var _a = 1;
ST_SUB1_CHCK = _a++;
ST_SUB1_CLEN = _a++;
ST_SUB1_SPWN = _a++;
ST_SUB1_END = _a++;
sub_state = ST_SUB1_CHCK;
timer1 = 0;
var _data = "00000000000";
CLMS = string_length(_data);
_data += "00011111000";
_data += "00111111100";
_data += "01110101110";
_data += "11111111111";
_data += "11111111111";
_data += "01111111110";
_data += "00000000000";
ROWS = string_length(_data) div CLMS;
dg_config = ds_grid_create(CLMS, ROWS);
var _i = (CLMS * ROWS) - 1;
while (_i >= 0)
{
    var _clm = _i % CLMS;
    var _row = _i div CLMS;
    var _val = string_char_at(_data, _i + 1);
    _val = real(_val);
    ds_grid_set(dg_config, _clm, _row, _val);
    _i--;
}
switch (ver)
{
    case 1:
        break;
    case 2:
        var _DEFEATED_DATAKEY = get_defeated_dk();
        _i = ds_grid_width(g.dg_spawn_prxm) - 1;
        while (_i >= 0)
        {
            _a = 0;
            var _spawn_datakey = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
            var _obj = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
            var _obj_name = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
            var _ver = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
            var _spawn_xl = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
            var _spawn_xc = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
            var _spawn_yt = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
            var _spawn_yc = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
            var _w = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
            var _w_ = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
            var _h = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
            var _h_ = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
            var _respawn_type = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
            var _defeated_count = ds_grid_get(g.dg_spawn_prxm, _i, _a);
            if (!_defeated_count)
            {
                ds_grid_set(g.dg_spawn_prxm, _i, _a, val(ds_map_find_value(f.dm_quests, _DEFEATED_DATAKEY + _spawn_datakey)));
            }
            _defeated_count = ds_grid_get(g.dg_spawn_prxm, _i, _a++);
            if (is_ancestor(_obj, 98))
            {
                if (_defeated_count)
                {
                    instance_destroy();
                    exit;
                }
                else if (val(ds_map_find_value(f.dm_challenges, challenge_id + "_Complete")))
                {
                    sub_state = ST_SUB1_SPWN;
                }
            }
            _i--;
        }
        break;
    case 3:
        break;
}
