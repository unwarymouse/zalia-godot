if (timer)
{
    exit;
}
if (GraphicsEffectsEditor_update_backout(Bloom_cursor == Bloom_BACK))
{
    exit;
}
if (pressed_move_cursor_v)
{
    var _DIR = sign_(!pressed_up);
    var _COUNT = ds_grid_width(dg_Bloom);
    repeat (_COUNT)
    {
        Bloom_cursor += _COUNT;
        Bloom_cursor += _DIR;
        Bloom_cursor %= _COUNT;
        if (Bloom_cursor == Bloom_ENABLE || Bloom_cursor == Bloom_DEFAULT || (ds_grid_get(dg_Bloom, Bloom_ENABLE, 5) && ds_grid_get(dg_Bloom, Bloom_cursor, 4)))
        {
            aud_play_sound(SOUND_CURSOR1, -1, -1, SOUND_VOLUME);
            break;
        }
    }
    timer = DURATION0;
    exit;
}
if (isVal(Bloom_cursor, Bloom_A, Bloom_B, Bloom_C, Bloom_D, Bloom_E, Bloom_F, Bloom_G))
{
    if (pressed_right || pressed_left)
    {
        var _IDX = Bloom_cursor;
        var _DIR = sign_(pressed_right);
        var _val = ds_grid_get(dg_Bloom, _IDX, 5);
        if ((_val > ds_grid_get(dg_Bloom, _IDX, 6) && !_DIR) || (_val < ds_grid_get(dg_Bloom, _IDX, 7) && _DIR))
        {
            var _val1 = 0.01;
            var _val2 = 0.05;
            var _val3 = 0.1;
            switch (Bloom_cursor)
            {
                case Bloom_A:
                    _val1 = 0.0005;
                    _val2 = 0.002;
                    _val3 = 0.005;
                    break;
                case Bloom_B:
                    _val1 = 0.001;
                    _val2 = 0.005;
                    _val3 = 0.01;
                    break;
                case Bloom_C:
                    _val1 = 0.001;
                    _val2 = 0.005;
                    _val3 = 0.01;
                    break;
                case Bloom_D:
                    _val1 = 0.001;
                    _val2 = 0.005;
                    _val3 = 0.01;
                    break;
                case Bloom_E:
                    _val1 = 0.01;
                    _val2 = 0.05;
                    _val3 = 0.1;
                    break;
                case Bloom_F:
                    _val1 = 0.01;
                    _val2 = 0.05;
                    _val3 = 0.1;
                    break;
                case Bloom_G:
                    _val1 = 0.01;
                    _val2 = 0.05;
                    _val3 = 0.1;
                    break;
            }
            if (Input.Other5_held)
            {
                _val += (_val3 * _DIR);
            }
            else if (Input.Other6_held)
            {
                _val += (_val2 * _DIR);
            }
            else
            {
                _val += (_val1 * _DIR);
            }
            ds_grid_set(dg_Bloom, _IDX, 5, clamp(_val, ds_grid_get(dg_Bloom, _IDX, 6), ds_grid_get(dg_Bloom, _IDX, 7)));
            ds_grid_set(dg_Bloom, _IDX, 10, string_format(ds_grid_get(dg_Bloom, _IDX, 5), 1, 4));
            save_game_pref();
            aud_play_sound(SOUND_CURSOR2, -1, -1, SOUND_VOLUME);
            timer = DURATION0;
        }
    }
    exit;
}
switch (Bloom_cursor)
{
    case Bloom_ENABLE:
        if (pressed_confirm2)
        {
            ds_grid_set(dg_Bloom, Bloom_ENABLE, 5, !ds_grid_get(dg_Bloom, Bloom_ENABLE, 5));
            if (ds_grid_get(dg_Bloom, Bloom_ENABLE, 5))
            {
                ds_grid_set(dg_Bloom, Bloom_ENABLE, 10, "ON");
            }
            else
            {
                ds_grid_set(dg_Bloom, Bloom_ENABLE, 10, "OFF");
            }
            ds_grid_set(dg_Main, Main_BLOOM, 10, ds_grid_get(dg_Bloom, Bloom_ENABLE, 10));
            ds_grid_set(dg_Main, Main_BLOOM, 5, ds_grid_get(dg_Bloom, Bloom_ENABLE, 5));
            save_game_pref();
            aud_play_sound(SOUND_CONFIRM2, -1, -1, SOUND_VOLUME);
            timer = DURATION0;
        }
        break;
    case Bloom_DEFAULT:
        if (pressed_confirm1)
        {
            ds_grid_set(dg_Bloom, Bloom_A, 5, ds_grid_get(dg_Bloom, Bloom_A, 8));
            ds_grid_set(dg_Bloom, Bloom_B, 5, ds_grid_get(dg_Bloom, Bloom_B, 8));
            ds_grid_set(dg_Bloom, Bloom_C, 5, ds_grid_get(dg_Bloom, Bloom_C, 8));
            ds_grid_set(dg_Bloom, Bloom_D, 5, ds_grid_get(dg_Bloom, Bloom_D, 8));
            ds_grid_set(dg_Bloom, Bloom_E, 5, ds_grid_get(dg_Bloom, Bloom_E, 8));
            ds_grid_set(dg_Bloom, Bloom_F, 5, ds_grid_get(dg_Bloom, Bloom_F, 8));
            ds_grid_set(dg_Bloom, Bloom_G, 5, ds_grid_get(dg_Bloom, Bloom_G, 8));
            save_game_pref();
            aud_play_sound(SOUND_CONFIRM1, -1, -1, SOUND_VOLUME);
            timer = DURATION0;
        }
        break;
    case Bloom_BACK:
        break;
}
