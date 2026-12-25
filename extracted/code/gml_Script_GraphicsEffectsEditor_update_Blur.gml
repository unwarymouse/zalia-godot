if (timer)
{
    exit;
}
if (GraphicsEffectsEditor_update_backout(Blur_cursor == Blur_BACK))
{
    exit;
}
if (pressed_move_cursor_v)
{
    var _DIR = sign_(!pressed_up);
    var _COUNT = ds_grid_width(dg_Blur);
    repeat (_COUNT)
    {
        Blur_cursor += _COUNT;
        Blur_cursor += _DIR;
        Blur_cursor %= _COUNT;
        if (Blur_cursor == Blur_ENABLE || Blur_cursor == Blur_DEFAULT || (ds_grid_get(dg_Blur, Blur_ENABLE, 5) && ds_grid_get(dg_Blur, Blur_cursor, 4)))
        {
            aud_play_sound(SOUND_CURSOR1, -1, -1, SOUND_VOLUME);
            break;
        }
    }
    timer = DURATION0;
    exit;
}
switch (Blur_cursor)
{
    case Blur_ENABLE:
        if (pressed_confirm2)
        {
            ds_grid_set(dg_Blur, Blur_ENABLE, 5, !ds_grid_get(dg_Blur, Blur_ENABLE, 5));
            if (ds_grid_get(dg_Blur, Blur_ENABLE, 5))
            {
                ds_grid_set(dg_Blur, Blur_ENABLE, 10, "ON");
            }
            else
            {
                ds_grid_set(dg_Blur, Blur_ENABLE, 10, "OFF");
            }
            ds_grid_set(dg_Main, Main_BLUR, 10, ds_grid_get(dg_Blur, Blur_ENABLE, 10));
            ds_grid_set(dg_Main, Main_BLUR, 5, ds_grid_get(dg_Blur, Blur_ENABLE, 5));
            save_game_pref();
            aud_play_sound(SOUND_CONFIRM2, -1, -1, SOUND_VOLUME);
            timer = DURATION0;
        }
        break;
    case Blur_EDIT:
        if (pressed_right || pressed_left)
        {
            var _IDX = Blur_EDIT;
            var _DIR = sign_(pressed_right);
            var _val = ds_grid_get(dg_Blur, _IDX, 5);
            if ((_val > ds_grid_get(dg_Blur, _IDX, 6) && !_DIR) || (_val < ds_grid_get(dg_Blur, _IDX, 7) && _DIR))
            {
                if (Input.Other5_held)
                {
                    _val += (0.1 * _DIR);
                }
                else if (Input.Other6_held)
                {
                    _val += (0.05 * _DIR);
                }
                else
                {
                    _val += (0.01 * _DIR);
                }
                ds_grid_set(dg_Blur, _IDX, 5, clamp(_val, ds_grid_get(dg_Blur, _IDX, 6), ds_grid_get(dg_Blur, _IDX, 7)));
                ds_grid_set(dg_Blur, _IDX, 10, string_format(ds_grid_get(dg_Blur, _IDX, 5), 1, 4));
                save_game_pref();
                aud_play_sound(SOUND_CURSOR2, -1, -1, SOUND_VOLUME);
                timer = DURATION0;
            }
        }
        break;
    case Blur_DEFAULT:
        if (pressed_confirm1)
        {
            ds_grid_set(dg_Blur, Blur_EDIT, 5, ds_grid_get(dg_Blur, Blur_EDIT, 8));
            save_game_pref();
            aud_play_sound(SOUND_CONFIRM1, -1, -1, SOUND_VOLUME);
            timer = DURATION0;
        }
        break;
    case Blur_BACK:
        break;
}
