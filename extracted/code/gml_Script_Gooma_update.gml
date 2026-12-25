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
Boss_update_2();
if (pending_death)
{
    exit;
}
if (attack_state)
{
    GOB_sword_collision_1a();
}
if (attack_state && !timer)
{
    switch (attack_state)
    {
        case attack_state_DRAWBACK:
            attack_state = attack_state_SWING;
            timer = 15;
            break;
        case attack_state_SWING:
            attack_state = attack_state_IDLE;
            timer = 32;
            break;
    }
}
var _DIR = dir_to_pc(id);
if (!(g.counter1 & 31))
{
    facing_dir = _DIR;
}
if (!Boss_update_3b(_DIR))
{
    hspd = 0;
}
if (Boss_update_3a(64) && !timer)
{
    attack_state = attack_state_DRAWBACK;
    timer = 47;
}
if (g.mod_Gooma_Projectile_1 && ver == 2)
{
    switch (g.mod_Gooma_Projectile_1)
    {
        case 1:
            if (attack_state == attack_state_IDLE)
            {
                projectile_tokens = 1;
            }
            if (projectile_tokens && attack_state == attack_state_SWING && ((g.counter1 >> 1) & 7) == 5)
            {
                var _XL = Weapon_Ball_x - 4;
                var _YT = Weapon_Ball_y - 12;
                with (GOC1_create(_XL, _YT, facing_dir, projectile, projectile_ver, id, global.PI_MOB_ORG))
                {
                    hspd = (32 * facing_dir) & 255;
                    vspd = 255;
                }
                projectile_tokens--;
            }
            break;
        case 2:
            if (attack_state == attack_state_SWING)
            {
                projectile_tokens = 0;
                projectile_timer = 0;
            }
            if (attack_state == attack_state_IDLE && !projectile_tokens && hp < (ds_list_find_value(g.dl_HP, HP_IDX) >> 1))
            {
                projectile_tokens = 1;
                projectile_tokens += (hp < ((ds_list_find_value(g.dl_HP, HP_IDX) div 3) << 1));
                projectile_tokens += (hp < (ds_list_find_value(g.dl_HP, HP_IDX) div 3));
            }
            if (attack_state == attack_state_IDLE && !projectile_timer)
            {
                projectile_timer = irandom(7) + 8;
            }
            if (attack_state == attack_state_DRAWBACK && projectile_timer)
            {
                projectile_timer--;
            }
            if (attack_state == attack_state_DRAWBACK && projectile_tokens && !projectile_timer)
            {
                var _DIRX = sign_(inRange((timer >> 1) & 7, 3, 6));
                var _DIRY = sign_(inRange((timer >> 1) & 7, 1, 4));
                _DIRX *= facing_dir;
                _DIRY *= facing_dir;
                var _XL = Weapon_Ball_x - 4;
                var _YT = Weapon_Ball_y - 8;
                with (GOC1_create(_XL, _YT, _DIRX, projectile, projectile_ver, id, global.PI_MOB_ORG))
                {
                    var _SPEED = 48;
                    hspd = (_SPEED * _DIRX) & 255;
                    vspd = (_SPEED * _DIRY) & 255;
                }
                projectile_tokens--;
                projectile_timer = irandom(7) + 8;
            }
            break;
    }
}
Boss_Roar_update();
