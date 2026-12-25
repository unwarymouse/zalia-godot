show_debug_message("Audio_Room_Start()");
var _ROOM_A = g.room_type == "A";
var _ROOM_B = g.room_type == "B";
var _ROOM_C = g.room_type == "C";
var _RM_NAME = g.rm_name;
if (!_ROOM_A)
{
    _RM_NAME = room_get_name(room);
}
switch (room)
{
    case rmB_Title:
        _RM_NAME = "_Title_00";
        break;
    case rmB_FileSelect:
        _RM_NAME = "_FileSelect_00";
        break;
    case rmC_Overworld_A:
        _RM_NAME = "_OvrwA_00";
        break;
}
var _AREA_NAME = ds_grid_get(global.OVERWORLD.dg_AreaNames, (global.OVERWORLD.pcrc >> 0) & 255, (global.OVERWORLD.pcrc >> 8) & 255);
can_play_boss_music = 0;
mus_rm_body_prev = mus_rm_body;
rm_music_theme_prev = rm_music_theme;
rm_music_theme = val(ds_map_find_value(g.dm_rm, _RM_NAME + "_Music"), "undefined");
rm_music_theme = val(ds_map_find_value(f.dm_rando, _RM_NAME + "_Music"), rm_music_theme);
if (room == rmB_ContinueSave)
{
    rm_music_theme = "_ContinueSave";
}
else if (!_ROOM_B)
{
    if (_ROOM_A && g.town_name == "_Bulblin" && !global.pc.Disguise_enabled)
    {
        rm_music_theme = "_Battle02";
    }
    else if (_ROOM_A && g.rm_name == val(ds_map_find_value(g.dm_rm, "GameEnd1B_RM_NAME")) && rm_music_theme == "_WakeZelda" && f.quest_num >= 2)
    {
        rm_music_theme = "_WakeZelda2";
    }
    else
    {
        var _c1 = 0;
        if (_ROOM_A && !is_undefined(ds_map_find_value(dm, "_SceneMusicThemeException01" + _RM_NAME)))
        {
            if (!is_undefined(ds_map_find_value(dm, "_SceneMusicThemeException01" + audio_set)) || (string_pos("RANDOM", string_upper(audio_set)) && !is_undefined(ds_map_find_value(dm, "_SceneMusicThemeException01" + audio_get_name(mus_rm_body_prev)))))
            {
                _c1 = 1;
            }
        }
        if (_c1 && (g.town_num || g.dungeon_num))
        {
            if (g.town_num)
            {
                rm_music_theme = g.town_name;
            }
            else if (g.dungeon_num)
            {
                rm_music_theme = "_Dungeon" + hex_str(g.dungeon_num);
            }
        }
        else if (_c1 || _ROOM_C)
        {
            if (string_pos("DEATH MOUNTAIN", _AREA_NAME))
            {
                rm_music_theme = "_Overworld_DeathMountain";
            }
            else if (string_pos("MAZE ISLAND", _AREA_NAME))
            {
                rm_music_theme = "_Overworld_MazeIsland";
            }
            else if (string_pos("VALLEY OF DEATH", _AREA_NAME))
            {
                rm_music_theme = "_Overworld_ValleyOfDeath";
            }
            else if (string_pos("DRAGMIRE", _AREA_NAME))
            {
                rm_music_theme = "_Overworld_Dragmire";
            }
            else if (string_pos("MAKARRHA", _AREA_NAME))
            {
                rm_music_theme = "_Overworld_Makarrha";
            }
            else
            {
                rm_music_theme = "_Overworld_Standard";
            }
        }
    }
}
rm_music_theme = string(rm_music_theme);
var _dl_halloween_music_towns = ds_list_create();
ds_list_add(_dl_halloween_music_towns, "_Rauru", "_Ruto", "_Saria", "_Mido", "_Nabooru", "_Darunia", "_New_Kasuto");
if (g.coming_from == g.coming_from_FILE || g.coming_from == g.coming_from_CONT)
{
    var _dl = ds_list_create();
    ds_list_copy(_dl, global.dl_Halloween_TOWN_MUSIC);
    ds_list_shuffle(_dl);
    var _SIZE = ds_list_size(_dl);
    _i = ds_list_size(_dl_halloween_music_towns) - 1;
    while (_i >= 0)
    {
        ds_map_set(dm, "_Halloween_Music" + ds_list_find_value(_dl_halloween_music_towns, _i), ds_list_find_value(_dl, _i % _SIZE));
        _i--;
    }
    ds_list_destroy(_dl);
    _dl = undefined;
}
var _use_town_halloween_music = 0;
if (_ROOM_A && global.Halloween1_enabled && !is_undefined(g.town_name) && ds_list_find_index(_dl_halloween_music_towns, g.town_name) != -1)
{
    if (rm_music_theme == "_House01" || ds_list_find_index(_dl_halloween_music_towns, rm_music_theme) != -1)
    {
        if (val(ds_map_find_value(g.dm_rm, g.rm_name + "_Town" + "_Outside")) || val(ds_map_find_value(g.dm_rm, g.rm_name + "_Town" + "_House")))
        {
            _use_town_halloween_music = 1;
            rm_music_theme = g.town_name;
        }
    }
}
var _IS_DIFF_THEME = rm_music_theme != rm_music_theme_prev;
can_play_mus_rm_body = 1;
if (string_pos("RANDOM", string_upper(audio_set)))
{
    if (_IS_DIFF_THEME)
    {
        mus_rm_body = get_audio_theme_track_random(rm_music_theme);
    }
}
else
{
    mus_rm_body = get_audio_theme_track(rm_music_theme);
}
if (_use_town_halloween_music)
{
    mus_rm_body = val(ds_map_find_value(dm, "_Halloween_Music" + g.town_name), mus_rm_body);
}
var _IS_DIFF_BODY = mus_rm_body != mus_rm_body_prev;
if (_IS_DIFF_THEME && _IS_DIFF_BODY)
{
    mus_rm_intr = val(ds_map_find_value(dm, audio_get_name(mus_rm_body) + "_Intro"));
}
else
{
    mus_rm_intr = 0;
    if (!is_undefined(ds_map_find_value(dm, rm_music_theme + "_Intro_CanPlay")))
    {
        ds_map_set(dm, rm_music_theme + "_Intro_CanPlay", 0);
    }
}
if (_IS_DIFF_BODY)
{
    if (g.ChangeRoom_timer > 0)
    {
        can_play_mus_rm_body = 0;
    }
    ds_map_clear(dm_music_inst);
    audio_group_stop_all(1);
    mus_rm_inst = aud_play_sound(0);
    mus_rm_pos_prev = 0;
    mus_rm_pos_curr = 0;
    mus_rm_body_last_pos = 0;
}
else
{
}
audio_stop_sound(snd_Default_Title_Intro_no_volume);
audio_stop_sound(snd_Default_Title_no_volume);
timing_sound_inst = 0;
timing_sound_position_prev = 0;
timing_sound_position_curr = 0;
if (_ROOM_B)
{
    if (room == rmB_Title)
    {
        ds_map_set(dm, "_Title_Intro_CanPlay", 1);
    }
    if (room == rmB_FileSelect)
    {
        ds_map_set(dm, "_FileSelect_Intro_CanPlay", 1);
    }
    if (room == rmB_ContinueSave)
    {
        ds_map_set(dm, "_ContinueSave_Intro_CanPlay", 1);
    }
    if (room == rmB_FileSelect || room == rmB_ContinueSave)
    {
        ds_map_set(dm, "_Overworld_Standard_Intro_CanPlay", 1);
        ds_map_set(dm, "_Overworld_DeathMountain_Intro_CanPlay", 1);
        ds_map_set(dm, "_Overworld_MazeIsland_Intro_CanPlay", 1);
        ds_map_set(dm, "_Overworld_ValleyOfDeath_Intro_CanPlay", 1);
        ds_map_set(dm, "_Overworld_Dragmire_Intro_CanPlay", 1);
        ds_map_set(dm, "_Overworld_Makarrha_Intro_CanPlay", 1);
    }
}
if (!string_pos("DEATH MOUNTAIN", _AREA_NAME))
{
    ds_map_set(dm, "_Overworld_DeathMountain_Intro_CanPlay", 1);
}
else if (!string_pos("MAZE ISLAND", _AREA_NAME))
{
    ds_map_set(dm, "_Overworld_MazeIsland_Intro_CanPlay", 1);
}
else if (!string_pos("VALLEY OF DEATH", _AREA_NAME))
{
    ds_map_set(dm, "_Overworld_ValleyOfDeath_Intro_CanPlay", 1);
}
else if (!string_pos("DRAGMIRE", _AREA_NAME))
{
    ds_map_set(dm, "_Overworld_Dragmire_Intro_CanPlay", 1);
}
else if (!string_pos("MAKARRHA", _AREA_NAME))
{
    ds_map_set(dm, "_Overworld_Makarrha_Intro_CanPlay", 1);
}
else
{
    ds_map_set(dm, "_Overworld_Standard_Intro_CanPlay", 1);
}
var _ROOM_B1 = _ROOM_B && (room == rmB_Title || room == rmB_FileSelect || room == rmB_ContinueSave);
if (_ROOM_B1 || _ROOM_C || (_ROOM_A && !g.town_num))
{
    ds_map_set(dm, "_Rauru_Intro_CanPlay", 1);
    ds_map_set(dm, "_Ruto_Intro_CanPlay", 1);
    ds_map_set(dm, "_Saria_Intro_CanPlay", 1);
    ds_map_set(dm, "_Mido_Intro_CanPlay", 1);
    ds_map_set(dm, "_Nabooru_Intro_CanPlay", 1);
    ds_map_set(dm, "_Darunia_Intro_CanPlay", 1);
    ds_map_set(dm, "_New_Kasuto_Intro_CanPlay", 1);
    ds_map_set(dm, "_Old_Kasuto_Intro_CanPlay", 1);
    ds_map_set(dm, "_Bulblin_Intro_CanPlay", 1);
}
if (_ROOM_B1 || _ROOM_C || (_ROOM_A && !g.dungeon_num))
{
    ds_map_set(dm, "_Dungeon01_Intro_CanPlay", 1);
    ds_map_set(dm, "_Dungeon02_Intro_CanPlay", 1);
    ds_map_set(dm, "_Dungeon03_Intro_CanPlay", 1);
    ds_map_set(dm, "_Dungeon04_Intro_CanPlay", 1);
    ds_map_set(dm, "_Dungeon05_Intro_CanPlay", 1);
    ds_map_set(dm, "_Dungeon06_Intro_CanPlay", 1);
    ds_map_set(dm, "_Dungeon07_Intro_CanPlay", 1);
    ds_map_set(dm, "_Dungeon08_Intro_CanPlay", 1);
}
var _theme = "_Boss01";
if (rm_music_theme != _theme && !is_undefined(ds_map_find_value(dm, _theme + "_Intro_CanPlay")))
{
    ds_map_set(dm, _theme + "_Intro_CanPlay", 1);
}
_theme = "_Ganon1";
if (rm_music_theme != _theme && !is_undefined(ds_map_find_value(dm, _theme + "_Intro_CanPlay")))
{
    ds_map_set(dm, _theme + "_Intro_CanPlay", 1);
}
_theme = "_Ganon2";
if (rm_music_theme != _theme && !is_undefined(ds_map_find_value(dm, _theme + "_Intro_CanPlay")))
{
    ds_map_set(dm, _theme + "_Intro_CanPlay", 1);
}
_theme = "_Ganon3";
if (rm_music_theme != _theme && !is_undefined(ds_map_find_value(dm, _theme + "_Intro_CanPlay")))
{
    ds_map_set(dm, _theme + "_Intro_CanPlay", 1);
}
_theme = "_ThunderBird";
if (rm_music_theme != _theme && !is_undefined(ds_map_find_value(dm, _theme + "_Intro_CanPlay")))
{
    ds_map_set(dm, _theme + "_Intro_CanPlay", 1);
}
_theme = "_ShadowBoss01";
if (rm_music_theme != _theme && !is_undefined(ds_map_find_value(dm, _theme + "_Intro_CanPlay")))
{
    ds_map_set(dm, _theme + "_Intro_CanPlay", 1);
}
_theme = "_ShadowBoss02";
if (rm_music_theme != _theme && !is_undefined(ds_map_find_value(dm, _theme + "_Intro_CanPlay")))
{
    ds_map_set(dm, _theme + "_Intro_CanPlay", 1);
}
_theme = "_Battle01";
if (rm_music_theme != _theme && !is_undefined(ds_map_find_value(dm, _theme + "_Intro_CanPlay")))
{
    ds_map_set(dm, _theme + "_Intro_CanPlay", 1);
}
_theme = "_Battle02";
if (rm_music_theme != _theme && !is_undefined(ds_map_find_value(dm, _theme + "_Intro_CanPlay")))
{
    ds_map_set(dm, _theme + "_Intro_CanPlay", 1);
}
_theme = "_House01";
if (rm_music_theme != _theme && !is_undefined(ds_map_find_value(dm, _theme + "_Intro_CanPlay")))
{
    ds_map_set(dm, _theme + "_Intro_CanPlay", 1);
}
_theme = "_Basement01";
if (rm_music_theme != _theme && !is_undefined(ds_map_find_value(dm, _theme + "_Intro_CanPlay")))
{
    ds_map_set(dm, _theme + "_Intro_CanPlay", 1);
}
_theme = "_Credits";
if (rm_music_theme != _theme && !is_undefined(ds_map_find_value(dm, _theme + "_Intro_CanPlay")))
{
    ds_map_set(dm, _theme + "_Intro_CanPlay", 1);
}
ds_list_destroy(_dl_halloween_music_towns);
_dl_halloween_music_towns = undefined;
