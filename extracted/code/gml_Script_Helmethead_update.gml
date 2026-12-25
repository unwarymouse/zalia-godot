SwordHB_collidable = 0;
SwordHB_yoff = 0;
if (!Boss_update_1())
{
    update_EF11();
    exit;
}
Boss_HPBar_udp();
if (!Boss_update_4())
{
    update_EF11();
    exit;
}
if (start_timer)
{
    start_timer--;
    update_EF11();
    exit;
}
var _C1 = g.mod_HelmetHead_Vulnerability && Head_spawn_timer;
if (_C1)
{
    BodyHB_idx = BodyHB_IDX2;
}
else
{
    BodyHB_idx = BodyHB_IDX;
}
if (_C1)
{
    react_sword = 0;
}
else
{
    react_sword = REACT_SWORD;
}
Boss_update_2();
if (pending_death)
{
    exit;
}
Boss_update_3();
Boss_Roar_update();
var _TIMING;
if (Head_spawn_timer)
{
    _TIMING = 255;
}
else
{
    _TIMING = 127;
}
if (!(g.counter1 & _TIMING) && avail_uidx_goc(32) != -1)
{
    with (GOC1_create(xl, yt - 9, facing_dir, projectile, projectile_ver, id, global.PI_MOB_RED))
    {
        vspd = 2;
        pal_flash_time = 1;
        ATTACK_LEVEL = 4;
        attack_level = ATTACK_LEVEL;
    }
}
if (Head_spawn_timer)
{
    if (!(g.counter1 & 3))
    {
        Head_spawn_timer--;
    }
}
else if (cs & 32 && Head_num < Head_COUNT)
{
    if (g.mod_HelmetHead_Vulnerability)
    {
        Head_spawn_timer = Head_DURATION2;
    }
    else
    {
        Head_spawn_timer = Head_DURATION1;
    }
    if (g.mod_Quest2BossDifficulty && f.quest_num > 1)
    {
        Head_spawn_timer += 24;
    }
    if (g.mod_HelmetHead_Vulnerability)
    {
        hp = ds_list_find_value(g.dl_HP, HP_IDX);
        hp -= (min(3, ds_list_find_value(global.pc.dl_ATTACK_DAMAGE, f.level_atk)) * Head_num);
    }
    with (GameObject_create(xl, yt - 13, 28, 1))
    {
        state = state_NORMAL;
        facing_dir = other.facing_dir;
        GO_set_sprite(id, ds_list_find_value(other.dl_Head_SPRITES, other.Head_num - 1));
        HP_IDX = 28;
        hp = ds_list_find_value(g.dl_HP, HP_IDX);
        stun_timer = 0;
        counter = 0;
        hspd = (16 * -facing_dir) & 255;
        hspd_dir = sign_(hspd < 128);
        vspd = 208;
        vspd_dir = sign_(vspd < 128);
        is_from_HelmetHead = 1;
    }
    Head_num++;
}
