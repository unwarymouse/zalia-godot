GO_init_palidx(global.PI_MOB_BLU);
SPR_IDLE = 286;
SPR_WALK = 285;
SPR_HEAD = 287;
SPR_STND = 284;
Head_xoff = 0;
projectile_OBJ = 234;
projectile_VER = 1;
projectile = projectile_OBJ;
projectile_ver = projectile_VER;
VSPD_GRAV = 2;
vspd_grav = VSPD_GRAV;
shoot_timer = 0;
frwd_bkwd = facing_dir;
COLLISION_VER = 2;
switch (COLLISION_VER)
{
    case 1:
        BODY_HB_IDX_TALL = 2;
        BODY_HB_IDX_SHRT = 10;
        BodyHB_idx = BODY_HB_IDX_SHRT;
        CS_OFF_IDX_TALL = 5;
        CS_OFF_IDX_SHRT = 5;
        cs_off_idx = CS_OFF_IDX_SHRT;
        break;
    case 2:
        SPR_WALK = 288;
        SPR_IDLE = 289;
        SPR_STND = 290;
        GO_change_sprite_index(id, SPR_IDLE, 0, 1);
        BODY_HB_IDX_TALL = 44;
        BODY_HB_IDX_SHRT = 43;
        BodyHB_idx = BODY_HB_IDX_SHRT;
        CS_OFF_IDX_TALL = 19;
        CS_OFF_IDX_SHRT = 18;
        cs_off_idx = CS_OFF_IDX_SHRT;
        break;
}
