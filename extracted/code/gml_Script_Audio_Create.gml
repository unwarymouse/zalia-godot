var _START_TIME = current_time;
repeat (1)
{
    show_debug_message("");
}
show_debug_message("Audio_Create() START");
var _VOL_NIKO = 0.58;
var _VOL_CHIM = 0.58;
var _VOL_STCR = 0.39;
var _VOL_STCR2 = 0.34;
var _VOL_STCR3 = 0.56;
var _VOL_STCR4 = 0.24;
var _VOL_STCR5 = 0.36;
var _VOL_WYNG1 = 0.42;
var _VOL_WYNG2 = min(_VOL_WYNG1 + 0.15, 1);
testing_num = 0;
depth = -281;
dm = ds_map_create();
ds_map_set(dm, "_AudioGroup_snd", 2);
ds_map_set(dm, "_AudioGroup_mus", 1);
var _dk1 = "_Audio_Set_Creator_Name";
var _set_ZELDA1 = "_Zelda1";
var _set_ZELDA2_FDS = "_Zelda2_FDS";
dl_AUDIO_SETS = ds_list_create();
var _dk = "_Default";
ds_list_add(dl_AUDIO_SETS, _dk);
ds_map_set(dm, _dk1 + _dk, "ZELDA II (NES)");
var _val = asset_get_index("mus_ZeldaII_FDS_Title");
if (_val != -1)
{
    _dk = _set_ZELDA2_FDS;
    ds_list_add(dl_AUDIO_SETS, _dk);
    ds_map_set(dm, _dk1 + _dk, "ZELDA II (FDS)");
}
_val = asset_get_index("mus_NikoTengoku_Title_Body");
if (_val != -1)
{
    _dk = "_Nikos8BitStereo";
    ds_list_add(dl_AUDIO_SETS, _dk);
    ds_map_set(dm, _dk1 + _dk, "NIKOS 8BIT STEREO (Z2 8BS STYLE)");
}
_dk = _set_ZELDA1;
ds_list_add(dl_AUDIO_SETS, _dk);
ds_map_set(dm, _dk1 + _dk, "THE LEGEND OF ZELDA 1");
var _val1 = "ISABELLE CHIMING (VRC6 OST)";
_val = asset_get_index("mus_IsabelleChiming_Title");
if (_val != -1)
{
    _dk = "_IsabelleChiming";
    ds_list_add(dl_AUDIO_SETS, _dk);
    ds_map_set(dm, _dk1 + _dk, _val1);
    ds_map_set(dm, "_SceneMusicThemeException01" + _dk, 1);
    ds_map_set(dm, "_SceneMusicThemeException02" + _dk, 1);
}
_val = asset_get_index("mus_IsabelleChiming_BattleJPN_Body");
if (_val != -1)
{
    _dk = "_IsabelleChiming2";
    ds_map_set(dm, _dk1 + _dk, _val1);
    ds_map_set(dm, "_SceneMusicThemeException01" + _dk, 1);
    ds_map_set(dm, "_SceneMusicThemeException02" + _dk, 1);
}
_val = asset_get_index("mus_SteelCrescent_Title_Body");
if (_val != -1)
{
    _dk = "_SteelCrescent";
    ds_list_add(dl_AUDIO_SETS, _dk);
    ds_map_set(dm, _dk1 + _dk, "Nomaph");
    ds_map_set(dm, "_SceneMusicThemeException01" + _dk, 1);
    ds_map_set(dm, "_SceneMusicThemeException02" + _dk, 1);
}
_val = asset_get_index("mus_SteelCrescent2_Title_Body");
if (_val != -1)
{
    _dk = "_SteelCrescent2";
    ds_list_add(dl_AUDIO_SETS, _dk);
    ds_map_set(dm, _dk1 + _dk, "Nomaph - ALT");
    ds_map_set(dm, "_SceneMusicThemeException01" + _dk, 1);
    ds_map_set(dm, "_SceneMusicThemeException02" + _dk, 1);
}
_val = asset_get_index("mus_SteelCrescent3_Title_Body");
if (_val != -1)
{
    _dk = "_SteelCrescent3";
    ds_list_add(dl_AUDIO_SETS, _dk);
    ds_map_set(dm, _dk1 + _dk, "Nomaph - NES PLUS");
    ds_map_set(dm, "_SceneMusicThemeException01" + _dk, 1);
    ds_map_set(dm, "_SceneMusicThemeException02" + _dk, 1);
}
_val = asset_get_index("mus_SteelCrescent4_LevelUp");
if (_val != -1)
{
    _dk = "_SteelCrescent4";
    ds_list_add(dl_AUDIO_SETS, _dk);
    ds_map_set(dm, _dk1 + _dk, "Nomaph - SKUG");
    ds_map_set(dm, "_SceneMusicThemeException01" + _dk, 1);
    ds_map_set(dm, "_SceneMusicThemeException02" + _dk, 1);
}
_val = asset_get_index("mus_SteelCrescent5_Title_Body");
if (_val != -1)
{
    _dk = "_SteelCrescent5";
    ds_list_add(dl_AUDIO_SETS, _dk);
    ds_map_set(dm, _dk1 + _dk, "Nomaph - SYNTH");
    ds_map_set(dm, "_SceneMusicThemeException01" + _dk, 1);
    ds_map_set(dm, "_SceneMusicThemeException02" + _dk, 1);
}
_val = asset_get_index("mus_Wyng1_Title01");
if (_val != -1)
{
    _dk = "_Wyng";
    ds_list_add(dl_AUDIO_SETS, _dk);
    ds_map_set(dm, _dk1 + _dk, "WYNG - ORCHESTRAL SOUNDTRACK");
    ds_map_set(dm, "_SceneMusicThemeException01" + _dk, 1);
    ds_map_set(dm, "_SceneMusicThemeException02" + _dk, 1);
}
_dk = "_Castlevania2";
ds_map_set(dm, _dk1 + _dk, "CASTLEVANIA 2");
ds_map_set(dm, "_SceneMusicThemeException01" + _dk, 1);
ds_map_set(dm, "_SceneMusicThemeException02" + _dk, 1);
AudioSets_COUNT = ds_list_size(dl_AUDIO_SETS);
dl_random_custom = ds_list_create();
ds_list_copy(dl_random_custom, dl_AUDIO_SETS);
_dk = "_Random1";
ds_list_add(dl_AUDIO_SETS, _dk);
ds_map_set(dm, _dk1 + _dk, "RANDOM");
_dk = "_RandomCustom";
ds_list_add(dl_AUDIO_SETS, _dk);
ds_map_set(dm, _dk1 + _dk, "RANDOM-CUSTOM");
audio_set = "_Default";
Volume_DEFAULT = 5;
snd_vol = Volume_DEFAULT;
audio_group_set_gain(2, snd_vol / 10, 0);
mus_vol = Volume_DEFAULT;
audio_group_set_gain(1, mus_vol / 10, 0);
audio_group_load(2);
audio_group_load(1);
SND_NONE = 0;
var _theme = "_GannonLaugh";
ds_map_set(dm, _theme + "_Description", "GAME OVER LAUGH");
add_sound_data(38, 1, _theme, "_Default");
_val = asset_get_index("snd_NikoTengoku_GanonLaugh");
if (_val != -1)
{
    add_sound_data(128, 1, _theme, "_Nikos8BitStereo");
}
_theme = "_PC_Damage";
ds_map_set(dm, _theme + "_Description", "PLAYER DAMAGE");
add_sound_data(39, 1, _theme, "_Default");
_val = asset_get_index("snd_ZeldaII_FDS_PCDamage");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("snd_NikoTengoku_PCGrunt");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_theme = "_Stab";
ds_map_set(dm, _theme + "_Description", "STAB");
add_sound_data(44, 1, _theme, "_Default");
_val = asset_get_index("snd_NikoTengoku_PCSwordStab");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
add_sound_data(146, 1, _theme, _set_ZELDA1);
_theme = "_Sword_Beam";
ds_map_set(dm, _theme + "_Description", "SWORD BEAM");
add_sound_data(59, 0.6, _theme, "_Default");
add_sound_data(149, 1, _theme, _set_ZELDA1);
_theme = "_StrikeEnemy";
ds_map_set(dm, _theme + "_Description", "ENEMY DAMAGE");
add_sound_data(42, 1, _theme, "_Default");
_theme = "_HitShield";
ds_map_set(dm, _theme + "_Description", "SHIELD DING");
add_sound_data(56, 1, _theme, "_Default");
_theme = "_Boomerang";
ds_map_set(dm, _theme + "_Description", "BOOMERANG");
add_sound_data(45, 1, _theme, "_Default");
_theme = "_StrikeSolid";
ds_map_set(dm, _theme + "_Description", "STRIKE SOLID");
add_sound_data(41, 0.6, _theme, "_Default");
_theme = "_PC_Death";
ds_map_set(dm, _theme + "_Description", "PLAYER DEATH");
add_sound_data(58, 1, _theme, "_Default");
_val = asset_get_index("snd_ZeldaII_FDS_PCDeath");
if (_val != -1)
{
    add_sound_data(_val, 0.8, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("snd_NikoTengoku_PCDeath");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("snd_Wyng1_PlayerDeath");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
add_sound_data(190, 1, _theme, "_Castlevania2");
_theme = "_EnemyDeath";
ds_map_set(dm, _theme + "_Description", "ENEMY DEATH");
add_sound_data(43, 1, _theme, "_Default");
_theme = "_Boss_Explode";
ds_map_set(dm, _theme + "_Description", "BOSS EXPLODE");
add_sound_data(68, 1, _theme, "_Default");
_val = asset_get_index("snd_ZeldaII_FDS_BossExplode");
if (_val != -1)
{
    add_sound_data(_val, 0.8, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("snd_NikoTengoku_BossExplode");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, "_Nikos8BitStereo");
}
_theme = "_WalkWater01";
ds_map_set(dm, _theme + "_Description", "WALK IN WATER 1");
add_sound_data(50, 1, _theme, "_Default");
_theme = "_WalkWater02";
ds_map_set(dm, _theme + "_Description", "WALK IN WATER 2");
add_sound_data(51, 1, _theme, "_Default");
_theme = "_BlockBreak";
ds_map_set(dm, _theme + "_Description", "TILE BREAK");
add_sound_data(52, 1, _theme, "_Default");
_theme = "_BridgeCrumble";
ds_map_set(dm, _theme + "_Description", "TILE CRUMBLE");
add_sound_data(53, 1, _theme, "_Default");
_theme = "_ItemDrop";
ds_map_set(dm, _theme + "_Description", "ITEM DROP");
add_sound_data(57, 1, _theme, "_Default");
_val = asset_get_index("snd_NikoTengoku_ItemDrop");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("snd_Wyng1_ItemDrop");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_ElevatorMove";
ds_map_set(dm, _theme + "_Description", "ELEVATOR");
add_sound_data(40, 1, _theme, "_Default");
_theme = "_RaiseBarrier";
ds_map_set(dm, _theme + "_Description", "BARRIER RAISING");
add_sound_data(66, 1, _theme, "_Default");
_theme = "_Open_LockedDoor";
ds_map_set(dm, _theme + "_Description", "LOCKED DOOR OPENING");
add_sound_data(69, 1, _theme, "_Default");
_val = asset_get_index("snd_ZeldaII_FDS_OpenLockedDoor");
if (_val != -1)
{
    add_sound_data(_val, 0.8, _theme, _set_ZELDA2_FDS);
}
_theme = "_Cast_Spell";
ds_map_set(dm, _theme + "_Description", "CAST SPELL");
add_sound_data(55, 1, _theme, "_Default");
_val = asset_get_index("snd_ZeldaII_FDS_CastSpell");
if (_val != -1)
{
    add_sound_data(_val, 0.8, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("snd_NikoTengoku_CastSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("snd_Wyng1_CastSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Flute";
ds_map_set(dm, _theme + "_Description", "FLUTE");
add_sound_data(75, 1, _theme, "_Default");
add_sound_data(160, 1, _theme, _set_ZELDA1);
_val = asset_get_index("snd_ZeldaII_FDS_Flute");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("snd_NikoTengoku_Flute");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("snd_SteelCrescent_Flute");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("snd_SteelCrescent2_Flute");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("snd_Wyng1_Flute1");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Warp_Flute";
ds_map_set(dm, _theme + "_Description", "WARP FLUTE");
add_sound_data(67, 1, _theme, "_Default");
add_sound_data(159, 1, _theme, _set_ZELDA1);
_val = asset_get_index("snd_NikoTengoku_MagicalKeyHouse");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("snd_SteelCrescent2_WarpFlute");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent");
}
_val = asset_get_index("snd_SteelCrescent2_WarpFlute");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("snd_Wyng1_Flute2");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_LowHPBeep";
ds_map_set(dm, _theme + "_Description", "LOW HP BEEP");
add_sound_data(70, 1, _theme, "_Default");
_val = asset_get_index("snd_NikoTengoku_LowHPBeep");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("snd_Wyng1_LowHPBeep");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_OpenGUI";
ds_map_set(dm, _theme + "_Description", "OPEN MENU");
add_sound_data(54, 1, _theme, "_Default");
_val = asset_get_index("snd_NikoTengoku_OpenMenu");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("snd_Wyng1_OpenMenu");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_CursorSpellMenu";
ds_map_set(dm, _theme + "_Description", "SPELL MENU CURSOR");
add_sound_data(61, 1, _theme, "_Default");
_theme = "_CursorFileSelect";
ds_map_set(dm, _theme + "_Description", "FILE SELECT CURSOR");
add_sound_data(62, 1, _theme, "_Default");
_val = asset_get_index("snd_NikoTengoku_CursorFileSelect");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_theme = "_CursorRegisterName";
ds_map_set(dm, _theme + "_Description", "REGISTER NAME CURSOR");
add_sound_data(63, 1, _theme, "_Default");
_val = asset_get_index("snd_NikoTengoku_CursorNameEntry");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_theme = "_TypeChar";
ds_map_set(dm, _theme + "_Description", "TYPE CHARACTER");
add_sound_data(60, 1, _theme, "_Default");
_theme = "_ChooseChar";
ds_map_set(dm, _theme + "_Description", "CHOOSE CHARACTER");
add_sound_data(64, 1, _theme, "_Default");
_val = asset_get_index("snd_NikoTengoku_InputLetter");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("snd_Wyng1_MenuSelect1");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_EliminateFile";
ds_map_set(dm, _theme + "_Description", "ELIMINATE FILE");
add_sound_data(65, 1, _theme, "_Default");
_val = asset_get_index("snd_NikoTengoku_EliminateFile");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_theme = "_FallScene_Sound";
ds_map_set(dm, _theme + "_Description", "FALL SCENE");
add_sound_data(71, 1, _theme, "_Default");
_val = asset_get_index("snd_NikoTengoku_FallScene");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("snd_Wyng1_FallScene");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Encounter_Enter";
ds_map_set(dm, "_SceneMusicThemeException02" + _theme, 1);
ds_map_set(dm, _theme + "_Description", "ENTER ENCOUNTER");
add_sound_data(72, 1, _theme, "_Default");
_val = asset_get_index("snd_ZeldaII_FDS_EncounterEnter");
if (_val != -1)
{
    add_sound_data(_val, 0.8, _theme, _set_ZELDA2_FDS);
}
_theme = "_Encounter_Leave";
ds_map_set(dm, "_SceneMusicThemeException02" + _theme, 1);
ds_map_set(dm, _theme + "_Description", "LEAVE ENCOUNTER");
add_sound_data(73, 1, _theme, "_Default");
_theme = "_Fairy_Greeting";
ds_map_set(dm, _theme + "_Description", "FAIRY GREETING");
add_sound_data(74, 1, _theme, "_Default");
_val = asset_get_index("snd_ZeldaII_FDS_FairyGreeting");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("snd_NikoTengoku_FairyGreeting");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("snd_Wyng1_FairyGreeting");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_MagicalKeyHouse";
ds_map_set(dm, _theme + "_Description", "REVEAL SECRET HOUSE");
add_sound_data(67, 1, _theme, "_Default");
add_sound_data(159, 1, _theme, _set_ZELDA1);
_val = asset_get_index("snd_NikoTengoku_MagicalKeyHouse");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_theme = "_Jingle01";
_theme = "_XPTick";
ds_map_set(dm, _theme + "_Description", "XP TICK");
add_sound_data(61, 1, _theme, "_Default");
_theme = "_FairyFly";
ds_map_set(dm, _theme + "_Description", "FAIRY FLYING");
add_sound_data(57, 1, _theme, "_Default");
_val = asset_get_index("snd_NikoTengoku_ItemDrop");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_theme = "_ZeldaTalk";
ds_map_set(dm, _theme + "_Description", "ZELDA TALKING");
add_sound_data(57, 1, _theme, "_Default");
_val = asset_get_index("snd_NikoTengoku_ItemDrop");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_theme = "_StabItem";
ds_map_set(dm, _theme + "_Description", "STAB ITEM");
add_sound_data(59, 0.6, _theme, "_Default");
_val = asset_get_index("snd_Wyng1_PickUpKey");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_SpikeTrap";
ds_map_set(dm, _theme + "_Description", "SPIKETRAP HIT SOLID");
add_sound_data(60, 1, _theme, "_Default");
_theme = "_Secret";
ds_map_set(dm, _theme + "_Description", "SECRET JINGLE");
add_sound_data(159, 1, _theme, "_Default");
_val = asset_get_index("snd_Wyng1_SecretJingle");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, "_Wyng");
}
SND_BOSS_ROAR = add_sound_data(145);
SND_STEP_1A = add_sound_data(163);
SND_STEPS_1A = add_sound_data(164);
SND_REVL_ITEM = add_sound_data(162);
SND_TYPE_CHR2 = add_sound_data(167);
SND_Z1_DNGN1_TRIANGLE_PART = add_sound_data(174);
SND_FIRE_VER = 1;
switch (SND_FIRE_VER)
{
    case 1:
        _val = 0.8;
        SND_FIRE_1A = add_sound_data(46, _val);
        SND_FIRE_1B = add_sound_data(47, _val);
        SND_FIRE_1C = add_sound_data(48, _val);
        SND_FIRE_1D = add_sound_data(49, _val);
        dl_snd_fire = ds_list_create();
        ds_list_add(dl_snd_fire, SND_FIRE_1A);
        ds_list_add(dl_snd_fire, 0);
        ds_list_add(dl_snd_fire, -1);
        ds_list_add(dl_snd_fire, 0);
        ds_list_add(dl_snd_fire, 7);
        ds_list_add(dl_snd_fire, SND_FIRE_1A);
        ds_list_add(dl_snd_fire, SND_FIRE_1B);
        ds_list_add(dl_snd_fire, SND_FIRE_1C);
        ds_list_add(dl_snd_fire, SND_FIRE_1D);
        break;
    case 2:
        _val = 0.8;
        SND_FIRE_1A = add_sound_data(46, _val);
        SND_FIRE_1B = add_sound_data(47, _val);
        SND_FIRE_1C = add_sound_data(48, _val);
        SND_FIRE_1D = add_sound_data(49, _val);
        dl_snd_fire = ds_list_create();
        ds_list_add(dl_snd_fire, SND_FIRE_1A);
        ds_list_add(dl_snd_fire, 0);
        ds_list_add(dl_snd_fire, 0);
        ds_list_add(dl_snd_fire, 96);
        break;
}
var _prefix = "OVERWORLD: ";
_theme = "_Overworld_Standard";
ds_map_set(dm, _theme + "_Description", _prefix + "NORMAL");
add_sound_data(8, 0.9, _theme, "_Default", 7);
_val = asset_get_index("mus_ZeldaII_FDS_Overworld");
if (_val != -1)
{
    add_sound_data(_val, 0.9, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Overworld_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Overworld_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Overworld_Intro")));
}
add_sound_data(170, 1, _theme, _set_ZELDA1, 169);
_val = asset_get_index("mus_IsabelleChiming_Overworld");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Overworld_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Overworld_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Overworld_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Overworld_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Overworld_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_Overworld_Intro")));
}
_val = asset_get_index("mus_Wyng1_Overworld01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Overworld_DeathMountain";
ds_map_set(dm, _theme + "_Description", _prefix + "DEATH MOUNTAIN");
add_sound_data(8, 0.9, _theme, "_Default", 7);
_val = asset_get_index("mus_ZeldaII_FDS_Overworld");
if (_val != -1)
{
    add_sound_data(_val, 0.9, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Overworld_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Overworld_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Overworld_Intro")));
}
add_sound_data(170, 1, _theme, _set_ZELDA1, 169);
_val = asset_get_index("mus_IsabelleChiming_Overworld_DeathMtn");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Overworld_DeathMtn_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_DeathMountain");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_DeathMountain");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_DeathMountain");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_DeathMountain");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_DeathMountain");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_DeathMountain01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Overworld_MazeIsland";
ds_map_set(dm, _theme + "_Description", _prefix + "MAZE ISLAND");
add_sound_data(8, 0.9, _theme, "_Default", 7);
_val = asset_get_index("mus_ZeldaII_FDS_Overworld");
if (_val != -1)
{
    add_sound_data(_val, 0.9, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Overworld_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Overworld_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Overworld_Intro")));
}
add_sound_data(170, 1, _theme, _set_ZELDA1, 169);
_val = asset_get_index("mus_IsabelleChiming_Overworld_MazeIsl");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Overworld_MazeIsl_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Overworld_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_MazeIsland");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_MazeIsland");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_MazeIsland");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_MazeIsland_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_MazeIsland_Intro")));
}
_val = asset_get_index("mus_Wyng1_MazeIsland_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Overworld_ValleyOfDeath";
ds_map_set(dm, _theme + "_Description", _prefix + "VALLEY OF DEATH");
add_sound_data(8, 0.9, _theme, "_Default", 7);
_val = asset_get_index("mus_ZeldaII_FDS_Overworld");
if (_val != -1)
{
    add_sound_data(_val, 0.9, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Overworld_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Overworld_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Overworld_Intro")));
}
add_sound_data(170, 1, _theme, _set_ZELDA1, 169);
_val = asset_get_index("mus_IsabelleChiming_Overworld_DeathMtn");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Overworld_DeathMtn_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_DeathMountain");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_DeathMountain");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_DeathMountain");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_DeathMountain");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_DeathMountain");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_MazeIsland_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Overworld_Dragmire";
ds_map_set(dm, _theme + "_Description", _prefix + "DRAGMIRE");
add_sound_data(8, 0.9, _theme, "_Default", 7);
_val = asset_get_index("mus_ZeldaII_FDS_Overworld");
if (_val != -1)
{
    add_sound_data(_val, 0.9, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Overworld_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Overworld_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Overworld_Intro")));
}
add_sound_data(170, 1, _theme, _set_ZELDA1, 169);
_val = asset_get_index("mus_IsabelleChiming_Overworld_Dragmire_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming");
}
_val = asset_get_index("mus_SteelCrescent_Dragmire");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_Dragmire");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_Dragmire");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_Dragmire");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_Dragmire");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_MazeIsland_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Overworld_Makarrha";
ds_map_set(dm, _theme + "_Description", _prefix + "MAKARRHA");
add_sound_data(8, 0.9, _theme, "_Default", 7);
_val = asset_get_index("mus_ZeldaII_FDS_Overworld");
if (_val != -1)
{
    add_sound_data(_val, 0.9, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Overworld_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Overworld_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Overworld_Intro")));
}
add_sound_data(170, 1, _theme, _set_ZELDA1, 169);
_val = asset_get_index("mus_IsabelleChiming_Overworld_MazeIsl");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Overworld_MazeIsl_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Makarrha");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_SwordIsland");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_MazeIsland");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_MazeIsland");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_SwordIsland");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_MazeIsland_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_prefix = "TOWN ";
var _town_name = "_Rauru";
_theme = _town_name;
ds_map_set(dm, _theme + "_Description", _prefix + string(val(ds_map_find_value(g.dm_town, "_Town_Num" + _town_name))) + ":" + string_upper(string_replace_all(_town_name, "_", " ")));
add_sound_data(10, 1, _theme, "_Default", 9);
_val = asset_get_index("mus_ZeldaII_FDS_Town");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Town_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Town_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Town");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_Town_Intro")));
}
_val = asset_get_index("mus_Wyng1_Town01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
add_sound_data(193, 1, _theme, "_Castlevania2", 192);
_town_name = "_Ruto";
_theme = _town_name;
ds_map_set(dm, _theme + "_Description", _prefix + string(val(ds_map_find_value(g.dm_town, "_Town_Num" + _town_name))) + ":" + string_upper(string_replace_all(_town_name, "_", " ")));
add_sound_data(10, 1, _theme, "_Default", 9);
_val = asset_get_index("mus_ZeldaII_FDS_Town");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Town_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Town_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Town");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_Town_Intro")));
}
_val = asset_get_index("mus_Wyng1_Town01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
add_sound_data(193, 1, _theme, "_Castlevania2", 192);
_town_name = "_Saria";
_theme = _town_name;
ds_map_set(dm, _theme + "_Description", _prefix + string(val(ds_map_find_value(g.dm_town, "_Town_Num" + _town_name))) + ":" + string_upper(string_replace_all(_town_name, "_", " ")));
add_sound_data(10, 1, _theme, "_Default", 9);
_val = asset_get_index("mus_ZeldaII_FDS_Town");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Town_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Town_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Town");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_Town_Intro")));
}
_val = asset_get_index("mus_Wyng1_Town01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
add_sound_data(193, 1, _theme, "_Castlevania2", 192);
_town_name = "_Mido";
_theme = _town_name;
ds_map_set(dm, _theme + "_Description", _prefix + string(val(ds_map_find_value(g.dm_town, "_Town_Num" + _town_name))) + ":" + string_upper(string_replace_all(_town_name, "_", " ")));
add_sound_data(10, 1, _theme, "_Default", 9);
_val = asset_get_index("mus_ZeldaII_FDS_Town");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Town_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Town_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Town");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_Town_Intro")));
}
_val = asset_get_index("mus_Wyng1_Town01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
add_sound_data(193, 1, _theme, "_Castlevania2", 192);
_town_name = "_Nabooru";
_theme = _town_name;
ds_map_set(dm, _theme + "_Description", _prefix + string(val(ds_map_find_value(g.dm_town, "_Town_Num" + _town_name))) + ":" + string_upper(string_replace_all(_town_name, "_", " ")));
add_sound_data(10, 1, _theme, "_Default", 9);
_val = asset_get_index("mus_ZeldaII_FDS_Town");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Town_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Town_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Town");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_Town_Intro")));
}
_val = asset_get_index("mus_Wyng1_Town01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
add_sound_data(193, 1, _theme, "_Castlevania2", 192);
_town_name = "_Darunia";
_theme = _town_name;
ds_map_set(dm, _theme + "_Description", _prefix + string(val(ds_map_find_value(g.dm_town, "_Town_Num" + _town_name))) + ":" + string_upper(string_replace_all(_town_name, "_", " ")));
add_sound_data(10, 1, _theme, "_Default", 9);
_val = asset_get_index("mus_ZeldaII_FDS_Town");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Town_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Town_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Town");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_Town_Intro")));
}
_val = asset_get_index("mus_Wyng1_Town01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
add_sound_data(193, 1, _theme, "_Castlevania2", 192);
_town_name = "_New_Kasuto";
_theme = _town_name;
ds_map_set(dm, _theme + "_Description", _prefix + string(val(ds_map_find_value(g.dm_town, "_Town_Num" + _town_name))) + ":" + string_upper(string_replace_all(_town_name, "_", " ")));
add_sound_data(10, 1, _theme, "_Default", 9);
_val = asset_get_index("mus_ZeldaII_FDS_Town");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Town_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Town_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Town");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_Town_Intro")));
}
_val = asset_get_index("mus_Wyng1_Town01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
add_sound_data(193, 1, _theme, "_Castlevania2", 192);
_town_name = "_Old_Kasuto";
_theme = _town_name;
ds_map_set(dm, _theme + "_Description", _prefix + string(val(ds_map_find_value(g.dm_town, "_Town_Num" + _town_name))) + ":" + string_upper(string_replace_all(_town_name, "_", " ")));
add_sound_data(11, 1, _theme, "_Default");
_val = asset_get_index("mus_ZeldaII_FDS_Town");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Town_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_House");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("mus_IsabelleChiming_OldKasuto");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_OldKasuto_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_OldKasuto2");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_OldKasuto");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_OldKasuto");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_House");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_House");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_OldKasuto_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
add_sound_data(193, 1, _theme, "_Castlevania2", 192);
_val = asset_get_index("mus_SteelCrescent_OldKasuto");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_Other");
}
_town_name = "_Bulblin";
_theme = _town_name;
ds_map_set(dm, _theme + "_Description", _prefix + string(val(ds_map_find_value(g.dm_town, "_Town_Num" + _town_name))) + ":" + string_upper(string_replace_all(_town_name, "_", " ")));
add_sound_data(10, 1, _theme, "_Default", 9);
_val = asset_get_index("mus_ZeldaII_FDS_Town");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Town_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Town_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Town");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Town_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_Town_Intro")));
}
_val = asset_get_index("mus_Wyng1_Bulblin01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
add_sound_data(193, 1, _theme, "_Castlevania2", 192);
_a = 0;
_prefix = "DUNGEON ";
_theme = "_Dungeon" + hex_str(++_a);
ds_map_set(dm, _theme + "_Description", _prefix + string(_a) + ": PARAPA PALACE");
add_sound_data(17, 1, _theme, "_Default", 16);
_val = asset_get_index("mus_ZeldaII_FDS_Dungeon");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Dungeon_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Dungeon1_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Dungeon1_Intro")));
}
add_sound_data(171, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_Dungeon1");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Dungeon1_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_Dungeon_Intro")));
}
add_sound_data(199, 1, _theme, "_Castlevania2", 198);
_val = asset_get_index("mus_Wyng1_Dungeon01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Dungeon" + hex_str(++_a);
ds_map_set(dm, _theme + "_Description", _prefix + string(_a) + ": MIDORO PALACE");
add_sound_data(17, 1, _theme, "_Default", 16);
_val = asset_get_index("mus_ZeldaII_FDS_Dungeon");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Dungeon_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Dungeon1_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Dungeon1_Intro")));
}
add_sound_data(171, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_Dungeon2");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Dungeon2_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_Dungeon_Intro")));
}
add_sound_data(199, 1, _theme, "_Castlevania2", 198);
_val = asset_get_index("mus_Wyng1_Dungeon01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Dungeon" + hex_str(++_a);
ds_map_set(dm, _theme + "_Description", _prefix + string(_a) + ": ISLAND PALACE");
add_sound_data(17, 1, _theme, "_Default", 16);
_val = asset_get_index("mus_ZeldaII_FDS_Dungeon");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Dungeon_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Dungeon1_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Dungeon1_Intro")));
}
add_sound_data(171, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_Dungeon3");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Dungeon3_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_Dungeon_Intro")));
}
add_sound_data(199, 1, _theme, "_Castlevania2", 198);
_val = asset_get_index("mus_Wyng1_Dungeon01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Dungeon" + hex_str(++_a);
ds_map_set(dm, _theme + "_Description", _prefix + string(_a) + ": MAZE ISLAND PALACE");
add_sound_data(17, 1, _theme, "_Default", 16);
_val = asset_get_index("mus_ZeldaII_FDS_Dungeon");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Dungeon_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Dungeon1_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Dungeon1_Intro")));
}
add_sound_data(171, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_Dungeon4");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Dungeon4_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_DungeonTheme02");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_Dungeon2");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_DungeonTheme02");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
add_sound_data(199, 1, _theme, "_Castlevania2", 198);
_val = asset_get_index("mus_Wyng1_Dungeon01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Dungeon" + hex_str(++_a);
ds_map_set(dm, _theme + "_Description", _prefix + string(_a) + ": PALACE ON THE SEA");
add_sound_data(17, 1, _theme, "_Default", 16);
_val = asset_get_index("mus_ZeldaII_FDS_Dungeon");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Dungeon_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Dungeon1_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Dungeon1_Intro")));
}
add_sound_data(171, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_Dungeon5");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Dungeon5_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_DungeonTheme02");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_Dungeon2");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_DungeonTheme02");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
add_sound_data(199, 1, _theme, "_Castlevania2", 198);
_val = asset_get_index("mus_Wyng1_Dungeon01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Dungeon" + hex_str(++_a);
ds_map_set(dm, _theme + "_Description", _prefix + string(_a) + ": HIDDEN PALACE");
add_sound_data(17, 1, _theme, "_Default", 16);
_val = asset_get_index("mus_ZeldaII_FDS_Dungeon");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Dungeon_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Dungeon1_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Dungeon1_Intro")));
}
add_sound_data(171, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_Dungeon6");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Dungeon6_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_DungeonTheme02");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_Dungeon2");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Dungeon_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_DungeonTheme02");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
add_sound_data(199, 1, _theme, "_Castlevania2", 198);
_val = asset_get_index("mus_Wyng1_Dungeon01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Dungeon" + hex_str(++_a);
ds_map_set(dm, _theme + "_Description", _prefix + string(_a) + ": GREAT PALACE");
add_sound_data(21, 1, _theme, "_Default", 20);
_val = asset_get_index("mus_NikoTengoku_Dungeon2_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Dungeon2_Intro")));
}
add_sound_data(176, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_Dungeon7");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Dungeon7_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_GreatPalace2_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_GreatPalace2_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_GreatPalace_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_GreatPalace_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_GreatPalace_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_GreatPalace_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_GreatPalace_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_GreatPalace_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_GreatPalace_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_GreatPalace_Intro")));
}
add_sound_data(199, 1, _theme, "_Castlevania2", 198);
_val = asset_get_index("mus_Wyng1_GreatPalace01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_val = asset_get_index("mus_SteelCrescent_GreatPalace_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_Other", max(0, asset_get_index("mus_SteelCrescent_GreatPalace_Intro")));
}
_theme = "_Dungeon" + hex_str(++_a);
ds_map_set(dm, _theme + "_Description", _prefix + string(_a) + ": DRAGMIRE TOWER");
add_sound_data(206, 1, _theme, "_Default");
_val = asset_get_index("mus_ZeldaII_FDS_Dungeon");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Dungeon_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Dungeon2_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Dungeon2_Intro")));
}
add_sound_data(176, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_DragmireTower_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_DragmireTower_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_DragmireTower");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_DragmireTower");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_DragmireTower");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_DragmireTower");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_DragmireTower");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
add_sound_data(199, 1, _theme, "_Castlevania2", 198);
_val = asset_get_index("mus_Wyng1_DragmireTower01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Boss01";
ds_map_set(dm, _theme + "_Description", "BOSS: REGULAR");
add_sound_data(24, 1, _theme, "_Default");
_val = asset_get_index("mus_ZeldaII_FDS_Boss");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("mus_NikoTengoku_Boss1");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("mus_IsabelleChiming_Boss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Boss_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Boss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_Boss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_Boss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_Boss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_Boss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_BossBattle01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_ThunderBird";
ds_map_set(dm, _theme + "_Description", "BOSS: THUNDERBIRD");
_val = asset_get_index("mus_IsabelleChiming_ThunderBird");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_ThunderBird_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Thunderbird");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_Thunderbird");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_Thunderbird");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_Thunderbird");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_Thunderbird");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_Thunderbird01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_ShadowBoss01";
ds_map_set(dm, _theme + "_Description", "BOSS: SHADOW LINK (1ST QUEST)");
add_sound_data(205, 1, _theme, "_Default", 204);
_val = asset_get_index("mus_NikoTengoku_Boss2");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("mus_IsabelleChiming_ShadowBoss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_ShadowBoss_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_DarkLink");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_ShadowBoss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_ShadowBoss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_ShadowBoss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_ShadowBoss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_ShadowBoss_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_ShadowBoss02";
ds_map_set(dm, _theme + "_Description", "BOSS: SHADOW LINK (2ND QUEST)");
add_sound_data(205, 1, _theme, "_Default", 204);
_val = asset_get_index("mus_NikoTengoku_Boss2");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("mus_IsabelleChiming_EvilHeart_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_EvilHeart_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_DarkLink");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_ShadowBoss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_ShadowBoss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_ShadowBoss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_ShadowBoss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_ShadowBoss_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Ganon1";
ds_map_set(dm, _theme + "_Description", "BOSS A1");
add_sound_data(24, 1, _theme, "_Default");
_val = asset_get_index("mus_ZeldaII_FDS_Boss");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("mus_NikoTengoku_Boss1");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("mus_IsabelleChiming_Boss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Boss_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Ganon01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_Ganon01_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Ganon01_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Ganon1And2_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Ganon1And2_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Ganon01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_Ganon01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_BossBattle01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Ganon2";
ds_map_set(dm, _theme + "_Description", "BOSS A2");
add_sound_data(25, 1, _theme, "_Default");
_val = asset_get_index("mus_NikoTengoku_Boss2");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("mus_IsabelleChiming_ShadowBoss");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_ShadowBoss_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Ganon01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_Ganon01_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Ganon01_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Ganon1And2_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Ganon1And2_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Ganon01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_Ganon01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_BossBattle01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Ganon3";
ds_map_set(dm, _theme + "_Description", "BOSS A3");
add_sound_data(208, 1, _theme, "_Default", 207);
_val = asset_get_index("mus_IsabelleChiming_Ganon3");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Ganon3_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Ganon_FinalPhase");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_Ganon02");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_GanonPhase03");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_Ganon03");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_Ganon03");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_Ganon01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Title";
ds_map_set(dm, _theme + "_Description", "TITLE");
add_sound_data(6, 1, _theme, "_Default", 5);
_val = asset_get_index("mus_ZeldaII_FDS_Title");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS, max(0, asset_get_index("mus_ZeldaII_FDS_Title_Intro")));
}
_val = asset_get_index("mus_NikoTengoku_Title_Body");
if (_val != -1)
{
    add_sound_data(_val, 0.7, _theme, "_Nikos8BitStereo", max(0, asset_get_index("mus_NikoTengoku_Title_Intro")));
}
add_sound_data(168, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_Title");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Title_Intro_1")));
}
_val = asset_get_index("mus_SteelCrescent_Title_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent", max(0, asset_get_index("mus_SteelCrescent_Title_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Title_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Title_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Title_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent3_Title_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Title_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4", max(0, asset_get_index("mus_SteelCrescent4_Title_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Title_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5", max(0, asset_get_index("mus_SteelCrescent5_Title_Intro")));
}
_val = asset_get_index("mus_Wyng1_Title01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
add_sound_data(191, 1, _theme, "_Castlevania2");
_theme = "_FileSelect";
ds_map_set(dm, _theme + "_Description", "FILE SELECT");
_val = asset_get_index("mus_Broomietunes_FileSelect01");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, "_Default");
}
_val = asset_get_index("mus_IsabelleChiming_FileSelect");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_FileSelect_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_FileSelect2");
if (_val != -1)
{
    add_sound_data(_val, max(_VOL_STCR, 0.8), _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_FileSelect");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_FileSelect");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_FileSelect");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_FileSelect");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_FileSelect_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_val = asset_get_index("mus_Castlevania2_GameStart");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, "_Castlevania2");
}
_val = asset_get_index("mus_SteelCrescent_FileSelect");
if (_val != -1)
{
    add_sound_data(_val, max(_VOL_STCR, 0.8), _theme, "_Other");
}
_theme = "_ContinueSave";
ds_map_set(dm, _theme + "_Description", "CONTINUE/SAVE");
add_sound_data(183, 1, _theme, "_Default");
add_sound_data(183, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_GameOver");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_GameOver_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_ContinueSave");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_ContinueSave");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent2_ContinueSave");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent2_ContinueSave");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent2_ContinueSave");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_ContinueSave_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_House01";
ds_map_set(dm, _theme + "_Description", "IN HOUSE");
add_sound_data(11, 1, _theme, "_Default");
_val = asset_get_index("mus_ZeldaII_FDS_House");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("mus_NikoTengoku_House");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("mus_IsabelleChiming_InDoors");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_InDoors_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_House");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_House_1");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_House");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_House");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_House");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_House_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Basement01";
ds_map_set(dm, _theme + "_Description", "FAST TRAVEL TUNNELS");
add_sound_data(12, 1, _theme, "_Default");
_val = asset_get_index("mus_IsabelleChiming_FastTravel_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_FastTravel_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_FastTravelTunnels");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_TravelTunnels");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent2_TravelTunnels");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_TravelTunnels");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_TravelTunnels");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_FastTravelTunnels_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Minigame01";
ds_map_set(dm, _theme + "_Description", "MINIGAME");
add_sound_data(203, 1, _theme, "_Default", 202);
_val = asset_get_index("mus_IsabelleChiming_Minigame_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming", max(0, asset_get_index("mus_IsabelleChiming_Minigame_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_MiniGame_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_Minigame_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2", max(0, asset_get_index("mus_SteelCrescent2_Minigame_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Minigame_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent3", max(0, asset_get_index("mus_SteelCrescent2_Minigame_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_MiniGame");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_MiniGame");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_Minigame_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
for (_i = 1; _i <= 2; _i++)
{
    _theme = "_Battle" + hex_str(_i);
    ds_map_set(dm, _theme + "_Description", "BATTLE " + string(_i));
    switch (_i)
    {
        case 1:
            add_sound_data(22, 1, _theme, "_Default");
            _val = asset_get_index("mus_NikoTengoku_Battle1");
            if (_val != -1)
            {
                add_sound_data(_val, 0.9, _theme, "_Nikos8BitStereo");
            }
            _val = asset_get_index("mus_NikoTengoku_Battle1_2");
            if (_val != -1)
            {
                add_sound_data(_val, 0.6, _theme, "_Other");
            }
            _val = asset_get_index("mus_IsabelleChiming_Battle");
            if (_val != -1)
            {
                add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming");
            }
            _val = asset_get_index("mus_Wyng1_Battle1_Body");
            if (_val != -1)
            {
                add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
            }
            break;
        case 2:
            _val = asset_get_index("mus_NikoTengoku_Battle1_2");
            if (_val != -1)
            {
                add_sound_data(22, 1, _theme, "_Default");
            }
            _val = asset_get_index("mus_NikoTengoku_Battle1_2");
            if (_val != -1)
            {
                add_sound_data(_val, 0.6, _theme, "_Nikos8BitStereo");
            }
            _val = asset_get_index("mus_IsabelleChiming_Battle");
            if (_val != -1)
            {
                add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming");
            }
            _val = asset_get_index("mus_IsabelleChiming_BattleJPN_Body");
            if (_val != -1)
            {
                add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming2", max(0, asset_get_index("mus_IsabelleChiming_BattleJPN_Intro")));
            }
            _val = asset_get_index("mus_Wyng1_Battle2_Body");
            if (_val != -1)
            {
                add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
            }
            break;
    }
    _val = asset_get_index("mus_ZeldaII_FDS_Battle");
    if (_val != -1)
    {
        add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS);
    }
    _val = asset_get_index("mus_SteelCrescent_Battle");
    if (_val != -1)
    {
        add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
    }
    _val = asset_get_index("mus_SteelCrescent2_Battle");
    if (_val != -1)
    {
        add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
    }
    _val = asset_get_index("mus_SteelCrescent3_Battle");
    if (_val != -1)
    {
        add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
    }
    _val = asset_get_index("mus_SteelCrescent4_Battle");
    if (_val != -1)
    {
        add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
    }
    _val = asset_get_index("mus_SteelCrescent5_Battle");
    if (_val != -1)
    {
        add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
    }
    add_sound_data(195, 1, _theme, "_Castlevania2", 194);
}
_theme = "_PlaceCrystal";
ds_map_set(dm, _theme + "_Description", "PLACE CRYSTAL");
add_sound_data(26, 1, _theme, "_Default");
_val = asset_get_index("mus_NikoTengoku_PlaceCrystal");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
_val = asset_get_index("mus_IsabelleChiming_DungeonClear");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming");
}
_val = asset_get_index("mus_SteelCrescent_PalaceClear");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_DungeonClear");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent2_DungeonClear");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_DungeonClear");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_DungeonClear");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_DungeonClear_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_GameClear";
ds_map_set(dm, _theme + "_Description", "GAME CLEAR");
add_sound_data(27, 1, _theme, "_Default");
_val = asset_get_index("mus_NikoTengoku_GameClear");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
add_sound_data(180, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_GameClear");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming");
}
_val = asset_get_index("mus_SteelCrescent_GameClear_PirateVer");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_GameClear");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent2_GameClear");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_GameClear");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_GameClear");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_GameClear_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_WakeZelda";
ds_map_set(dm, _theme + "_Description", "WAKE ZELDA - 1ST QUEST");
add_sound_data(35, 1, _theme, "_Default");
_val = asset_get_index("mus_NikoTengoku_WakeZelda");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
add_sound_data(183, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_WakeZelda");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming");
}
_val = asset_get_index("mus_SteelCrescent_Credits_Intro");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_WakeZelda");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_WakeZelda");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_WakeZelda");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_Wyng1_PrincessZeldaQuest1_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_WakeZelda2";
ds_map_set(dm, _theme + "_Description", "WAKE ZELDA - 2ND QUEST");
add_sound_data(35, 1, _theme, "_Default");
_val = asset_get_index("mus_NikoTengoku_WakeZelda");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
add_sound_data(183, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_WakeZelda");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming");
}
_val = asset_get_index("mus_SteelCrescent_Credits_Intro");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_WakeZelda");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_WakeZelda");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_WakeZelda");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_Wyng1_PrincessZeldaQuest2_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Credits";
ds_map_set(dm, _theme + "_Description", "CREDITS");
add_sound_data(36, 1, _theme, "_Default");
_val = asset_get_index("mus_NikoTengoku_EndCredits");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
add_sound_data(182, 1, _theme, _set_ZELDA1, 181);
_val = asset_get_index("mus_IsabelleChiming_Credits");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming");
}
_val = asset_get_index("mus_SteelCrescent_Credits_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_Credits_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent3_Credits_Body");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR3, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_Credits");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_Credits");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_Credits");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_GetSpell";
ds_map_set(dm, _theme + "_Description", "GET SPELL");
ds_map_set(dm, "_SceneMusicThemeException02" + _theme, 1);
add_sound_data(28, 1, _theme, "_Default");
_val = asset_get_index("mus_ZeldaII_FDS_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("mus_NikoTengoku_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
add_sound_data(185, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming");
}
_val = asset_get_index("mus_SteelCrescent_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent2_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_SaveGame";
ds_map_set(dm, _theme + "_Description", "SAVE GAME");
ds_map_set(dm, "_SceneMusicThemeException02" + _theme, 1);
add_sound_data(29, 1, _theme, "_Default");
_val = asset_get_index("mus_ZeldaII_FDS_SaveGame");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("mus_NikoTengoku_SaveGame");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
add_sound_data(185, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_SaveGame");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming");
}
_val = asset_get_index("mus_SteelCrescent_SaveGame");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_SaveGame");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent2_SaveGame");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_LevelUp";
ds_map_set(dm, _theme + "_Description", "LEVEL UP");
ds_map_set(dm, "_SceneMusicThemeException02" + _theme, 1);
add_sound_data(30, 1, _theme, "_Default");
_val = asset_get_index("mus_ZeldaII_FDS_LevelUp");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("mus_NikoTengoku_LevelUp");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
add_sound_data(185, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_LevelUp");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming");
}
_val = asset_get_index("mus_SteelCrescent_LevelUp");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_LevelUp");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent2_LevelUp");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_LevelUp");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_LevelUp");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_LevelUp");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_Fanfare";
ds_map_set(dm, _theme + "_Description", "FANFARE");
ds_map_set(dm, "_SceneMusicThemeException02" + _theme, 1);
add_sound_data(33, 1, _theme, "_Default");
_val = asset_get_index("mus_ZeldaII_FDS_Fanfare01");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("mus_NikoTengoku_Fanfare01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
add_sound_data(178, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_Fanfare01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming");
}
_val = asset_get_index("mus_SteelCrescent_Fanfare01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_Fanfare");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent2_Fanfare");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_LevelUp");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_LevelUp");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_LevelUp");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_GetItem01";
ds_map_set(dm, _theme + "_Description", "GET ITEM 1");
ds_map_set(dm, "_SceneMusicThemeException02" + _theme, 1);
add_sound_data(31, 1, _theme, "_Default");
_val = asset_get_index("mus_ZeldaII_FDS_GetItem");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("mus_NikoTengoku_GetItem01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
add_sound_data(185, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_GetItem01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming");
}
_val = asset_get_index("mus_SteelCrescent_GetItem01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_GetItem01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent2_GetItem01");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_LevelUp");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_LevelUp");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_CompleteContainer");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
_theme = "_GetItem02";
ds_map_set(dm, _theme + "_Description", "GET ITEM 2");
ds_map_set(dm, "_SceneMusicThemeException02" + _theme, 1);
add_sound_data(32, 1, _theme, "_Default");
_val = asset_get_index("mus_ZeldaII_FDS_GetItem2");
if (_val != -1)
{
    add_sound_data(_val, 1, _theme, _set_ZELDA2_FDS);
}
_val = asset_get_index("mus_NikoTengoku_GetItem02");
if (_val != -1)
{
    add_sound_data(_val, _VOL_NIKO, _theme, "_Nikos8BitStereo");
}
add_sound_data(185, 1, _theme, _set_ZELDA1);
_val = asset_get_index("mus_IsabelleChiming_GetItem02");
if (_val != -1)
{
    add_sound_data(_val, _VOL_CHIM, _theme, "_IsabelleChiming");
}
_val = asset_get_index("mus_SteelCrescent_GetItem");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR, _theme, "_SteelCrescent");
}
_val = asset_get_index("mus_SteelCrescent2_GetItem02");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent2");
}
_val = asset_get_index("mus_SteelCrescent2_GetItem02");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR2, _theme, "_SteelCrescent3");
}
_val = asset_get_index("mus_SteelCrescent4_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR4, _theme, "_SteelCrescent4");
}
_val = asset_get_index("mus_SteelCrescent5_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_STCR5, _theme, "_SteelCrescent5");
}
_val = asset_get_index("mus_Wyng1_GetSpell");
if (_val != -1)
{
    add_sound_data(_val, _VOL_WYNG1, _theme, "_Wyng");
}
MUS_Z1_DNGN1 = add_sound_data(171);
MUS_Z1_DNGN1_SQUARES = add_sound_data(172);
MUS_Z1_DNGN1_TRIANGLE = add_sound_data(173);
MUS_Z1_DNGN1_TRIANGLE_PART = add_sound_data(175);
MUS_Z1_DNGN1_INTRO = MUS_Z1_DNGN1_SQUARES;
global.dl_Halloween_TOWN_MUSIC = ds_list_create();
_val = asset_get_index("mus_Wyng1_MazeIsland_Body");
if (_val != -1)
{
    ds_list_add(global.dl_Halloween_TOWN_MUSIC, _val);
}
_val = asset_get_index("mus_IsabelleChiming_OldKasuto");
if (_val != -1)
{
    ds_list_add(global.dl_Halloween_TOWN_MUSIC, _val);
}
_val = asset_get_index("mus_Wyng1_OldKasuto_Body");
if (_val != -1)
{
    ds_list_add(global.dl_Halloween_TOWN_MUSIC, _val);
}
ds_list_add(global.dl_Halloween_TOWN_MUSIC, 173);
ds_list_add(global.dl_Halloween_TOWN_MUSIC, 195);
ds_list_add(global.dl_Halloween_TOWN_MUSIC, 193);
_val = asset_get_index("mus_Wyng1_Credits");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Loop", 0);
}
PRIORITY_TOP = 255;
PRIORITY_LOW = 0;
rm_music_theme = "_Title";
rm_music_theme_prev = rm_music_theme;
current_theme_random_track = 0;
dm_random_custom = ds_map_create();
var _count = val(ds_map_find_value(dm, "_Theme_Count_Music"));
for (_i = 1; _i <= _count; _i++)
{
    _theme = ds_map_find_value(dm, "_Theme_Music" + hex_str(_i));
    var _count1 = val(ds_map_find_value(dm, _theme + "_Track" + "_Count" + "_Music"));
    for (var _j = 1; _j <= _count1; _j++)
    {
        ds_map_set(dm_random_custom, _theme + hex_str(_j) + "_Qualified", 1);
    }
}
mus_rm_intr = 0;
mus_rm_body = 0;
mus_rm_curr = 0;
mus_rm_inst = 0;
mus_rm_body_prev = 0;
encounter_sound_inst = 0;
can_play_mus_rm_body = 1;
mus_rm_started = 0;
can_play_boss_music = 0;
mus_rm_pos_prev = 0;
mus_rm_pos_curr = 0;
timing_sound_position_prev = 0;
timing_sound_position_curr = 0;
timing_sound_inst = 0;
add_sound_data(3, 0);
add_sound_data(4, 0);
mus_rm_body_last_pos = 0;
mus_asset_name_interrupted = 0;
walk_water_played_count = 0;
dm_music_inst = ds_map_create();
LowHPSound_PLAY_LIMIT1 = 8;
LowHPSound_counter1 = 0;
LowHPSound_counter2 = 0;
LowHPSound_HP_AMT = 32;
pitch1 = 1;
pitch1_MIN = 0.85;
pitch1_MAX = 1.15;
pitch1_dir = -1;
pitch1_timer = 0;
pitch1_timer2 = 0;
pitch1_duration = 0;
pitch1_DURATION1 = 64;
pitch1_DURATION2 = 96;
TOGGLE_SOUND_KEY = 78;
TOGGLE_MUSIC_KEY = 77;
var _dl1 = ds_list_create();
var _dl2 = ds_list_create();
_val = asset_get_index("mus_IsabelleChiming_Overworld_Dragmire_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_IsabelleChiming_Overworld");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_IsabelleChiming_Overworld_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Overworld");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Overworld_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Overworld_DeathMtn");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_IsabelleChiming_Overworld_DeathMtn_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Overworld_DeathMtn");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Overworld_DeathMtn_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Overworld_MazeIsl");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_IsabelleChiming_Overworld_MazeIsl_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Overworld_MazeIsl");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Overworld_MazeIsl_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Dungeon1");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_IsabelleChiming_Dungeon1_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Dungeon1");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Dungeon1_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Dungeon2");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_IsabelleChiming_Dungeon2_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Dungeon2");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Dungeon2_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Dungeon3");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_IsabelleChiming_Dungeon3_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Dungeon3");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Dungeon3_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Dungeon4");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_IsabelleChiming_Dungeon4_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Dungeon4");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Dungeon4_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Dungeon5");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_IsabelleChiming_Dungeon5_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Dungeon5");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Dungeon5_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Dungeon6");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_IsabelleChiming_Dungeon6_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Dungeon6");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Dungeon6_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Dungeon7");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_IsabelleChiming_Dungeon7_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Dungeon7");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Dungeon7_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_DragmireTower_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_IsabelleChiming_DragmireTower_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_DragmireTower_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_DragmireTower_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Boss");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Boss_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_ThunderBird");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_ThunderBird_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_ShadowBoss");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_ShadowBoss_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_EvilHeart_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_EvilHeart_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Ganon3");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Ganon3_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_BattleJPN_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_BattleJPN_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Title");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Title_Intro_1")));
}
_val = asset_get_index("mus_IsabelleChiming_FileSelect");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_FileSelect_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_GameOver");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_GameOver_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_InDoors");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_InDoors_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_FastTravel_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_FastTravel_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Minigame_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Minigame_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_Town");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_Town_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_OldKasuto");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_IsabelleChiming_OldKasuto_Intro")));
}
_val = asset_get_index("mus_IsabelleChiming_WakeZelda");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_IsabelleChiming_Credits");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_Overworld_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Overworld_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent2_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Overworld_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent3_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Overworld_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent4_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Overworld_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent5_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Overworld_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Overworld_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent2_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Overworld_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent3_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Overworld_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent4_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Overworld_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent5_Overworld_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_DeathMountain");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent2_DeathMountain");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent3_DeathMountain");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent4_DeathMountain");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent5_DeathMountain");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent_DeathMountain");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_DeathMountain");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent3_DeathMountain");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent4_DeathMountain");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_DeathMountain");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_MazeIsland");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent2_MazeIsland");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent3_MazeIsland");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent4_MazeIsland");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent5_MazeIsland_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent5_MazeIsland_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_MazeIsland");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_MazeIsland");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent3_MazeIsland");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent4_MazeIsland");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_MazeIsland_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent5_MazeIsland_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_Dragmire");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent2_Dragmire");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent3_Dragmire");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent4_Dragmire");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent5_Dragmire");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent_Dragmire");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_Dragmire");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent3_Dragmire");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent4_Dragmire");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_Dragmire");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_SwordIsland");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent5_SwordIsland");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent2_SwordIsland");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_SwordIsland");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_Town_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Town_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent2_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Town_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent3_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Town_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent4_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Town_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent5_Town_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_OldKasuto");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent3_OldKasuto");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_Dungeon_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Dungeon2");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent2_Dungeon_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent2_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Dungeon_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent3_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Dungeon_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent4_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Dungeon_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent5_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_DungeonTheme02");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent_Dungeon_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Dungeon_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent2_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Dungeon_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent3_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Dungeon_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent4_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Dungeon_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent5_Dungeon_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_DungeonTheme02");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_GreatPalace_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent_GreatPalace_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_GreatPalace_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent2_GreatPalace_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_GreatPalace_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent3_GreatPalace_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_GreatPalace_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent4_GreatPalace_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_GreatPalace_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val, max(0, asset_get_index("mus_SteelCrescent5_GreatPalace_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_GreatPalace_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent_GreatPalace_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_GreatPalace_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent2_GreatPalace_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_GreatPalace_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent3_GreatPalace_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_GreatPalace_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent4_GreatPalace_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_GreatPalace_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent5_GreatPalace_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_DragmireTower");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent2_DragmireTower");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent3_DragmireTower");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent4_DragmireTower");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent5_DragmireTower");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_SteelCrescent_DragmireTower");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_DragmireTower");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent3_DragmireTower");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent4_DragmireTower");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_DragmireTower");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_Boss");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_Boss");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent3_Boss");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent4_Boss");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_Boss");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_Thunderbird");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_Thunderbird");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent3_Thunderbird");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent4_Thunderbird");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_Thunderbird");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_DarkLink");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_ShadowBoss");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent3_ShadowBoss");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent4_ShadowBoss");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_ShadowBoss");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_Ganon01_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent2_Ganon01_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Ganon1And2_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent3_Ganon1And2_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Ganon01");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_Ganon01");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_Ganon02");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_Ganon_FinalPhase");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent3_GanonPhase03");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent4_Ganon03");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_Ganon03");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_Title_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent_Title_Intro")));
}
_val = asset_get_index("mus_SteelCrescent2_Title_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent2_Title_Intro")));
}
_val = asset_get_index("mus_SteelCrescent3_Title_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent3_Title_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_Title_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent4_Title_Intro")));
}
_val = asset_get_index("mus_SteelCrescent5_Title_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent5_Title_Intro")));
}
_val = asset_get_index("mus_SteelCrescent_FileSelect");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_FileSelect");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent3_FileSelect");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent4_FileSelect");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_FileSelect");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_ContinueSave");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_ContinueSave");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_House");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_House_1");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent3_House");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent4_House");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_House");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_FastTravelTunnels");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_TravelTunnels");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent4_TravelTunnels");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_TravelTunnels");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_MiniGame_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_Minigame_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val, max(0, asset_get_index("mus_SteelCrescent2_Minigame_Intro")));
}
_val = asset_get_index("mus_SteelCrescent4_MiniGame");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_MiniGame");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_Battle");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_Battle");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent3_Battle");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent4_Battle");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_Battle");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent_Credits_Intro");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent2_Credits_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent3_Credits_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent4_Credits");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_SteelCrescent5_Credits");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_MazeIsland_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_Wyng1_OldKasuto_Body");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_Wyng1_Overworld01");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_Wyng1_DeathMountain01");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_Wyng1_Dungeon01");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_Wyng1_GreatPalace01");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_Wyng1_DragmireTower01");
if (_val != -1)
{
    ds_list_add(_dl1, _val);
}
_val = asset_get_index("mus_Wyng1_MazeIsland_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_OldKasuto_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_ShadowBoss_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_FileSelect_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_ContinueSave_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_House_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_FastTravelTunnels_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_Minigame_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_Battle1_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_Battle2_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_DungeonClear_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_GameClear_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_PrincessZeldaQuest1_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_PrincessZeldaQuest2_Body");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_Credits");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_Overworld01");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_DeathMountain01");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_Town01");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_Bulblin01");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_Dungeon01");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_GreatPalace01");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_DragmireTower01");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_BossBattle01");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_Thunderbird01");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_Ganon01");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
_val = asset_get_index("mus_Wyng1_Title01");
if (_val != -1)
{
    ds_list_add(_dl2, _val);
}
ds_list_add(_dl2, 191);
ds_list_add(_dl2, 193, 192);
ds_list_add(_dl2, 195, 194);
ds_list_add(_dl2, 197, 196);
ds_list_add(_dl2, 199, 198);
var _i = ds_list_size(_dl1) - 1;
while (_i >= 0)
{
    ds_map_set(dm, "_SceneMusicThemeException01" + audio_get_name(ds_list_find_value(_dl1, _i)), 1);
    _i--;
}
_i = ds_list_size(_dl2) - 1;
while (_i >= 0)
{
    ds_map_set(dm, "_SceneMusicThemeException02" + audio_get_name(ds_list_find_value(_dl2, _i)), 1);
    _i--;
}
_val = asset_get_index("mus_Wyng1_Overworld01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Intro" + "_Length", 11.319);
}
_val = asset_get_index("mus_Wyng1_Overworld01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Body" + "_Length", 77.617);
}
_val = asset_get_index("mus_Wyng1_DeathMountain01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Intro" + "_Length", 6.909);
}
_val = asset_get_index("mus_Wyng1_DeathMountain01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Body" + "_Length", 51.818);
}
_val = asset_get_index("mus_Wyng1_Town01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Intro" + "_Length", 3.535);
}
_val = asset_get_index("mus_Wyng1_Town01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Body" + "_Length", 62.959);
}
_val = asset_get_index("mus_Wyng1_Bulblin01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Intro" + "_Length", 3.968);
}
_val = asset_get_index("mus_Wyng1_Bulblin01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Body" + "_Length", 68.655);
}
_val = asset_get_index("mus_Wyng1_Dungeon01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Intro" + "_Length", 3.31);
}
_val = asset_get_index("mus_Wyng1_Dungeon01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Body" + "_Length", 99.955);
}
_val = asset_get_index("mus_Wyng1_GreatPalace01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Intro" + "_Length", 33.529);
}
_val = asset_get_index("mus_Wyng1_GreatPalace01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Body" + "_Length", 149.019);
}
_val = asset_get_index("mus_Wyng1_DragmireTower01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Intro" + "_Length", 17.021);
}
_val = asset_get_index("mus_Wyng1_DragmireTower01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Body" + "_Length", 80.222);
}
_val = asset_get_index("mus_Wyng1_BossBattle01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Intro" + "_Length", 1.333);
}
_val = asset_get_index("mus_Wyng1_BossBattle01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Body" + "_Length", 32);
}
_val = asset_get_index("mus_Wyng1_Thunderbird01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Intro" + "_Length", 4.145);
}
_val = asset_get_index("mus_Wyng1_Thunderbird01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Body" + "_Length", 40.073);
}
_val = asset_get_index("mus_Wyng1_Ganon01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Intro" + "_Length", 5.901);
}
_val = asset_get_index("mus_Wyng1_Ganon01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Body" + "_Length", 84.708);
}
_val = asset_get_index("mus_Wyng1_Title01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Intro" + "_Length", 7.752);
}
_val = asset_get_index("mus_Wyng1_Title01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + "_Body" + "_Length", 60.945);
}
_dk1 = "_Rando_Value01";
var _dk2 = "_Rando_Value02";
_val = asset_get_index("mus_SteelCrescent4_Overworld_Body");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_Overworld_Intro");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_DeathMountain");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_MazeIsland");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_Dragmire");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_Town_Body");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_Town_Intro");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_House");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_Dungeon_Body");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_Dungeon_Intro");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_GreatPalace_Body");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_GreatPalace_Intro");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_DragmireTower");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_Boss");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_Thunderbird");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_ShadowBoss");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_Ganon01");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_Ganon03");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_Title_Body");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_Title_Intro");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_FileSelect");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_TravelTunnels");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_MiniGame");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_Battle");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_WakeZelda");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
_val = asset_get_index("mus_SteelCrescent4_Credits");
if (_val != -1)
{
    ds_map_set(dm, audio_get_name(_val) + _dk2, 1);
}
ds_list_destroy(_dl1);
_dl1 = undefined;
ds_list_destroy(_dl2);
_dl2 = undefined;
show_debug_message("Audio_Create() END. " + string(current_time - _START_TIME));
repeat (1)
{
    show_debug_message("");
}
