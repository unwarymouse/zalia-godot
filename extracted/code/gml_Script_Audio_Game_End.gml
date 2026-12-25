var _exists = 0;
_exists = variable_instance_exists(id, "dl_snd_fire");
if (_exists)
{
    _exists = !is_undefined(dl_snd_fire);
}
if (_exists)
{
    _exists = ds_exists(dl_snd_fire, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_snd_fire);
}
if (_exists)
{
    dl_snd_fire = undefined;
}
_exists = variable_instance_exists(id, "dl_AUDIO_SETS");
if (_exists)
{
    _exists = !is_undefined(dl_AUDIO_SETS);
}
if (_exists)
{
    _exists = ds_exists(dl_AUDIO_SETS, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(dl_AUDIO_SETS);
}
if (_exists)
{
    dl_AUDIO_SETS = undefined;
}
_exists = variable_instance_exists(id, "global.dl_Halloween_TOWN_MUSIC");
if (_exists)
{
    _exists = !is_undefined(global.dl_Halloween_TOWN_MUSIC);
}
if (_exists)
{
    _exists = ds_exists(global.dl_Halloween_TOWN_MUSIC, ds_type_list);
}
if (_exists)
{
    ds_list_destroy(global.dl_Halloween_TOWN_MUSIC);
}
if (_exists)
{
    global.dl_Halloween_TOWN_MUSIC = undefined;
}
_exists = variable_instance_exists(id, "dm");
if (_exists)
{
    _exists = !is_undefined(dm);
}
if (_exists)
{
    _exists = ds_exists(dm, ds_type_map);
}
if (_exists)
{
    ds_map_destroy(dm);
}
if (_exists)
{
    dm = undefined;
}
_exists = variable_instance_exists(id, "dm_music_inst");
if (_exists)
{
    _exists = !is_undefined(dm_music_inst);
}
if (_exists)
{
    _exists = ds_exists(dm_music_inst, ds_type_map);
}
if (_exists)
{
    ds_map_destroy(dm_music_inst);
}
if (_exists)
{
    dm_music_inst = undefined;
}
_exists = variable_instance_exists(id, "dm_random_custom");
if (_exists)
{
    _exists = !is_undefined(dm_random_custom);
}
if (_exists)
{
    _exists = ds_exists(dm_random_custom, ds_type_map);
}
if (_exists)
{
    ds_map_destroy(dm_random_custom);
}
if (_exists)
{
    dm_random_custom = undefined;
}
