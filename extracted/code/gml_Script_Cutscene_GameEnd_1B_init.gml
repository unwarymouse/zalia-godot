Cutscene_init();
scr_step = 1273;
scr_draw = 1275;
scr_inst_end = 1271;
with (HUD)
{
    instance_destroy();
}
var _a = 1;
SUB_STATE_INIT_1A = _a++;
SUB_STATE_INIT_2A = _a++;
SUB_STATE_DLOG_1A = _a++;
SUB_STATE_DLOG_1B = _a++;
SUB_STATE_CURT_1A = _a++;
SUB_STATE_CURT_1B = _a++;
SUB_STATE_CURT_2A = _a++;
SUB_STATE_CURT_2B = _a++;
SUB_STATE_CURT_3A = _a++;
SUB_STATE_CURT_3B = _a++;
SUB_STATE_OTHR_1A = _a++;
SUB_STATE_OTHR_1B = _a++;
SUB_STATE_KISS_1A = _a++;
SUB_STATE_KISS_1B = _a++;
SUB_STATE_CRDT_1A = _a++;
SUB_STATE_CRDT_1B = _a++;
SUB_STATE_TRIF_1A = _a++;
SUB_STATE_RPLY_1A = _a++;
SUB_STATE_RSET_1A = _a++;
g.game_end_state = 1;
CURTAIN_CLMS = viewW() >> 3;
CURTAIN_CLM = (g.rm_w_ >> 3) - (CURTAIN_CLMS >> 1);
CURTAIN_TS = 7;
curtain_lowest_row = 0;
dg_curtain = ds_grid_create(CURTAIN_CLMS, 6);
var _TSRC1 = 108;
var _TSRC2 = _TSRC1 + 2;
var _TSRC3 = (_TSRC1 + 16) - 2;
var _TSRC4 = _TSRC3 + 2;
var _TSRC5 = _TSRC4 + 2;
dl_curtain_tsrc = ds_list_create();
ds_list_add(dl_curtain_tsrc, _TSRC1);
ds_list_add(dl_curtain_tsrc, _TSRC3);
ds_list_add(dl_curtain_tsrc, _TSRC4);
ds_list_add(dl_curtain_tsrc, _TSRC5);
ds_list_add(dl_curtain_tsrc, _TSRC2);
CURTAIN_FRAMES = 4;
curtain_frame = CURTAIN_FRAMES;
DLG_DEPTH_DEF = g.DIALOGUE_WINDOW.depth;
DLG_DEPTH = 0;
THE_END_can_draw = 0;
THE_END_TEXT = "THE END";
THE_END_PI = global.PI_GUI1;
can_draw_L_and_Z = 0;
var _DATAKKEY1 = "_Palette_Position";
var _CA1 = color_str(p.C_WHT1);
var _CA2 = color_str(p.C_BLK1);
var _CA3 = color_str(p.C_GRY1);
var _CA4 = color_str(p.C_GRY3);
var _CB1 = color_str(p.C_PNK4);
var _CB2 = color_str(p.C_PNK3);
var _CB3 = color_str(p.C_PNK2);
var _CC1 = color_str(p.C_BLU4);
var _CC2 = color_str(p.C_VLT3);
var _CC3 = color_str(p.C_VLT2);
CREDITS_STAF_PI = global.PI_MOB_BLU;
CREDITS_STAF_PAL_POS = get_pal_pos(CREDITS_STAF_PI);
CREDITS_STAF_PAL1 = _CA1 + _CA3 + _CA4;
CREDITS_TITL_PI = global.PI_MOB_PUR;
CREDITS_TITL_PAL_POS = get_pal_pos(CREDITS_TITL_PI);
CREDITS_TITL_PAL1 = _CB1 + _CB1 + _CB1;
CREDITS_TITL_PAL2 = _CB2 + _CB1 + _CB1;
CREDITS_TITL_PAL3 = _CB3 + _CB1 + _CB1;
CREDITS_TITL_PAL4 = _CA1 + _CB1 + _CB2;
CREDITS_NAME_PI = global.PI_GUI1;
CREDITS_NAME_PAL_POS = get_pal_pos(CREDITS_NAME_PI);
CREDITS_NAME_PAL1 = _CC1 + _CC1 + _CC1;
CREDITS_NAME_PAL2 = _CC2 + _CC1 + _CC1;
CREDITS_NAME_PAL3 = _CC3 + _CC1 + _CC1;
CREDITS_NAME_PAL4 = _CA1 + _CC1 + _CC2;
PAL_LEN = string_length(CREDITS_TITL_PAL1);
CREDITS_DUR0 = 192;
CREDITS_DUR1 = CREDITS_DUR0;
CREDITS_DUR1 -= 16;
CREDITS_DUR2 = 8;
CREDITS_DUR3 = 7;
CREDITS_CLM1 = (viewXC() >> 3) - 5;
CREDITS_CLM2 = CREDITS_CLM1 - 4;
CREDITS_CLM2++;
credits_idx = 0;
CREDITS_COUNT1 = 1;
CREDITS_COUNT2 = 7;
dg_CREDITS = ds_grid_create(0, CREDITS_COUNT2);
var _idx = ds_grid_width(dg_CREDITS) - 1;
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, 0, 0, 0);
ds_grid_set(dg_CREDITS, 0, 1, 0);
ds_grid_set(dg_CREDITS, 0, 2, 0);
ds_grid_set(dg_CREDITS, 0, 3, 0);
ds_grid_set(dg_CREDITS, 0, 4, 0);
ds_grid_set(dg_CREDITS, 0, 5, 0);
var _text = "LINK IS ADVENTURESOME CREATOR";
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 1, "HOVERBAT");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
_text = "MADE WITH";
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 1, "GAMEMAKER STUDIO");
ds_grid_set(dg_CREDITS, _idx, 2, "TILED MAP EDITOR");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_set(dg_CREDITS, _idx, 6, 1);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 1, "PALETTE SWAPPER BY PIXELATED POPE");
ds_grid_set(dg_CREDITS, _idx, 2, "GMSCHED BY SKYFLOOGLE");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_set(dg_CREDITS, _idx, 6, 1);
_text = "ADDITIONAL MUSIC AND SOUND";
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 1, "BROOMIETUNES");
ds_grid_set(dg_CREDITS, _idx, 2, "ISABELLE CHIMING (VRC6 OST)");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_set(dg_CREDITS, _idx, 6, 1);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 1, "NIKOS8BITSTEREO (NIKOTENGOKU)");
ds_grid_set(dg_CREDITS, _idx, 2, "Nomaph");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_set(dg_CREDITS, _idx, 6, 1);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 1, "WYNG (ORCHESTRAL SOUNDTRACK)");
ds_grid_set(dg_CREDITS, _idx, 2, "KOJI KONDO (ZELDA 1 AUDIO)");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_set(dg_CREDITS, _idx, 6, 1);
_text = "PATRONS";
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 1, "WOLFZEN 'XIB' SKIIGH");
ds_grid_set(dg_CREDITS, _idx, 2, "CAPTAIN BOZO");
ds_grid_set(dg_CREDITS, _idx, 3, "GUARDIAN");
ds_grid_set(dg_CREDITS, _idx, 4, "BLACKMAGE14");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_set(dg_CREDITS, _idx, 6, 1);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 1, "X570 BELMONT");
ds_grid_set(dg_CREDITS, _idx, 2, "TECHTONIC IMPROV");
ds_grid_set(dg_CREDITS, _idx, 3, "ROBIN AM");
ds_grid_set(dg_CREDITS, _idx, 4, "KOEBI");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_set(dg_CREDITS, _idx, 6, 1);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 1, "FLUFFY TAIL");
ds_grid_set(dg_CREDITS, _idx, 2, "REINEKE");
ds_grid_set(dg_CREDITS, _idx, 3, "JERBERJER");
ds_grid_set(dg_CREDITS, _idx, 4, "DRALKKIN");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_set(dg_CREDITS, _idx, 6, 1);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 1, "JACOB THE MOO");
ds_grid_set(dg_CREDITS, _idx, 2, "ATOMIC DRACULA");
ds_grid_set(dg_CREDITS, _idx, 3, "AARON");
ds_grid_set(dg_CREDITS, _idx, 4, "ZABII");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_set(dg_CREDITS, _idx, 6, 1);
_text = "SPECIAL THANKS";
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 1, "MOM");
ds_grid_set(dg_CREDITS, _idx, 2, "DAD");
ds_grid_set(dg_CREDITS, _idx, 3, "PATRICK");
ds_grid_set(dg_CREDITS, _idx, 4, "ERIN");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_set(dg_CREDITS, _idx, 6, 1);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 1, "VINNY");
ds_grid_set(dg_CREDITS, _idx, 2, "SCHMIDTTYGAMES");
ds_grid_set(dg_CREDITS, _idx, 3, "TRAILZ");
ds_grid_set(dg_CREDITS, _idx, 4, "ALTERNA4091");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_set(dg_CREDITS, _idx, 6, 1);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 1, "SOPHILAUTIA");
ds_grid_set(dg_CREDITS, _idx, 2, "BROOMIETUNES");
ds_grid_set(dg_CREDITS, _idx, 3, "ANARKHYA");
ds_grid_set(dg_CREDITS, _idx, 4, "Nomaph");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_set(dg_CREDITS, _idx, 6, 1);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 1, "LINK IS ADVENTURESOME COMMUNITY");
ds_grid_set(dg_CREDITS, _idx, 2, "AND ANYONE ELSE THAT I MISSED!");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_set(dg_CREDITS, _idx, 6, 1);
var _USE_PSEUDO_NAMES = 0;
_text = "ORIGINAL GAME STAFF";
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 0, "EXECUTIVE PRODUCER");
if (_USE_PSEUDO_NAMES)
{
    ds_grid_set(dg_CREDITS, _idx, 1, "H.YAMAUCHI");
}
else
{
    ds_grid_set(dg_CREDITS, _idx, 1, "HIROSHI YAMAUCHI");
}
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 0, "PRODUCER");
if (_USE_PSEUDO_NAMES)
{
    ds_grid_set(dg_CREDITS, _idx, 1, "MIYAHON");
}
else
{
    ds_grid_set(dg_CREDITS, _idx, 1, "SHIGERU MIYAMOTO");
}
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 0, "DIRECTOR");
if (_USE_PSEUDO_NAMES)
{
    ds_grid_set(dg_CREDITS, _idx, 1, "SUGIYEN");
}
else
{
    ds_grid_set(dg_CREDITS, _idx, 1, "TADASHI SUGIYAMA");
}
if (_USE_PSEUDO_NAMES)
{
    ds_grid_set(dg_CREDITS, _idx, 2, "YAMAHEN");
}
else
{
    ds_grid_set(dg_CREDITS, _idx, 2, "YASUHISA YAMAMURA");
}
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 0, "DESIGNER");
if (_USE_PSEUDO_NAMES)
{
    ds_grid_set(dg_CREDITS, _idx, 1, "ISSHIN");
}
else
{
    ds_grid_set(dg_CREDITS, _idx, 1, "KAZUNOBU SHIMIZU");
}
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 0, "SOUND COMPOSER");
if (_USE_PSEUDO_NAMES)
{
    ds_grid_set(dg_CREDITS, _idx, 1, "TSUKASAN");
}
else
{
    ds_grid_set(dg_CREDITS, _idx, 1, "AKITO NAKATSUKA");
}
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 0, "PROGRAMER");
if (_USE_PSEUDO_NAMES)
{
    ds_grid_set(dg_CREDITS, _idx, 1, "MORIKAZU");
}
else
{
    ds_grid_set(dg_CREDITS, _idx, 1, "KAZUAKI MORITA");
}
if (_USE_PSEUDO_NAMES)
{
    ds_grid_set(dg_CREDITS, _idx, 2, "MARUMARU");
}
else
{
    ds_grid_set(dg_CREDITS, _idx, 2, "TATSUO NISHIYAMA");
}
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 0, "PROGRAMER");
if (_USE_PSEUDO_NAMES)
{
    ds_grid_set(dg_CREDITS, _idx, 1, "SHIGECHAN");
}
else
{
    ds_grid_set(dg_CREDITS, _idx, 1, "SHIGEHIRO KASAMATSU");
}
if (_USE_PSEUDO_NAMES)
{
    ds_grid_set(dg_CREDITS, _idx, 2, "NISHIYAN");
}
else
{
    ds_grid_set(dg_CREDITS, _idx, 2, "YASUNARI NISHIDA");
}
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 0, "PROGRAMER");
if (_USE_PSEUDO_NAMES)
{
    ds_grid_set(dg_CREDITS, _idx, 1, "NAKAZOO");
}
else
{
    ds_grid_set(dg_CREDITS, _idx, 1, "TOSHIHIKO NAKAGO");
}
ds_grid_set(dg_CREDITS, _idx, 5, _text);
ds_grid_resize(dg_CREDITS, ++_idx + 1, CREDITS_COUNT2);
ds_grid_set(dg_CREDITS, _idx, 0, "THANKS A MILLION!");
ds_grid_set(dg_CREDITS, _idx, 1, "START  - 2ND QUEST");
ds_grid_set(dg_CREDITS, _idx, 2, "SELECT - DO NOT SAVE");
ds_grid_set(dg_CREDITS, _idx, 5, _text);
CREDITS_COUNT1 = ds_grid_width(dg_CREDITS);
triforce_can_draw = 0;
TRIFORCE_SPR = 479;
p.triforce_pi = global.PI_BGR3;
