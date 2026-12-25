with (Audio)
{
    switch (argument0)
    {
        case 0:
            aud_play_sound(get_audio_theme_track("_Stab"));
            aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
            break;
        case 1:
            aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
            aud_play_sound(get_audio_theme_track("_TypeChar"));
            break;
        case 2:
            aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
            aud_play_sound(get_audio_theme_track("_CursorSpellMenu"));
            break;
        case 3:
            aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
            aud_play_sound(get_audio_theme_track("_ElevatorMove"));
            break;
        case 4:
            aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
            aud_play_sound(get_audio_theme_track("_ItemDrop"));
            break;
        case 5:
            aud_play_sound(get_audio_theme_track("_Stab"));
            aud_play_sound(get_audio_theme_track("_TypeChar"));
            break;
        case 6:
            aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
            aud_play_sound(get_audio_theme_track("_CursorSpellMenu"));
            aud_play_sound(get_audio_theme_track("_ElevatorMove"));
            break;
        case 7:
            aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
            aud_play_sound(get_audio_theme_track("_BlockBreak"));
            break;
        case 8:
            aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
            aud_play_sound(get_audio_theme_track("_ElevatorMove"));
            aud_play_sound(get_audio_theme_track("_WalkWater02"));
            aud_play_sound(get_audio_theme_track("_ChooseChar"), 0, 0, 0.2);
            break;
        case 9:
            aud_play_sound(get_audio_theme_track("_ElevatorMove"));
            aud_play_sound(get_audio_theme_track("_WalkWater02"));
            break;
        case 10:
            aud_play_sound(55);
            aud_play_sound(get_audio_theme_track("_ItemDrop"));
            break;
        case 11:
            aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
            aud_play_sound(get_audio_theme_track("_EnemyDeath"));
            break;
        case 12:
            aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
            aud_play_sound(get_audio_theme_track("_EnemyDeath"));
            aud_play_sound(get_audio_theme_track("_Open_LockedDoor"));
            break;
        case 13:
            aud_play_sound(get_audio_theme_track("_BlockBreak"));
            aud_play_sound(get_audio_theme_track("_StrikeEnemy"), 0, 0, 0.5);
            break;
        case 14:
            aud_play_sound(get_audio_theme_track("_ItemDrop"));
            aud_play_sound(get_audio_theme_track("_Sword_Beam"));
            break;
        case 15:
            aud_play_sound(76);
            aud_play_sound(188, 255, 0, 0.7);
            aud_play_sound(get_audio_theme_track("_BlockBreak"), 255, 0, 0.4);
            aud_play_sound(163);
            break;
        case 16:
            aud_play_sound(45);
            aud_play_sound(42);
            break;
        case 17:
            aud_play_sound(max(0, asset_get_index("snd_ZeldaII_FDS_EncounterEnter")), 255, 0, 0.6);
            aud_play_sound(159);
            break;
        case 18:
            aud_play_sound(max(0, asset_get_index("snd_ZeldaII_FDS_Flute")), 255, 0, 0.6);
            aud_play_sound(75);
            break;
        case 19:
            aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
            aud_play_sound(get_audio_theme_track("_Boomerang"));
            break;
        case 20:
            aud_play_sound(163);
            aud_play_sound(get_audio_theme_track("_Stab"));
            break;
        case 21:
            aud_play_sound(163);
            aud_play_sound(get_audio_theme_track("_StrikeEnemy"));
            break;
        case 22:
            aud_play_sound(get_audio_theme_track("_BridgeCrumble"));
            aud_play_sound(get_audio_theme_track("_Boomerang"));
            aud_play_sound(get_audio_theme_track("_Stab"));
            break;
    }
}
