if (phase == 1 && g.view_lock_boss)
{
    Boss_HPBar_udp();
}
hspd_impel = 0;
if (phase == 1 || phase == 2)
{
    if (!g.view_lock_boss || start_timer)
    {
        update_EF11();
        RebonackA_update_hover();
        RebonackA_update_sway();
        updateX();
    }
}
if (phase == 1 && !g.view_lock_boss)
{
    Boss_update_start();
    exit;
}
if (phase == 1)
{
    if (!Boss_update_4())
    {
        g.pc_lock = 16777215;
        exit;
    }
    g.pc_lock = 0;
}
if (phase == 1 || phase == 2)
{
    if (start_timer)
    {
        start_timer--;
        exit;
    }
}
if (phase == 1 || phase == 2)
{
    update_EF11();
    if (GOB_shield_collision_1a())
    {
        exit;
    }
    RebonackA_update_hover();
}
if (phase == 1 || (phase == 2 && reboB && instance_exists(reboB) && reboB.state == state_NORMAL))
{
    updateX();
}
if (phase == 1)
{
    update_EF11();
    if (cs & 16)
    {
        enemy_collide_pc_body();
    }
    if (g.mod_RebonackA_HBBalance)
    {
        if (facing_dir)
        {
            BodyHB_idx = BodyHB_IDX_RGT;
        }
        else
        {
            BodyHB_idx = BodyHB_IDX_LFT;
        }
    }
    else
    {
        BodyHB_idx = BodyHB_IDX_RGT;
    }
    if (!ocs)
    {
        GOB_update_2();
    }
    GOB_sword_collision_1a();
    if (hp >= HP_CUE)
    {
        if (Turn_timer == (Turn_DURATION >> 1))
        {
            target_side = -target_side;
            facing_dir = target_side;
        }
        if (Turn_timer)
        {
            Turn_timer--;
        }
        if (!Turn_timer && facing_dir != dir_to_pc(id) && ((hspd + 8) & 255) < 17)
        {
            Turn_timer = Turn_DURATION - 1;
        }
        if (timer)
        {
            RebonackA_update_sway();
            if (Proj_USE && !Proj_tokens)
            {
                Proj_tokens = 1;
            }
        }
        else if (!(g.counter1 & 1))
        {
            var _PAD = 96;
            if (arena_w > 256)
            {
                _PAD += 80;
            }
            var _TARGET_X;
            if (target_side)
            {
                _TARGET_X = arena_xr - _PAD;
            }
            else
            {
                _TARGET_X = arena_xl + _PAD;
            }
            var _DIR = sign_(x < _TARGET_X);
            if (hspd != ((hspd_MAX * _DIR) & 255))
            {
                hspd = (hspd + _DIR) & 255;
                hspd_impel = _DIR;
                if (!hspd)
                {
                    timer = 83;
                }
            }
            if (Proj_USE && Proj_tokens && hspd && byte_dir(hspd) == _DIR && abs8b(hspd) > hspd_SWAY)
            {
                Proj_tokens = 0;
                var _XC = arena_x + (Proj_DIST1 * -_DIR);
                var _DIST = abs(global.pc.x - _XC) >> 3;
                _DIST = clamp(_DIST, 3, (arena_w >> 3) - 5);
                with (GOC1_create(_XC, Proj_YT, _DIR, Proj_OBJ))
                {
                    set_xy(id, x - ww_, y);
                    vspd = 252;
                    hspd = round(2.6 * _DIST);
                    hspd = (hspd * facing_dir) & 255;
                }
            }
        }
    }
    else if (hp < HP_CUE)
    {
        var _XL = xl + 24;
        var _YT = yt;
        var _VER = 1 + (ver == 2);
        with (GameObject_create(_XL, _YT, 30, _VER, dk_spawn, palidx_def))
        {
            state = state_NORMAL;
            other.reboB = id;
            reboA = other.id;
            vspd = 234;
            hspd = (16 * other.facing_dir) & 255;
            hspd ^= 255;
            hspd = (hspd << 1) & 255;
            arena_xl = other.arena_xl;
            arena_x = other.arena_x;
            arena_w = other.arena_w;
            HPBar_XOFF = other.HPBar_XOFF;
            HPBar_YOFF = other.HPBar_YOFF;
            ShieldHB_idx = ShieldHB_IDX_HGH;
            MusicBattle_THEME = other.MusicBattle_THEME;
            MusicBattle_BODY = other.MusicBattle_BODY;
            MusicBattle_INTRO = other.MusicBattle_INTRO;
        }
        with (global.pc)
        {
            if (behavior == behavior_STAB_DOWN && vspd & 128)
            {
                vspd = (vspd << 1) & 255;
            }
        }
        hspd = (16 * facing_dir) & 255;
        behavior = 1;
        phase = 2;
        hp = 1;
        state = state_NORMAL;
    }
}
else if (!ocsH1(id) && phase == 2)
{
    phase = 3;
}
if (phase == 2 || phase == 3)
{
    if (Turn_timer)
    {
        Turn_timer--;
    }
    if (reboB && instance_exists(reboB) && reboB.state == state_DROP && reboB.timer == 1 && global.pc.state == global.pc.state_NORMAL && !global.pc.is_dead)
    {
        phase = 4;
    }
    else if (!instance_exists(ArenaGate))
    {
        phase = 4;
    }
}
if (phase == 4)
{
    g.pc_lock = 0;
    GOB_update_data_defeated(id);
    state = 0;
}
