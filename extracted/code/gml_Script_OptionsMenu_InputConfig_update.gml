switch (InputConfigState)
{
    case InputConfigState_MAIN:
        if (!timer)
        {
            var _CLOSE = Backout_requested;
            if (!_CLOSE)
            {
                if (keyboard_check_pressed(vk_space) || keyboard_check_pressed(vk_enter) || a_button_pressed || start_button_pressed)
                {
                    switch (InputConfigOption)
                    {
                        case InputConfigOption_BACK:
                            _CLOSE = 1;
                            break;
                        case InputConfigOption_DEFAULT:
                            gamepad_set_default();
                            aud_play_sound(CONFIRM_SOUND1);
                            timer = DURATION1;
                            break;
                        default:
                            aud_play_sound(CONFIRM_SOUND1);
                            timer = DURATION1;
                            InputConfigState = InputConfigState_EDITING;
                            exit;
                            break;
                    }
                }
            }
            if (_CLOSE)
            {
                aud_play_sound(BACK_SOUND1);
                timer = DURATION1;
                menu_state = menu_state_MAIN;
                break;
            }
        }
        if (!timer2)
        {
            var _Cursor_DIR = bit_dir(gui_tmr_cursor_v());
            if (abs(_Cursor_DIR))
            {
                InputConfigOption += InputConfigOption_COUNT;
                InputConfigOption += _Cursor_DIR;
                InputConfigOption %= InputConfigOption_COUNT;
                aud_play_sound(CURSOR_SOUND1);
                timer2 = DURATION2;
                break;
            }
        }
        break;
    case InputConfigState_EDITING:
        if (timer)
        {
            break;
        }
        if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_backspace))
        {
            aud_play_sound(BACK_SOUND1);
            timer = DURATION1;
            InputConfigState = InputConfigState_MAIN;
            break;
        }
        if (Input.GP_pressed)
        {
            var _pressed_val = 0;
            if (Input.GP_DPadR_pressed)
            {
                _pressed_val = 32784;
            }
            else if (Input.GP_DPadL_pressed)
            {
                _pressed_val = 32783;
            }
            else if (Input.GP_DPadD_pressed)
            {
                _pressed_val = 32782;
            }
            else if (Input.GP_DPadU_pressed)
            {
                _pressed_val = 32781;
            }
            else if (Input.GP_Face1_pressed)
            {
                _pressed_val = 32769;
            }
            else if (Input.GP_Face2_pressed)
            {
                _pressed_val = 32770;
            }
            else if (Input.GP_Face3_pressed)
            {
                _pressed_val = 32771;
            }
            else if (Input.GP_Face4_pressed)
            {
                _pressed_val = 32772;
            }
            else if (Input.GP_Select_pressed)
            {
                _pressed_val = 32777;
            }
            else if (Input.GP_Start_pressed)
            {
                _pressed_val = 32778;
            }
            else if (Input.GP_Shoulder1L_pressed)
            {
                _pressed_val = 32773;
            }
            else if (Input.GP_Shoulder1R_pressed)
            {
                _pressed_val = 32774;
            }
            else if (Input.GP_Shoulder2L_pressed)
            {
                _pressed_val = 32775;
            }
            else if (Input.GP_Shoulder2R_pressed)
            {
                _pressed_val = 32776;
            }
            var _option_val = 0;
            switch (InputConfigOption)
            {
                case InputConfigOption_RIGHT:
                    _option_val = Input.GP_right;
                    break;
                case InputConfigOption_LEFT:
                    _option_val = Input.GP_left;
                    break;
                case InputConfigOption_DOWN:
                    _option_val = Input.GP_down;
                    break;
                case InputConfigOption_UP:
                    _option_val = Input.GP_up;
                    break;
                case InputConfigOption_MAGIC:
                    _option_val = Input.GP_magic;
                    break;
                case InputConfigOption_PAUSE:
                    _option_val = Input.GP_pause;
                    break;
                case InputConfigOption_ATTACK:
                    _option_val = Input.GP_attack;
                    break;
                case InputConfigOption_JUMP:
                    _option_val = Input.GP_jump;
                    break;
            }
            if (_pressed_val && _option_val)
            {
                if (_option_val != _pressed_val)
                {
                    switch (_pressed_val)
                    {
                        case Input.GP_right:
                            Input.GP_right = _option_val;
                            break;
                        case Input.GP_left:
                            Input.GP_left = _option_val;
                            break;
                        case Input.GP_down:
                            Input.GP_down = _option_val;
                            break;
                        case Input.GP_up:
                            Input.GP_up = _option_val;
                            break;
                        case Input.GP_magic:
                            Input.GP_magic = _option_val;
                            break;
                        case Input.GP_pause:
                            Input.GP_pause = _option_val;
                            break;
                        case Input.GP_attack:
                            Input.GP_attack = _option_val;
                            break;
                        case Input.GP_jump:
                            Input.GP_jump = _option_val;
                            break;
                        case Input.GP_other1:
                            Input.GP_other1 = _option_val;
                            break;
                        case Input.GP_other2:
                            Input.GP_other2 = _option_val;
                            break;
                        case Input.GP_other3:
                            Input.GP_other3 = _option_val;
                            break;
                        case Input.GP_other4:
                            Input.GP_other4 = _option_val;
                            break;
                        case Input.GP_other5:
                            Input.GP_other5 = _option_val;
                            break;
                        case Input.GP_other6:
                            Input.GP_other6 = _option_val;
                            break;
                    }
                    switch (InputConfigOption)
                    {
                        case InputConfigOption_RIGHT:
                            Input.GP_right = _pressed_val;
                            break;
                        case InputConfigOption_LEFT:
                            Input.GP_left = _pressed_val;
                            break;
                        case InputConfigOption_DOWN:
                            Input.GP_down = _pressed_val;
                            break;
                        case InputConfigOption_UP:
                            Input.GP_up = _pressed_val;
                            break;
                        case InputConfigOption_MAGIC:
                            Input.GP_magic = _pressed_val;
                            break;
                        case InputConfigOption_PAUSE:
                            Input.GP_pause = _pressed_val;
                            break;
                        case InputConfigOption_ATTACK:
                            Input.GP_attack = _pressed_val;
                            break;
                        case InputConfigOption_JUMP:
                            Input.GP_jump = _pressed_val;
                            break;
                    }
                    with (Input)
                    {
                        var _GP_NAME = gamepad_get_description(gamepad_slot);
                        var _num = val(ds_map_find_value(dm_UserInputConfig, _GP_NAME + "_gamepad_num"));
                        if (!_num)
                        {
                            _num = 0;
                            while (1)
                            {
                                _datakey = "gamepad" + hex_str(++_num);
                                if (is_undefined(ds_map_find_value(dm_UserInputConfig, _datakey + "_name")))
                                {
                                    break;
                                }
                            }
                        }
                        var _datakey = "gamepad" + hex_str(_num);
                        var _datakey1 = _datakey + "_gp_";
                        ds_map_set(dm_UserInputConfig, _GP_NAME + "_gamepad_num", _num);
                        ds_map_set(dm_UserInputConfig, _datakey + "_name", _GP_NAME);
                        ds_map_set(dm_UserInputConfig, _datakey1 + "right", GP_right);
                        ds_map_set(dm_UserInputConfig, _datakey1 + "left", GP_left);
                        ds_map_set(dm_UserInputConfig, _datakey1 + "down", GP_down);
                        ds_map_set(dm_UserInputConfig, _datakey1 + "up", GP_up);
                        ds_map_set(dm_UserInputConfig, _datakey1 + "magic", GP_magic);
                        ds_map_set(dm_UserInputConfig, _datakey1 + "pause", GP_pause);
                        ds_map_set(dm_UserInputConfig, _datakey1 + "jump", GP_jump);
                        ds_map_set(dm_UserInputConfig, _datakey1 + "attack", GP_attack);
                        ds_map_set(dm_UserInputConfig, _datakey1 + "other1", GP_other1);
                        ds_map_set(dm_UserInputConfig, _datakey1 + "other2", GP_other2);
                        ds_map_set(dm_UserInputConfig, _datakey1 + "other3", GP_other3);
                        ds_map_set(dm_UserInputConfig, _datakey1 + "other4", GP_other4);
                        ds_map_set(dm_UserInputConfig, _datakey1 + "other5", GP_other5);
                        ds_map_set(dm_UserInputConfig, _datakey1 + "other6", GP_other6);
                    }
                    save_game_pref();
                    aud_play_sound(CONFIRM_SOUND1);
                    timer = DURATION1;
                }
            }
            else
            {
                aud_play_sound(BACK_SOUND1);
                timer = DURATION1;
            }
            InputConfigState = InputConfigState_MAIN;
        }
        break;
}
