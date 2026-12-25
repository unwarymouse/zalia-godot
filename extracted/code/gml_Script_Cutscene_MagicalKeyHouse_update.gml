if (spell_last_used() != 64 && g.cutscene != g.CUTSCENE_BUILD_HOUSE1)
{
    exit;
}
var _cutscene_COPY = g.cutscene;
cutscene_build_house_1(-1, 4, CLM, ROW, depth);
if (!_cutscene_COPY && g.cutscene)
{
    aud_play_sound(get_audio_theme_track("_MagicalKeyHouse"));
}
if (_cutscene_COPY && !g.cutscene)
{
    with (Exit)
    {
        if (exitName == val(ds_map_find_value(g.dm_rm, "_MagicalKeyHouse_ExitName")))
        {
            open = 1;
            break;
        }
    }
}
if (g.cutscene)
{
    g.pc_lock = 16777215;
}
