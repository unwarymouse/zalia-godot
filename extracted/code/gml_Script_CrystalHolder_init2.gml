GO_depth_init(-15);
GO_init_palidx(global.PI_MOB_ORG);
DUNGEON_NUM = val(ds_map_find_value(f.dm_rando, g.rm_name + "_Dungeon" + "_Num"), g.dungeon_num);
facing_dir = 1;
can_draw_self = 0;
canDrawCrystal = 0;
Flash_DUR = 98;
Flash_timer = 0;
dl_COLOR_ID = ds_list_create();
ds_list_add(dl_COLOR_ID, color_str(p.C_VLT3));
ds_list_add(dl_COLOR_ID, color_str(p.C_WHT1));
ds_list_add(dl_COLOR_ID, color_str(p.C_GRN2));
ds_list_add(dl_COLOR_ID, color_str(p.C_RED3));
midtone_PALDATA_POS = p.PAL_POS_BGR2 + (global.PAL_CHAR_PER_COLOR * (string_pos("R", global.PAL_BASE_COLOR_ORDER) - 1));
midtone_colorID_DEF = string_copy(p.pal_rm_def, midtone_PALDATA_POS, global.PAL_CHAR_PER_COLOR);
midtone_colorID_cur = midtone_colorID_DEF;
GROUND_Y = (((spawn_yt >> 8) + 1) << 8) - 24;
GROUND_Y = get_ground_y(x, GROUND_Y, -1, GROUND_Y);
spawn_yt = GROUND_Y - 78;
set_xlyt(id, spawn_xl, spawn_yt);
if (crystal_is_placed(DUNGEON_NUM))
{
    counter = 0;
}
else
{
    counter = 1;
}
Fanfare_THEME = "_PlaceCrystal";
Fanfare_MUSIC = get_audio_theme_track(Fanfare_THEME);
fanfare_failsafe_timer = round(audio_sound_length(Fanfare_MUSIC) * 60);
fanfare_failsafe_timer += 8;
