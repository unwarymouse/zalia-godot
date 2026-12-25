if (timer)
{
    exit;
}
if (GraphicsEffectsEditor_update_backout(Scanlines_cursor == Scanlines_BACK))
{
    exit;
}
if (pressed_move_cursor_v)
{
    var _DIR = sign_(!pressed_up);
    var _COUNT = ds_grid_width(dg_Scanlines);
    repeat (_COUNT)
    {
        Scanlines_cursor += _COUNT;
        Scanlines_cursor += _DIR;
        Scanlines_cursor %= _COUNT;
        if (Scanlines_cursor == Scanlines_ENABLE || Scanlines_cursor == Scanlines_DEFAULT || (ds_grid_get(dg_Scanlines, Scanlines_ENABLE, 5) && ds_grid_get(dg_Scanlines, Scanlines_cursor, 4)))
        {
            aud_play_sound(SOUND_CURSOR1, -1, -1, SOUND_VOLUME);
            break;
        }
    }
    timer = DURATION0;
    exit;
}
switch (Scanlines_cursor)
{
    case Scanlines_ENABLE:
        if (pressed_confirm2)
        {
            ds_grid_set(dg_Scanlines, Scanlines_ENABLE, 5, !ds_grid_get(dg_Scanlines, Scanlines_ENABLE, 5));
            if (ds_grid_get(dg_Scanlines, Scanlines_ENABLE, 5))
            {
                ds_grid_set(dg_Scanlines, Scanlines_ENABLE, 10, "ON");
            }
            else
            {
                ds_grid_set(dg_Scanlines, Scanlines_ENABLE, 10, "OFF");
            }
            ds_grid_set(dg_Main, Main_SCANLINES, 10, ds_grid_get(dg_Scanlines, Scanlines_ENABLE, 10));
            ds_grid_set(dg_Main, Main_SCANLINES, 5, ds_grid_get(dg_Scanlines, Scanlines_ENABLE, 5));
            save_game_pref();
            aud_play_sound(SOUND_CONFIRM2, -1, -1, SOUND_VOLUME);
            timer = DURATION0;
        }
        break;
    case Scanlines_EDIT:
        if (pressed_right || pressed_left)
        {
            var _IDX = Scanlines_EDIT;
            var _DIR = -sign_(pressed_right);
            var _val = ds_grid_get(dg_Scanlines, _IDX, 5);
            if ((_val > ds_grid_get(dg_Scanlines, _IDX, 6) && !_DIR) || (_val < ds_grid_get(dg_Scanlines, _IDX, 7) && _DIR))
            {
                if (Input.Other5_held)
                {
                    _val += (0.05 * _DIR);
                }
                else if (Input.Other6_held)
                {
                    _val += (0.01 * _DIR);
                }
                else
                {
                    _val += (0.005 * _DIR);
                }
                ds_grid_set(dg_Scanlines, _IDX, 5, clamp(_val, ds_grid_get(dg_Scanlines, _IDX, 6), ds_grid_get(dg_Scanlines, _IDX, 7)));
                _val = (ds_grid_get(dg_Scanlines, _IDX, 7) - ds_grid_get(dg_Scanlines, _IDX, 6)) / 2;
                _val = ds_grid_get(dg_Scanlines, _IDX, 6) + _val;
                _val += (_val - ds_grid_get(dg_Scanlines, _IDX, 5));
                ds_grid_set(dg_Scanlines, _IDX, 10, string_format(_val, 1, 4));
                save_game_pref();
                aud_play_sound(SOUND_CURSOR2, -1, -1, SOUND_VOLUME);
                timer = DURATION0;
            }
        }
        break;
    case Scanlines_DEFAULT:
        if (pressed_confirm1)
        {
            ds_grid_set(dg_Scanlines, Scanlines_EDIT, 5, ds_grid_get(dg_Scanlines, Scanlines_EDIT, 8));
            save_game_pref();
            aud_play_sound(SOUND_CONFIRM1, -1, -1, SOUND_VOLUME);
            timer = DURATION0;
        }
        break;
    case Scanlines_BACK:
        break;
}
