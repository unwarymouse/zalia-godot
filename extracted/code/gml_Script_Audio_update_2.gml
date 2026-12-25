if (audio_is_playing(mus_rm_inst))
{
    var _NAME = ds_map_find_value(dm_music_inst, string(mus_rm_inst) + "_Audio" + "_Asset" + "_Name");
    if (!is_undefined(_NAME))
    {
        var _INTRO_LEN = val(ds_map_find_value(dm, _NAME + "_Intro" + "_Length"));
        if (_INTRO_LEN > 0)
        {
            var _BODY_LEN = val(ds_map_find_value(dm, _NAME + "_Body" + "_Length"));
            var _POS = audio_sound_get_track_position(mus_rm_inst);
            if (_POS >= (_INTRO_LEN + _BODY_LEN))
            {
                audio_sound_set_track_position(mus_rm_inst, _POS - _BODY_LEN);
            }
            exit;
        }
    }
}
if (can_play_boss_music && !audio_is_playing(mus_rm_inst) && instance_exists(Boss))
{
    if (Boss.MusicBattle_BODY && (!Boss.MusicBattle_INTRO || val(ds_map_find_value(dm_music_inst, string(mus_rm_inst) + "_Audio" + "_Asset" + "_Name")) == audio_get_name(Boss.MusicBattle_INTRO)))
    {
        aud_play_sound(Boss.MusicBattle_BODY, PRIORITY_TOP, 1, -1, Boss.MusicBattle_THEME);
    }
    else
    {
        aud_play_sound(get_audio_theme_track("_Boss01"), PRIORITY_TOP, 1, -1, "_Boss01");
    }
}
if (can_play_mus_rm_body && mus_rm_body != 0 && !audio_is_playing(mus_rm_inst))
{
    var _audio_asset = 0;
    var _play_pos = 0;
    var _NAME = audio_get_name(mus_rm_body);
    var _INTRO_LEN = val(ds_map_find_value(dm, _NAME + "_Intro" + "_Length"));
    if (_INTRO_LEN > 0)
    {
        if (!val(ds_map_find_value(dm, rm_music_theme + "_Intro_CanPlay")))
        {
            _play_pos = _INTRO_LEN + 0.001;
        }
        ds_map_set(dm, rm_music_theme + "_Intro_CanPlay", 0);
        _audio_asset = mus_rm_body;
    }
    else if (mus_rm_intr != 0 && val(ds_map_find_value(dm, rm_music_theme + "_Intro_CanPlay")))
    {
        ds_map_set(dm, rm_music_theme + "_Intro_CanPlay", 0);
        _audio_asset = mus_rm_intr;
    }
    else
    {
        _audio_asset = mus_rm_body;
    }
    if (_audio_asset)
    {
        aud_play_sound(_audio_asset, PRIORITY_TOP, _audio_asset == mus_rm_body, -1, rm_music_theme);
        if (_play_pos > 0)
        {
            audio_sound_set_track_position(mus_rm_inst, _play_pos);
        }
        if (mus_rm_body_last_pos > 0 && mus_asset_name_interrupted != 0 && val(ds_map_find_value(dm, "_SceneMusicThemeException02" + mus_asset_name_interrupted)))
        {
            _NAME = audio_get_name(mus_rm_inst);
            if (val(ds_map_find_value(dm, "_SceneMusicThemeException02" + _NAME)))
            {
                if ((mus_rm_intr && _NAME == audio_get_name(mus_rm_intr) && _NAME == mus_asset_name_interrupted) || (mus_rm_body && _NAME == audio_get_name(mus_rm_body) && _NAME == mus_asset_name_interrupted))
                {
                    mus_asset_name_interrupted = 0;
                    audio_sound_set_track_position(mus_rm_inst, mus_rm_body_last_pos);
                    audio_sound_gain(mus_rm_inst, 0, 0);
                    audio_sound_gain(mus_rm_inst, val(ds_map_find_value(dm, _NAME + "_Volume"), 0.5), 500);
                }
            }
        }
    }
}
if (mus_rm_body != 0 && audio_is_playing(mus_rm_body))
{
    mus_asset_name_interrupted = 0;
}
if (encounter_sound_inst && !audio_is_playing(encounter_sound_inst))
{
    encounter_sound_inst = 0;
}
