debug1 = 0;
Boss_init_2();
Boss_init_2b(-1);
var _a = 0;
attack_state_IDLE = _a++;
attack_state_DRAWBACK = _a++;
attack_state_SWING = _a++;
attack_state = attack_state_IDLE;
GO_set_sprite(id, 323);
Weapon_PALIDX = global.PI_MOB_BLU;
Weapon_Ball_sprite = 0;
Weapon_Ball_x = 0;
Weapon_Ball_y = 0;
Weapon_Chain_sprite = 0;
Weapon_Chain_x = 0;
switch (ver)
{
    case 1:
        if (f.quest_num == 1)
        {
            HP_IDX = 25;
        }
        else
        {
            HP_IDX = 27;
        }
        break;
    case 2:
        if (f.quest_num == 1)
        {
            HP_IDX = 36;
        }
        else
        {
            HP_IDX = 36;
        }
        break;
}
hp = ds_list_find_value(g.dl_HP, HP_IDX);
if (f.quest_num > 1)
{
    XP_IDX += 1;
    xp = ds_list_find_value(g.dl_XP, XP_IDX);
}
if (ver == 2)
{
    GO_init_palidx(global.PI_MOB_RED);
    var _PAL = build_pal(p.C_WHT1, p.C_RED3, p.C_BLK1, p.C_BLK1, -2, -2, -2, -2);
    change_pal(strReplaceAt(p.pal_rm_new, get_pal_pos(palidx_base), string_length(_PAL), _PAL));
}
if (g.mod_Gooma_Projectile_1 && ver == 2)
{
    switch (g.mod_Gooma_Projectile_1)
    {
        case 1:
            projectile_OBJ = 239;
            projectile_VER = 1;
            break;
        case 2:
            projectile_OBJ = 237;
            projectile_VER = 3;
            break;
    }
    projectile = projectile_OBJ;
    projectile_ver = projectile_VER;
    projectile_timer = 0;
    projectile_tokens = 1;
}
BodyHB_color = 65535;
ShieldHB_color = 16777215;
ShieldHB_IDX = 7;
ShieldHB_idx = ShieldHB_IDX;
SwordHB_W = 14 + g.HB_ADJ_W;
SwordHB_H = 1 + g.HB_ADJ_H;
SwordHB_w = SwordHB_W;
SwordHB_h = SwordHB_H;
Boss_set_MusicBattle_props("_Boss01");
