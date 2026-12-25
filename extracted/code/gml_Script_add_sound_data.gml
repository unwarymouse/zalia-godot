var _arg = 0;
var _SOUND = argument[_arg++];
var _VOLUME = 1;
if (argument_count > _arg)
{
    _VOLUME = clamp(argument[_arg++], 0, 1);
}
var _THEME = 0;
if (argument_count > _arg)
{
    _THEME = argument[_arg++];
}
var _SET = "_Default";
if (argument_count > _arg)
{
    _SET = argument[_arg++];
}
var _INTRO = 0;
if (argument_count > _arg)
{
    _INTRO = argument[_arg++];
    if (1 && audio_get_name(_INTRO) == audio_get_name(snd_0))
    {
        show_debug_message("");
        show_debug_message("WARNING. add_sound_data(). snd_0 was passed as the intro for " + audio_get_name(_SOUND));
        show_debug_message("");
    }
}
var _LOOP = -1;
if (argument_count > _arg)
{
    _LOOP = argument[_arg++];
}
with (Audio)
{
    var _SOUND_NAME = audio_get_name(_SOUND);
    var _INTRO_NAME = 0;
    if (_INTRO)
    {
        _INTRO_NAME = audio_get_name(_INTRO);
    }
    var _AUDIO_GROUP = "_AudioGroup_" + string_copy(_SOUND_NAME, 1, 3);
    _AUDIO_GROUP = val(ds_map_find_value(dm, _AUDIO_GROUP), 2);
    ds_map_set(dm, _SOUND_NAME + "_AudioGroup", _AUDIO_GROUP);
    ds_map_set(dm, _SOUND_NAME + "_Volume", val(ds_map_find_value(dm, _SOUND_NAME + "_Volume"), _VOLUME));
    if (is_string(_THEME))
    {
        var _SoundObject_DK = _THEME + _SET;
        if (is_undefined(ds_map_find_value(dm, _SoundObject_DK)))
        {
            ds_map_set(dm, _SoundObject_DK, _SOUND);
        }
        if (_LOOP != -1)
        {
            ds_map_set(dm, _SoundObject_DK + "_Loop", _LOOP);
        }
        if (is_undefined(ds_map_find_value(dm, _SoundObject_DK + "_Body")))
        {
            ds_map_set(dm, _SoundObject_DK + "_Body", _SOUND);
        }
        if (_INTRO)
        {
            if (is_undefined(ds_map_find_value(dm, _SoundObject_DK + "_Intro")))
            {
                ds_map_set(dm, _SoundObject_DK + "_Intro", _INTRO);
            }
        }
        if (_INTRO)
        {
            ds_map_set(dm, _INTRO_NAME + "_AudioGroup", _AUDIO_GROUP);
            ds_map_set(dm, _INTRO_NAME + "_Volume", _VOLUME);
            ds_map_set(dm, _THEME + "_Intro_CanPlay", 1);
            ds_map_set(dm, _SOUND_NAME + "_Intro_CanPlay", 1);
            ds_map_set(dm, _SOUND_NAME + "_Intro", _INTRO);
            ds_map_set(dm, _INTRO_NAME + "_Body", _SOUND);
            ds_map_set(dm, _INTRO_NAME + "_Is" + "_Intro", 1);
        }
        var _dk_GROUP = undefined;
        if (_AUDIO_GROUP == 2 || _AUDIO_GROUP == 1)
        {
            if (_AUDIO_GROUP == 2)
            {
                _dk_GROUP = "_Sound";
            }
            else
            {
                _dk_GROUP = "_Music";
            }
        }
        var _dk = "_Theme_Count";
        if (is_undefined(ds_map_find_value(dm, _THEME + "_Num")))
        {
            ds_map_set(dm, _dk, val(ds_map_find_value(dm, _dk)) + 1);
            _num = ds_map_find_value(dm, _dk);
            ds_map_set(dm, "_Theme" + hex_str(_num), _THEME);
            ds_map_set(dm, _THEME + "_Num", _num);
        }
        if (!is_undefined(_dk_GROUP))
        {
            if (is_undefined(ds_map_find_value(dm, _THEME + _dk_GROUP + "_Num")))
            {
                ds_map_set(dm, _dk + _dk_GROUP, val(ds_map_find_value(dm, _dk + _dk_GROUP)) + 1);
                _num = ds_map_find_value(dm, _dk + _dk_GROUP);
                ds_map_set(dm, "_Theme" + _dk_GROUP + hex_str(_num), _THEME);
                ds_map_set(dm, _THEME + _dk_GROUP + "_Num", _num);
            }
        }
        _dk = _THEME + "_Track";
        ds_map_set(dm, _dk + "_Count", val(ds_map_find_value(dm, _dk + "_Count")) + 1);
        var _num = ds_map_find_value(dm, _dk + "_Count");
        ds_map_set(dm, _dk + hex_str(_num), _SOUND);
        ds_map_set(dm, _dk + hex_str(_num) + "_Set", _SET);
        ds_map_set(dm, _dk + hex_str(_num) + "_Body", _SOUND);
        if (_INTRO)
        {
            ds_map_set(dm, _dk + hex_str(_num) + "_Intro", _INTRO);
        }
        if (!is_undefined(_dk_GROUP))
        {
            ds_map_set(dm, _dk + "_Count" + _dk_GROUP, val(ds_map_find_value(dm, _dk + "_Count" + _dk_GROUP)) + 1);
            _num = ds_map_find_value(dm, _dk + "_Count" + _dk_GROUP);
            ds_map_set(dm, _dk + _dk_GROUP + hex_str(_num), _SOUND);
            ds_map_set(dm, _dk + _dk_GROUP + hex_str(_num) + "_Set", _SET);
            ds_map_set(dm, _dk + _dk_GROUP + hex_str(_num) + "_Body", _SOUND);
            if (_INTRO)
            {
                ds_map_set(dm, _dk + _dk_GROUP + hex_str(_num) + "_Intro", _INTRO);
            }
        }
        _dk = _THEME + "_Unique" + "_Track";
        if (is_undefined(ds_map_find_value(dm, _dk + "_Num" + _SOUND_NAME)))
        {
            ds_map_set(dm, _dk + "_Count", val(ds_map_find_value(dm, _dk + "_Count")) + 1);
            _num = ds_map_find_value(dm, _dk + "_Count");
            ds_map_set(dm, _dk + "_Num" + _SOUND_NAME, _num);
            ds_map_set(dm, _dk + hex_str(_num), _SOUND);
            ds_map_set(dm, _dk + hex_str(_num) + "_Set", _SET);
            ds_map_set(dm, _dk + hex_str(_num) + "_Body", _SOUND);
            if (_INTRO)
            {
                ds_map_set(dm, _dk + hex_str(_num) + "_Intro", _INTRO);
            }
            if (!is_undefined(_dk_GROUP))
            {
                ds_map_set(dm, _dk + "_Count" + _dk_GROUP, val(ds_map_find_value(dm, _dk + "_Count" + _dk_GROUP)) + 1);
                _num = ds_map_find_value(dm, _dk + "_Count" + _dk_GROUP);
                ds_map_set(dm, _dk + "_Num" + _SOUND_NAME + _dk_GROUP, _num);
                ds_map_set(dm, _dk + _dk_GROUP + hex_str(_num), _SOUND);
                ds_map_set(dm, _dk + _dk_GROUP + hex_str(_num) + "_Set", _SET);
                ds_map_set(dm, _dk + _dk_GROUP + hex_str(_num) + "_Body", _SOUND);
                if (_INTRO)
                {
                    ds_map_set(dm, _dk + _dk_GROUP + hex_str(_num) + "_Intro", _INTRO);
                }
            }
        }
    }
    return _SOUND;
}
