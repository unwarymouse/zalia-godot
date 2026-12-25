var _MUSIC_THEME1 = "_GetItem01";
var _MUSIC_THEME2 = "_GetItem02";
var _can_flash = 0;
switch (ITEM_TYPE)
{
    case "_CANDLE":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_GLOVE":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_RAFT":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_HAMMER":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_BOOTS":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        Overworld_tile_change_2a(global.OVERWORLD.TileChangeEvent_TYPE_BOOT1);
        break;
    case "_FLUTE":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_BRACELET":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_CROSS":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_RFAIRY":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        g.StatRestore_timer_hp = get_stat_max("_Heart");
        break;
    case "_BOOK":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_MEAT":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_PENDANT":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_SHIELD":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_SWORD":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_RING":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_ALLKEY":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_MASK":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_FEATHER":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_MAP1":
        f.items |= ITEM_BIT;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME2), -1, 0, -1, _MUSIC_THEME2);
        break;
    case "_MAP2":
        f.items |= ITEM_BIT;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME2), -1, 0, -1, _MUSIC_THEME2);
        break;
    case "_TROPHY":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_NOTE":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_MIRROR":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_FLOWER":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_CHILD":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_BOTTLE":
        f.items |= ITEM_BIT;
        _can_flash = 1;
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        break;
    case "_HEART":
        f.cont_pieces_hp += string_copy(ITEM_ID, string_length(ITEM_ID) - 3, 4);
        g.StatRestore_timer_hp = get_stat_max("_Heart");
        if (!(cont_piece_cnt_hp() % f.CONT_PIECE_PER))
        {
            aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        }
        else
        {
            aud_play_sound(get_audio_theme_track(_MUSIC_THEME2), -1, 0, -1, _MUSIC_THEME2);
        }
        break;
    case "_MAGIC":
        f.cont_pieces_mp += string_copy(ITEM_ID, string_length(ITEM_ID) - 3, 4);
        g.StatRestore_timer_mp = get_stat_max("_Magic");
        if (!(cont_piece_cnt_mp() % f.CONT_PIECE_PER))
        {
            aud_play_sound(get_audio_theme_track(_MUSIC_THEME1), -1, 0, -1, _MUSIC_THEME1);
        }
        else
        {
            aud_play_sound(get_audio_theme_track(_MUSIC_THEME2), -1, 0, -1, _MUSIC_THEME2);
        }
        break;
    case "_KEY":
        if (!is_undefined(ITEM_ID) && is_string(ITEM_ID))
        {
            ds_map_set(f.dm_keys, ITEM_ID + "_Acquired", 1);
        }
        f.key_count = get_key_count(g.dungeon_num);
        aud_play_sound(get_audio_theme_track("_StabItem"));
        break;
    case "_JAR":
        g.StatRestore_timer_mp += get_jar_restore_dur(ver);
        if (ver == 1 || ver == 3)
        {
            if (!is_undefined(ITEM_ID) && is_string(ITEM_ID))
            {
                ds_map_set(f.dm_jars, ITEM_ID + "_Acquired", 1);
            }
        }
        aud_play_sound(get_audio_theme_track("_StabItem"));
        break;
    case "_PBAG":
        if (!is_undefined(ITEM_ID) && is_string(ITEM_ID))
        {
            ds_map_set(f.dm_PBags, ITEM_ID + "_Acquired", 1);
        }
        aud_play_sound(get_audio_theme_track("_StabItem"));
        timer = g.XP_RISE_DURATION + 2;
        state = state_DROP;
        break;
    case "_1UP":
        lives++;
        if (!is_undefined(ITEM_ID) && is_string(ITEM_ID))
        {
            ds_map_set(f.dm_1up_doll, ITEM_ID + "_Acquired", 1);
        }
        aud_play_sound(get_audio_theme_track(_MUSIC_THEME2), -1, 0, -1, _MUSIC_THEME2);
        break;
}
if (_can_flash)
{
    var _DURATION = p.SpellFlash_DURATION1;
    p.Flash_Pal_timer = _DURATION;
    p.Flash_Bgr_timer = _DURATION;
    p.SpellFlash_PC_timer = _DURATION;
}
