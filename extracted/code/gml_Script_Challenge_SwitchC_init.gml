var _a = 1;
STATE_INCOMPLETE = _a++;
STATE_COMPLETE1 = _a++;
STATE_COMPLETE2 = _a++;
STATE_COMPLETE3 = _a++;
sub_state = STATE_INCOMPLETE;
DUR_DELAY_CMP1 = 64;
DUR_DELAY_CMP2 = 32;
GO_init_palidx(global.PI_BGR3);
GO_sprite_init(539);
set_xlyt(id, xl, yt);
var _CLM = xl >> 3;
var _ROW = yt >> 3;
CLMS = ww >> 3;
ROWS = hh >> 3;
MOVE_CLMS = 3;
GOAL_CLM = _CLM + MOVE_CLMS;
SWITCH_OBJ = 212;
SND_MOVE_1 = get_audio_theme_track("_ElevatorMove");
snd_move = SND_MOVE_1;
dl_switch = ds_list_create();
switch (ver)
{
    case 1:
        GO_sprite_init(539);
        set_xlyt(id, xl, yt);
        CLMS = ww >> 3;
        ROWS = hh >> 3;
        var _num = 1;
        var _DK = dk_spawn + "_Data";
        var _data = ds_map_find_value(g.dm_spawn, _DK + hex_str(_num++));
        while (!is_undefined(_data))
        {
            ds_list_add(dl_switch, GameObject_create(((_data >> 0) & 255) << 3, ((_data >> 8) & 255) << 3, SWITCH_OBJ, 1, -1, palidx));
            _data = ds_map_find_value(g.dm_spawn, _DK + hex_str(_num++));
        }
        if (val(ds_map_find_value(f.dm_challenges, challenge_id + "_Complete")))
        {
            sub_state = STATE_CMP2;
            set_xlyt(id, GOAL_CLM << 3, yt);
            i = ds_list_size(dl_switch) - 1;
            while (i >= 0)
            {
                with (ds_list_find_value(dl_switch, i))
                {
                    complete = 1;
                    pressed = 1;
                }
                i--;
            }
        }
        _CLM = xl >> 3;
        _ROW = yt >> 3;
        var i = (CLMS * ROWS) - 1;
        while (i >= 0)
        {
            ds_grid_set(global.dg_solid, _CLM + (i % CLMS), _ROW + (i div CLMS), 1);
            i--;
        }
        break;
    case 2:
        break;
    case 3:
        break;
}
