if (timer)
{
    exit;
}
if (GraphicsEffectsEditor_update_backout(Saturation_cursor == Saturation_BACK))
{
    exit;
}
if (pressed_move_cursor_v)
{
    var _DIR = sign_(!pressed_up);
    var _COUNT = ds_grid_width(dg_Saturation);
    repeat (_COUNT)
    {
        Saturation_cursor += _COUNT;
        Saturation_cursor += _DIR;
        Saturation_cursor %= _COUNT;
        if (Saturation_cursor == Saturation_ENABLE || Saturation_cursor == Saturation_DEFAULT || (ds_grid_get(dg_Saturation, Saturation_ENABLE, 5) && ds_grid_get(dg_Saturation, Saturation_cursor, 4)))
        {
            aud_play_sound(SOUND_CURSOR1, -1, -1, SOUND_VOLUME);
            break;
        }
    }
    timer = DURATION0;
    exit;
}
switch (Saturation_cursor)
{
    case Saturation_ENABLE:
        if (pressed_confirm2)
        {
            ds_grid_set(dg_Saturation, Saturation_ENABLE, 5, !ds_grid_get(dg_Saturation, Saturation_ENABLE, 5));
            if (ds_grid_get(dg_Saturation, Saturation_ENABLE, 5))
            {
                ds_grid_set(dg_Saturation, Saturation_ENABLE, 10, "ON");
            }
            else
            {
                ds_grid_set(dg_Saturation, Saturation_ENABLE, 10, "OFF");
            }
            ds_grid_set(dg_Main, Main_SATURATION, 10, ds_grid_get(dg_Saturation, Saturation_ENABLE, 10));
            ds_grid_set(dg_Main, Main_SATURATION, 5, ds_grid_get(dg_Saturation, Saturation_ENABLE, 5));
            save_game_pref();
            aud_play_sound(SOUND_CONFIRM2, -1, -1, SOUND_VOLUME);
            timer = DURATION0;
        }
        break;
    case Saturation_EDIT:
        if (pressed_right || pressed_left)
        {
            var _IDX = Saturation_EDIT;
            var _DIR = sign_(pressed_right);
            var _val = ds_grid_get(dg_Saturation, _IDX, 5);
            if ((_val > ds_grid_get(dg_Saturation, _IDX, 6) && !_DIR) || (_val < ds_grid_get(dg_Saturation, _IDX, 7) && _DIR))
            {
                if (Input.Other5_held)
                {
                    _val += (0.01 * _DIR);
                }
                else if (Input.Other6_held)
                {
                    _val += (0.005 * _DIR);
                }
                else
                {
                    _val += (0.001 * _DIR);
                }
                ds_grid_set(dg_Saturation, _IDX, 5, clamp(_val, ds_grid_get(dg_Saturation, _IDX, 6), ds_grid_get(dg_Saturation, _IDX, 7)));
                ds_grid_set(dg_Saturation, _IDX, 10, string_format(ds_grid_get(dg_Saturation, _IDX, 5), 1, 4));
                save_game_pref();
                aud_play_sound(SOUND_CURSOR2, -1, -1, SOUND_VOLUME);
                timer = DURATION0;
            }
        }
        break;
    case Saturation_DEFAULT:
        if (pressed_confirm1)
        {
            ds_grid_set(dg_Saturation, Saturation_EDIT, 5, ds_grid_get(dg_Saturation, Saturation_EDIT, 8));
            save_game_pref();
            aud_play_sound(SOUND_CONFIRM1, -1, -1, SOUND_VOLUME);
            timer = DURATION0;
        }
        break;
    case Saturation_BACK:
        break;
}
