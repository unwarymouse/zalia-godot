x_scale_prev = xScale;
x_prev = x;
y_prev = y;
if (timer1)
{
    timer1--;
}
if (timer2)
{
    timer2--;
}
if (timer3)
{
    timer3--;
}
if (!sub_state)
{
    exit;
}
if (sub_state == 1)
{
    ShadowBoss_udp();
    exit;
}
var _ON_GROUND_Y = GROUND_Y - hh_;
Boss_HPBar_udp();
if (global.pc.attack_phase == 0 || global.pc.attack_phase == 4 || (global.pc.attack_phase == 3 && !global.pc.SwordHB_collidable))
{
    is_blocking_attack = 0;
}
if (g.boss_stun_timer)
{
    if ((g.boss_stun_timer & 143) == 128)
    {
        aud_play_sound(get_audio_theme_track("_PC_Damage"));
    }
    behavior = global.pc.behavior_DAMAGE;
    ShadowBoss_update_1();
    if (yt >= max(256, g.rm_h))
    {
        GOB_update_data_defeated(id);
        state = 0;
        exit;
    }
    ShadowBoss_udp();
}
else
{
    var _DIST = abs(global.pc.x - x);
    _DIST += (3 + (global.pc.x <= x));
    _DIST = _DIST >> 4;
    if (_DIST >= 6)
    {
        down_held = 0;
    }
    else if (!ogr)
    {
        if (_DIST < 2)
        {
            if (Input.pressedC)
            {
                down_held = Input.dHeld;
            }
            if (Input.pressedC && !(ds_list_find_value(g.dl_RandomOG, 1) & 7))
            {
                vspd_grav = 0;
                attack_phase = 0;
                ShadowBoss_update_1a();
            }
            else if (!(ds_list_find_value(g.dl_RandomOG, 3) & 3))
            {
                hspd_dir_next = -dir_to_pc_(id);
                timer2 = 16;
            }
            else
            {
                var _C1 = g.mod_ShadowBoss_ADJ1 && f.items & 32768 && !is_blocking_attack;
                var _C2 = 0;
                var _CHANCE;
                if (_C1)
                {
                    _CHANCE = 50;
                    if (attack_phase == 1 || attack_phase == 2)
                    {
                        _CHANCE = round(_CHANCE * 0.6);
                    }
                    _C2 = global.pc.attack_phase == 1 || global.pc.attack_phase == 2 || (global.pc.attack_phase == 3 && global.pc.SwordHB_collidable);
                }
                if (_C1 && _C2 && irandom(99) < _CHANCE)
                {
                    is_blocking_attack = 1;
                    down_held = Input.dHeld;
                }
                else if (yt >= global.pc.yt)
                {
                    if (attack_phase == 0 || attack_phase == 3)
                    {
                        attack_phase = 1;
                        hspd = 0;
                        timer1 = 16;
                        if (is_blocking_attack)
                        {
                            down_held = Input.dHeld;
                        }
                        else
                        {
                            down_held = Input.dHeld ^ 1;
                        }
                        aud_play_sound(get_audio_theme_track("_Stab"));
                    }
                }
            }
        }
        else if (g.counter1 & 192)
        {
            hspd_dir_next = dir_to_pc_(id);
            timer2 = 2;
        }
    }
    if (timer2)
    {
        hspd = (20 * hspd_dir_next) & 255;
    }
    else if (!ogr)
    {
        hspd = 0;
    }
    ShadowBoss_update_1();
    if (y >= _ON_GROUND_Y)
    {
        vspd = 0;
        ogr = 0;
        set_xy(id, x, _ON_GROUND_Y);
        if (hspd)
        {
            if (byte_dir(hspd) != xScale && !(walk_frame & 1))
            {
                behavior = global.pc.behavior_WALK1 + (walk_frame ^ 2);
            }
            else
            {
                behavior = global.pc.behavior_WALK1 + walk_frame;
            }
            if (!(g.counter1 & 3))
            {
                if (walk_frame < 2)
                {
                    walk_frame++;
                }
                else
                {
                    walk_frame = 0;
                }
            }
        }
        else if (down_held)
        {
            behavior = global.pc.behavior_CROUCH;
        }
        else
        {
            behavior = global.pc.behavior_IDLE;
        }
    }
    else
    {
        down_held = Input.dHeld;
        if (vspd < 128)
        {
            behavior = global.pc.behavior_WALK3;
        }
        else
        {
            behavior = global.pc.behavior_CROUCH;
        }
    }
    if (attack_phase)
    {
        if (timer1 || attack_phase != 3)
        {
            behavior = global.pc.behavior_DRAWBACK;
            behavior += (attack_phase == 2);
            if (down_held)
            {
                behavior += 2;
            }
        }
        if (!timer1)
        {
            attack_phase++;
            attack_phase &= 3;
            if (attack_phase)
            {
                timer1 = 8;
            }
        }
    }
    ShadowBoss_udp();
    update_body_hb_1a();
    update_body_hb();
    if (!ogr && !global.pc.ogr && !timer3)
    {
        if (down_held)
        {
            ShieldHB_idx = ShieldHB_IDX_LOW;
        }
        else
        {
            ShieldHB_idx = ShieldHB_IDX_HGH;
        }
        var _DIR = facing_dir;
        facing_dir = xScale;
        GOB_update_shield_offsets();
        facing_dir = _DIR;
        if (xScale)
        {
            ShieldHB_yoff += ((x + 8) >= viewXR());
        }
        else
        {
            ShieldHB_yoff += (x != viewXL());
        }
        ShieldHB_xoff += inRange(x, viewXL() - 8, viewXL() - 1);
        update_shield_hb();
        if (collide_pc_sword(ShieldHB_x, ShieldHB_y, ShieldHB_w, ShieldHB_h))
        {
            ShadowBoss_update_2();
        }
        else if (collide_pc_sword(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h))
        {
            hp--;
            if (hp)
            {
                g.boss_stun_timer = 24;
            }
            else
            {
                g.boss_stun_timer = 255;
            }
            if (hp)
            {
                timer3 = 56;
            }
            hspd = (10 * -dir_to_pc_(id)) & 255;
            vspd = 253;
            ogr = 2;
            attack_phase = 0;
            aud_play_sound(get_audio_theme_track("_PC_Damage"));
        }
        else if (SwordHB_collidable)
        {
            SwordHB_xoff = 8 * x_scale_prev;
            SwordHB_xoff += ((SwordHB_w >> 1) * x_scale_prev);
            SwordHB_xoff -= (SwordHB_w >> 1);
            if (!g.mod_fix_og_swordhb_exploit && qual_SwordHB_xoff_bug())
            {
                SwordHB_xoff += 2;
            }
            SwordHB_yoff = 3;
            SwordHB_xoff += g.HB_ADJ_X;
            SwordHB_yoff += g.HB_ADJ_Y;
            SwordHB_x = viewXL() + view_xl_dist + SwordHB_xoff;
            SwordHB_y = SwordHB_y_base + SwordHB_yoff;
            SwordHB_can_draw = SwordHB_collidable;
            if (collide_pc_shield(SwordHB_x, SwordHB_y, SwordHB_w, SwordHB_h))
            {
                ShadowBoss_update_2();
            }
            else if (collide_pc_body(SwordHB_x, SwordHB_y, SwordHB_w, SwordHB_h))
            {
                enemy_collide_pc_body();
            }
        }
    }
    GOB_body_collide_pc_body_1a();
    if (cs & 16)
    {
        enemy_collide_pc_body();
    }
}
