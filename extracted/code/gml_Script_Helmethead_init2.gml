Boss_init_2();
Boss_init_2b(-1);
GO_init_palidx(global.PI_MOB_BLU);
dl_Head_SPRITES = ds_list_create();
ds_list_add(dl_Head_SPRITES, 310);
ds_list_add(dl_Head_SPRITES, 311);
if (g.mod_HelmetHead_MoreHead)
{
    ds_list_add(dl_Head_SPRITES, 313);
}
ds_list_add(dl_Head_SPRITES, 312);
Head_sprite = ds_list_find_value(dl_Head_SPRITES, 0);
Head_COUNT = ds_list_size(dl_Head_SPRITES);
Head_num = 1;
Head_DURATION1 = 16;
Head_DURATION2 = Head_DURATION1 + 16;
Head_DURATION3 = Head_DURATION2 + 24;
Head_spawn_timer = 0;
Head_xoff = 0;
Head_yoff = 0;
Head_xscale = 1;
Legs_sprite = 301;
projectile_OBJ = 233;
projectile_VER = 1;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
attack_state = 0;
CEILING_Y = (g.rm_rows - 32) + 6;
CEILING_Y = find_row_solid(1, arena_x >> 3, (GROUND_Y >> 3) - 1, -1, 0, CEILING_Y) + 1;
CEILING_Y = CEILING_Y << 3;
DISTANCE1 = 32;
BodyHB_color = 16711680;
BodyHB_IDX2 = BodyHB_IDX + 1;
ShieldHB_color = 16777215;
ShieldHB_IDX = 3;
ShieldHB_idx = ShieldHB_IDX;
if (f.quest_num > 1)
{
    HP_IDX = 22;
    hp = ds_list_find_value(g.dl_HP, HP_IDX);
    XP_IDX = 26;
    xp = ds_list_find_value(g.dl_XP, XP_IDX);
    ATTACK_LEVEL = 6;
    attack_level = ATTACK_LEVEL;
    var _COUNT = clamp(1, 0, 4);
    if (_COUNT)
    {
        var _CLMS1 = 7;
        var _CLMS2 = 21;
        var _CLM = arena_x >> 3;
        var _dl_CLM = ds_list_create();
        ds_list_add(_dl_CLM, _CLM - _CLMS2 - 1);
        ds_list_add(_dl_CLM, _CLM - _CLMS1 - 1);
        ds_list_add(_dl_CLM, (_CLM + _CLMS1) - 1);
        ds_list_add(_dl_CLM, (_CLM + _CLMS2) - 1);
        ds_list_shuffle(_dl_CLM);
        for (var _i = 0; _i < _COUNT; _i++)
        {
            GameObject_create(ds_list_find_value(_dl_CLM, _i) << 3, CEILING_Y, 123, 1);
        }
        ds_list_destroy(_dl_CLM);
        _dl_CLM = undefined;
    }
}
set_xy(id, x, GROUND_Y - hh_);
