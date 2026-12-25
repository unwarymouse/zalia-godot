SPR_IDLE = 76;
SPR_FLAP = 77;
if (ver == 2)
{
    GO_init_palidx(global.PI_MOB_RED);
}
else
{
    GO_init_palidx(global.PI_MOB_BLU);
}
GO_depth_init(-248);
projectile_OBJ = 236;
projectile_VER = 2;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
DRAW_YOFF = 0;
yScale = -1;
ACHEMAN_DUR = 48;
acheManTimer = 0;
IDLE_Y = (yt >> 3) << 3;
attack_dist = 32;
if (ver == 1)
{
    switch (g.area_name)
    {
        case "_EastA_":
            ATTACK_LEVEL = 2;
            attack_level = ATTACK_LEVEL;
            break;
        case "_TownA_":
            ATTACK_LEVEL = 3;
            attack_level = ATTACK_LEVEL;
            break;
    }
    switch (g.area_name)
    {
        case "_TownA_":
            HP_IDX = 0;
            hp = ds_list_find_value(g.dl_HP, HP_IDX);
            break;
    }
    switch (g.area_name)
    {
        case "_EastA_":
            XP_IDX = 5;
            xp = ds_list_find_value(g.dl_XP, XP_IDX);
            break;
        case "_TownA_":
            XP_IDX = 0;
            xp = ds_list_find_value(g.dl_XP, XP_IDX);
            break;
    }
    switch (g.area_name)
    {
        case "_TownA_":
            RESPAWN_TYPE = 0;
            respawn_type = RESPAWN_TYPE;
            break;
    }
    switch (g.area_name)
    {
        case "_TownA_":
            DROP_BITS = 0;
            drop_bits = DROP_BITS;
            break;
    }
}
