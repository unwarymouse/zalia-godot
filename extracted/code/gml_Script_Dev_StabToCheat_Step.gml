if (!g.use_StabToCheat)
{
    is_active = 0;
    exit;
}
if (!is_active)
{
    if (g.use_StabToCheat)
    {
        is_active = 1;
        Dev_StabToCheat_update_1a();
    }
    exit;
}
if (is_active && g.use_StabToCheat)
{
    if (!global.pc.SwordHB_collidable)
    {
        collided_cheat = 0;
        exit;
    }
    if (collided_cheat)
    {
        exit;
    }
    var _num = 0;
    PC_update_sword_hb();
    for (var _i = 0; _i < OPTION_CNT; _i++)
    {
        if (rectInRect(ds_grid_get(dg_hb, _i, 0), ds_grid_get(dg_hb, _i, 1), ds_grid_get(dg_hb, _i, 2), ds_grid_get(dg_hb, _i, 3), global.pc.SwordHB_x, global.pc.SwordHB_y, global.pc.SwordHB_w, global.pc.SwordHB_h))
        {
            collided_cheat = 1;
            _num = _i + 1;
            break;
        }
    }
    if (!collided_cheat)
    {
        exit;
    }
    if (inRange(_num, 1, 8))
    {
        var _bit = 1 << (_num - 1);
        if (!(f.items & _bit))
        {
            f.items |= _bit;
        }
        else
        {
            f.items &= ~_bit;
            aud_play_sound(SND_REMOVE);
            exit;
        }
        global.pc.HoldItem_timer = 32;
        global.pc.HoldItem_palidx = global.PI_MOB_ORG;
        global.pc.HoldItem_ver = 1;
        global.pc.HoldItem_object = 152;
        if (_num == 2)
        {
            global.pc.HoldItem_object = 153;
        }
        if (_num == 3)
        {
            global.pc.HoldItem_object = 154;
        }
        if (_num == 4)
        {
            global.pc.HoldItem_object = 155;
        }
        if (_num == 5)
        {
            global.pc.HoldItem_object = 156;
        }
        if (_num == 6)
        {
            global.pc.HoldItem_object = 157;
        }
        if (_num == 7)
        {
            global.pc.HoldItem_object = 158;
        }
        if (_num == 8)
        {
            global.pc.HoldItem_object = 159;
        }
        aud_play_sound(get_audio_theme_track("_GetItem01"), -1, 0, -1, "_GetItem01");
    }
    else if (inRange(_num, 9, 10))
    {
        var _bit = 1;
        if (_num == 10)
        {
            _bit = 2;
        }
        if (f.skills & _bit)
        {
            f.skills &= ~_bit;
            aud_play_sound(SND_REMOVE);
            exit;
        }
        f.skills |= _bit;
        aud_play_sound(get_audio_theme_track("_GetSpell"), -1, 0, -1, "_GetSpell");
    }
    else if (inRange(_num, 11, 18))
    {
        var _bit = 1 << (_num - 11);
        if (f.spells & _bit)
        {
            f.spells &= ~_bit;
            aud_play_sound(SND_REMOVE);
            exit;
        }
        f.spells |= _bit;
        aud_play_sound(get_audio_theme_track("_GetSpell"), -1, 0, -1, "_GetSpell");
    }
    else if (inRange(_num, 19, 20))
    {
        var _added = "";
        if (_num == 19)
        {
            if (cont_cnt_hp() == f.CONT_MAX_HP)
            {
                exit;
            }
            var _COUNT = f.CONT_PIECE_PER_HP - (cont_piece_cnt_hp() % f.CONT_PIECE_PER_HP);
            for (var _i = 0; _i < _COUNT; _i++)
            {
                for (var _j = 0; _j < f.CONT_PIECE_MAX_HP; _j++)
                {
                    var _can_add = 1;
                    var _str = hex_str((_j div f.CONT_PIECE_PER_HP) + 1);
                    _str += hex_str((_j % f.CONT_PIECE_PER_HP) + 1);
                    var _count = cont_piece_cnt_hp();
                    for (var _k = 0; _k < _count; _k++)
                    {
                        var _str1 = string_copy(f.cont_pieces_hp, (_k << 2) + 1, 4);
                        if (_str1 == _str)
                        {
                            _can_add = 0;
                            break;
                        }
                    }
                    if (_can_add)
                    {
                        _added += _str;
                        f.cont_pieces_hp += _str;
                        break;
                    }
                }
            }
            if (string_length(_added))
            {
                g.StatRestore_timer_hp = 255;
            }
        }
        else
        {
            if (cont_cnt_mp() == f.CONT_MAX_MP)
            {
                exit;
            }
            var _COUNT = f.CONT_PIECE_PER_MP - (cont_piece_cnt_mp() % f.CONT_PIECE_PER_MP);
            for (var _i = 0; _i < _COUNT; _i++)
            {
                for (var _j = 0; _j < f.CONT_PIECE_MAX_MP; _j++)
                {
                    var _can_add = 1;
                    var _str = hex_str((_j div f.CONT_PIECE_PER_MP) + 1);
                    _str += hex_str((_j % f.CONT_PIECE_PER_MP) + 1);
                    var _count = cont_piece_cnt_mp();
                    for (var _k = 0; _k < _count; _k++)
                    {
                        var _str1 = string_copy(f.cont_pieces_mp, (_k << 2) + 1, 4);
                        if (_str1 == _str)
                        {
                            _can_add = 0;
                            break;
                        }
                    }
                    if (_can_add)
                    {
                        _added += _str;
                        f.cont_pieces_mp += _str;
                        break;
                    }
                }
            }
            if (string_length(_added))
            {
                g.StatRestore_timer_mp = 255;
            }
        }
        if (string_length(_added))
        {
            global.pc.HoldItem_object = 181;
            if (_num == 20)
            {
                global.pc.HoldItem_object = 182;
            }
            global.pc.HoldItem_timer = 32;
            global.pc.HoldItem_palidx = global.PI_MOB_RED;
            aud_play_sound(get_audio_theme_track("_Fanfare"), -1, 0, -1, "_Fanfare");
        }
    }
    else if (inRange(_num, 21, 23))
    {
        if (_num == 21)
        {
            if (f.level_atk >= 8)
            {
                exit;
            }
            f.level_atk++;
        }
        else if (_num == 22)
        {
            if (f.level_mag >= 8)
            {
                exit;
            }
            f.level_mag++;
        }
        else if (_num == 22)
        {
            if (f.level_lif >= 8)
            {
                exit;
            }
            f.level_lif++;
        }
        aud_play_sound(get_audio_theme_track("_Fanfare"), -1, 0, -1, "_Fanfare");
    }
    else if (inRange(_num, 24, 26))
    {
        if (_num == 24)
        {
            if (f.level_atk < 1)
            {
                exit;
            }
            f.level_atk--;
        }
        else if (_num == 25)
        {
            if (f.level_mag < 1)
            {
                exit;
            }
            f.level_mag--;
        }
        else if (_num == 26)
        {
            if (f.level_lif < 1)
            {
                exit;
            }
            f.level_lif--;
        }
        aud_play_sound(SND_REMOVE);
    }
    else if (inRange(_num, 27, 31))
    {
        var _NUM = _num - 27;
        switch (_NUM)
        {
            case 0:
                g.StatRestore_timer_mp += get_jar_restore_dur(1);
                break;
            case 1:
                f.xpPending += 50;
                f.xpPending &= 65535;
                break;
            case 2:
                f.xpPending += 100;
                f.xpPending &= 65535;
                break;
            case 3:
                f.xpPending += 250;
                f.xpPending &= 65535;
                break;
            case 4:
                f.xpPending += 500;
                f.xpPending &= 65535;
                break;
        }
    }
    else if (_num == 32)
    {
        f.hp = 0;
        global.pc.is_dead = 1;
    }
    aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
}
