x_prev = x;
y_prev = y;
x_scale_prev = xScale;
SwordHB2_colliding = -4;
SwordHB2_collidable = 0;
SwordHB2_can_draw = 0;
is_fairy = pc_is_fairy();
is_cucco = pc_is_cucco();
if (TransformHumanClipCorrect_timer)
{
    TransformHumanClipCorrect_timer--;
    if (!TransformHumanClipCorrect_timer && !is_cucco)
    {
        cast_spell(8);
    }
}
PC_update_1a();
hspd_impel = 0;
if (RescueFairy_sprite)
{
    aud_play_fairy1();
}
if (state == state_SPAWN)
{
    PC_spawn();
    exit;
}
if (state == state_DROWN)
{
    var _x = x;
    var _y = y + 1;
    PC_set_behavior(behavior_DAMAGE);
    if (yt >= (DrownLiquid_y + 16) || yt >= (viewYB() - 24))
    {
        if (f.items & 256 && f.hp)
        {
            var _X_PREV = x;
            var _Y_PREV = y;
            var _INV_DUR = 2;
            if (RescueDropOff_solid_inst != -4)
            {
                if (instance_exists(RescueDropOff_solid_inst))
                {
                    _x = RescueDropOff_solid_inst.xl + (((RescueDropOff_rc >> 0) & 255) << 3);
                    _x = clamp(_x, RescueDropOff_solid_inst.xl + 8, RescueDropOff_solid_inst.xr - 8);
                    _y = RescueDropOff_solid_inst.yt - hh_;
                    hspd = 0;
                    vspd = 0;
                    iframes_timer = _INV_DUR;
                    Rescue_x_start = _X_PREV;
                    Rescue_y_start = _Y_PREV;
                    Rescue_x_end = _x;
                    Rescue_y_end = _y;
                    Rescue_x_time = 0;
                    Rescue_y_time = 0;
                    set_xy(id, Rescue_x_start, Rescue_y_start);
                    state = state_RESCUE;
                    exit;
                }
            }
            else if (RescueDropOff_rc + 1)
            {
                _x = ((RescueDropOff_rc >> 0) & 255) << 3;
                _x = (_x >> 3) << 3;
                _y = (((RescueDropOff_rc >> 8) & 255) << 3) - hh_;
                _y = (_y >> 3) << 3;
                set_xy(id, _x, _y);
                if (!is_undefined(RescueDropOff_elevator) && instance_exists(RescueDropOff_elevator))
                {
                    set_xy(RescueDropOff_elevator, RescueDropOff_elevator.x, y);
                    set_xy(id, RescueDropOff_elevator.x, y);
                }
                else
                {
                    if (!collide_solid_grid(x - 7, yb))
                    {
                        set_xy(id, x + 8, y);
                    }
                    if (!collide_solid_grid(x + 7, yb))
                    {
                        set_xy(id, x - 8, y);
                    }
                    if (collide_solid_grid(x - 7, yt + csLft2_yoff))
                    {
                        set_xy(id, x + 8, y);
                    }
                    if (collide_solid_grid(x + 7, yt + csRgt2_yoff))
                    {
                        set_xy(id, x - 8, y);
                    }
                }
                RescueDropOff_rc = ((yb >> 3) << 8) | (x >> 3);
                hspd = 0;
                vspd = 0;
                iframes_timer = _INV_DUR;
                Rescue_x_start = _X_PREV;
                Rescue_y_start = _Y_PREV;
                Rescue_x_end = x;
                Rescue_y_end = y;
                Rescue_x_time = 0;
                Rescue_y_time = 0;
                set_xy(id, Rescue_x_start, Rescue_y_start);
                state = state_RESCUE;
                exit;
            }
            else
            {
                if (g.view_lock & 3)
                {
                    _x = clamp(spawn_xl, viewXL(), viewXR() - ww);
                }
                else
                {
                    _x = spawn_xl;
                }
                _x = (_x >> 3) << 3;
                _x += sprite_index_xoff;
                if (g.view_lock & 12)
                {
                    _y = clamp(spawn_yt, viewYT(), viewYB() - hh - 8);
                }
                else
                {
                    _y = spawn_yt;
                }
                _y = (_y >> 3) << 3;
                _y += sprite_index_yoff;
                hspd = 0;
                vspd = 0;
                iframes_timer = _INV_DUR;
                Rescue_x_start = _X_PREV;
                Rescue_y_start = _Y_PREV;
                Rescue_x_end = _x;
                Rescue_y_end = _y;
                Rescue_x_time = 0;
                Rescue_y_time = 0;
                set_xy(id, Rescue_x_start, Rescue_y_start);
                state = state_RESCUE;
                exit;
            }
        }
        else
        {
            is_dead = 1;
        }
    }
    PC_update_2a();
    PC_update_1e();
    set_xy(id, _x, _y);
    exit;
}
if (state == state_RESCUE)
{
    var _X_PREV = x;
    var _Y_PREV = y;
    iframes_timer = 2;
    if (RescueDropOff_solid_inst != -4 && instance_exists(RescueDropOff_solid_inst))
    {
        Rescue_x_end = RescueDropOff_solid_inst.xl + (((RescueDropOff_rc >> 0) & 255) << 3);
        Rescue_x_end = clamp(Rescue_x_end, RescueDropOff_solid_inst.xl + 8, RescueDropOff_solid_inst.xr - 8);
        Rescue_y_end = RescueDropOff_solid_inst.yt - hh_;
    }
    Rescue_x_dist = Rescue_x_end - Rescue_x_start;
    Rescue_y_dist = Rescue_y_end - Rescue_y_start;
    Rescue_x_duration = clamp(floor(abs(Rescue_x_dist) / Rescue_DIST2), Rescue_duration_MIN, Rescue_duration_MAX);
    Rescue_y_duration = clamp(floor(abs(Rescue_y_dist) / Rescue_DIST2), Rescue_duration_MIN, Rescue_duration_MAX);
    Rescue_x_duration = max(Rescue_x_duration, Rescue_y_duration);
    Rescue_y_duration = floor(Rescue_x_duration * 0.9);
    if (Rescue_x_time < Rescue_x_duration || Rescue_y_time < Rescue_y_duration)
    {
        if (Rescue_x_time < Rescue_x_duration)
        {
            var _X = floor(ease_in_out(Rescue_x_start, Rescue_x_dist, Rescue_x_time, Rescue_x_duration));
            set_xy(id, _X, y);
            x_change += (x - _X_PREV);
            Rescue_x_time++;
        }
        if (Rescue_y_time < Rescue_y_duration)
        {
            var _Y = floor(ease_in_out(Rescue_y_start, Rescue_y_dist, Rescue_y_time, Rescue_y_duration));
            set_xy(id, x, _Y);
            y_change += (y - _Y_PREV);
            Rescue_y_time++;
        }
    }
    else
    {
        set_xy(id, Rescue_x_end, Rescue_y_end);
        x_change += (x - _X_PREV);
        y_change += (y - _Y_PREV);
        Rescue_x_start = 0;
        Rescue_y_start = 0;
        Rescue_x_end = 0;
        Rescue_y_end = 0;
        Rescue_x_dist = 0;
        Rescue_y_dist = 0;
        Rescue_x_duration = 0;
        Rescue_y_duration = 0;
        Rescue_x_time = 0;
        Rescue_y_time = 0;
        PC_set_behavior(behavior_IDLE);
        state = state_NORMAL;
    }
    exit;
}
if (state != state_NORMAL)
{
    exit;
}
if (pipe_sink_timer)
{
    pipe_sink_timer--;
    if (pipe_sink_timer)
    {
        set_xy(id, x, y + 1);
        PC_set_behavior(behavior_CROUCH);
        depth = g.TILE_DEPTH_MAX_BACK + 8;
        PC_update_2a();
    }
    PC_update_hitboxes_1a();
    PC_update_1e();
    exit;
}
if (g.pc_lock == 16777215)
{
    if (WalkTo_active)
    {
        walk_pc_to_x(WalkTo_x, WalkTo_hspd_max);
    }
    PC_update_1d();
    PC_update_hitboxes_1a();
    PC_update_1e();
    exit;
}
else
{
    WalkTo_active = 0;
}
if (f.items & 256)
{
    if (!is_undefined(colliding_elevator) && instance_exists(colliding_elevator))
    {
        if (RescueDropOff_elevator != colliding_elevator || !(RescueDropOff_rc + 1) || (RescueDropOff_rc & 255) != (colliding_elevator.x >> 3))
        {
            var _clm = clamp(colliding_elevator.x >> 3, ((cam_xl_min() + ww_) >> 3) + 1, ((cam_xr_max() - ww_) >> 3) - 1);
            var _row = clamp(yb >> 3, ((cam_yt_min() + hh) >> 3) + 2, (cam_yb_max() >> 3) - 2);
            RescueDropOff_rc = (_row << 8) | _clm;
        }
        RescueDropOff_elevator = colliding_elevator;
    }
    else
    {
        RescueDropOff_elevator = -4;
        if (!ogr)
        {
            var _C1 = collide_solid_grid(csBtm1X, csBtm1Y);
            var _C2 = collide_solid_grid(csBtm2X, csBtm2Y);
            if (_C1 || _C2)
            {
                var _CLMS1 = ds_grid_width(g.dg_RmTile_Break_def);
                var _ROWS1 = ds_grid_height(g.dg_RmTile_Break_def);
                var _CLMS2 = ds_grid_width(g.dg_RmTile_TempSolid);
                var _ROWS2 = ds_grid_height(g.dg_RmTile_TempSolid);
                var _clm = csBtm1X >> 3;
                var _row = csBtm1Y >> 3;
                var _clm2 = csBtm2X >> 3;
                var _row2 = csBtm2Y >> 3;
                if (!isVal(ds_grid_get(g.dg_RmTile_Break_def, clamp(_clm, 0, _CLMS1), clamp(_row, 0, _ROWS1)) & 255, 160, 163, 168, 171) && !isVal(ds_grid_get(g.dg_RmTile_Break_def, clamp(_clm2, 0, _CLMS1), clamp(_row2, 0, _ROWS1)) & 255, 160, 163, 168, 171) && !ds_grid_get(g.dg_RmTile_TempSolid, clamp(_clm, 0, _CLMS2), clamp(_row, 0, _ROWS2)) & 255 && !ds_grid_get(g.dg_RmTile_TempSolid, clamp(_clm2, 0, _CLMS2), clamp(_row2, 0, _ROWS2)) & 255)
                {
                    if (_C1 && _C2)
                    {
                        _clm = x >> 3;
                    }
                    else if (_C1)
                    {
                        _clm = csBtm1X >> 3;
                    }
                    else
                    {
                        _clm = csBtm2X >> 3;
                    }
                    _clm = clamp(_clm, ((cam_xl_min() + ww_) >> 3) + 1, ((cam_xr_max() - ww_) >> 3) - 1);
                    _row = clamp(yb >> 3, ((cam_yt_min() + hh) >> 3) + 0, (cam_yb_max() >> 3) - 1);
                    RescueDropOff_rc = (_row << 8) | _clm;
                }
                RescueDropOff_solid_inst = -4;
            }
            else if (!is_undefined(cs_btm_inst) && instance_exists(cs_btm_inst) && cs_btm_inst.solid_type)
            {
                RescueDropOff_solid_inst = cs_btm_inst;
                var _clm = clamp(x >> 3, (cs_btm_inst.xl >> 3) + 1, (cs_btm_inst.xr >> 3) - 1);
                _clm -= (cs_btm_inst.xl >> 3);
                var _row = csBtm1Y >> 3;
                RescueDropOff_rc = (_row << 8) | _clm;
            }
        }
    }
    if (g.view_lock_boss)
    {
        if (RescueDropOff_rc < 0)
        {
            _clm = g.rm_w_ >> 3;
            _row = viewYC() >> 3;
            with (Boss)
            {
                _clm = arena_x >> 3;
            }
        }
        else
        {
            _clm = (RescueDropOff_rc >> 0) & 255;
            _row = (RescueDropOff_rc >> 8) & 255;
        }
        with (Boss)
        {
            _clm = clamp(_clm, ((arena_xl + other.ww_) >> 3) + 1, ((arena_xr - other.ww_) >> 3) - 1);
        }
        var _clm = clamp(_clm, ((cam_xl_min() + ww_) >> 3) + 1, ((cam_xr_max() - ww_) >> 3) - 1);
        var _row = clamp(_row, ((cam_yt_min() + hh) >> 3) + 0, (cam_yb_max() >> 3) - 1);
        RescueDropOff_rc = (_row << 8) | _clm;
    }
}
else
{
    RescueDropOff_rc = -1;
    RescueDropOff_elevator = -4;
    RescueDropOff_solid_inst = -4;
}
if (HoldItem_timer && !is_fairy)
{
    if (g.mod_SKIP_HOLD_ITEM)
    {
        HoldItem_timer = 0;
    }
    else
    {
        PC_update_hold_item();
        exit;
    }
}
if (is_cucco && !g.EnterRoom_control_timer)
{
    Input.hHeld = Input.heldH;
    Input.vHeld = Input.heldV;
    Input.cPres = Input.pressedC;
    Input.dHeld = Input.Down_held != 0;
    if (Input.hHeld == Input.R)
    {
        xScale = 1;
    }
    else if (Input.hHeld == Input.L)
    {
        xScale = -1;
    }
    PC_update_stab_frenzy_1();
    Cucco_crouching_state = 0;
    var _C1 = Input.dHeld && !ogr && cs & 4 && (!Disguise_enabled || global.Halloween1_enabled);
    var _C2 = cs & 4 && cs & 8 && (!Disguise_enabled || global.Halloween1_enabled);
    if (_C1 || _C2)
    {
        if (g.DevDash_state == 2)
        {
            hspd_max = Cucco_HSPD_MAX2_DASH;
        }
        else
        {
            hspd_max = Cucco_HSPD_MAX2;
        }
    }
    else if (g.DevDash_state == 2)
    {
        hspd_max = Cucco_HSPD_MAX1_DASH;
    }
    else
    {
        hspd_max = Cucco_HSPD_MAX1;
    }
    if (_C1 || _C2)
    {
        cs_off_idx = Cucco_CS_OFF_IDX2;
    }
    if (_C1 || _C2)
    {
        Cucco_crouching_state = 1 + ((_C1 && hspd) || _C2);
    }
    else
    {
        Cucco_crouching_state = 0;
    }
    if (stun_timer)
    {
        PC_update_vertical();
        if (!(cs & 3))
        {
            PC_update_1b();
            PC_update_walk();
        }
        PC_set_behavior(behavior_DAMAGE);
        PC_update_1d();
        PC_update_hitboxes_1a();
        PC_update_1e();
        StabFrenzy_charge_counter = 0;
    }
    else
    {
        PC_update_attack_1();
        PC_update_horizontal();
        if (_C1 || _C2)
        {
            PC_set_behavior(behavior_CROUCH);
        }
        PC_update_vertical();
        PC_update_attack_2();
        if (attack_phase > 2)
        {
            attack_phase = 0;
        }
        PC_update_1d();
        PC_update_hitboxes_1a();
        PC_cucco_fury_update();
        PC_update_1e();
    }
    exit;
}
if (is_fairy)
{
    aud_play_fairy1();
    Input.vHeld = Input.heldV;
    hspd = 0;
    xScale = 1;
    SwordHB_collidable = 0;
    HoldItem_timer = 0;
    if (Input.heldHV && !(Input.heldHV & colliding_locked_door))
    {
        hspd_impel = bit_dir(Input.heldH);
        vspd_impel = bit_dir(Input.heldV);
        if (Input.heldH)
        {
            hspd_dir = hspd_impel;
        }
        if (Input.heldV)
        {
            vspd_dir = vspd_impel;
        }
        hspd = (HSPD_FAIRY * hspd_impel) & 255;
        vspd = (VSPD_FAIRY * vspd_impel) & 255;
        PC_update_1c();
        var _cs = cs;
        if ((y - 8) <= viewYT() && !is_undefined(colliding_elevator) && instance_exists(colliding_elevator))
        {
            _cs |= 8;
        }
        if (!(_cs & Input.held))
        {
            PC_update_1b();
            if (is_undefined(colliding_elevator) || !instance_exists(colliding_elevator))
            {
                updateY();
            }
        }
    }
    updateCSPoints();
    BodyHB_can_draw = 1;
    PC_update_body_offsets();
    update_body_hb();
    PC_update_1e();
    exit;
}
if (stun_timer)
{
    PC_update_vertical();
    if (!(cs & 3))
    {
        PC_update_1b();
        PC_update_walk();
    }
    PC_set_behavior(behavior_DAMAGE);
    PC_update_1d();
    PC_update_hitboxes_1a();
    PC_update_1e();
    StabFrenzy_charge_counter = 0;
    exit;
}
if (g.EnterRoom_control_timer)
{
    if (is_undefined(colliding_elevator) || !instance_exists(colliding_elevator))
    {
        hspd = (16 * -sign_(x > g.rm_w_)) & 255;
        hspd_impel = byte_dir(hspd);
        if (!(cs & 3) || !ocsH3(id))
        {
            PC_update_1b();
        }
        PC_update_walk();
    }
    PC_update_vertical();
    PC_update_1d();
    PC_update_hitboxes_1a();
    PC_update_1e();
    exit;
}
Input.hHeld = Input.heldH;
Input.vHeld = Input.heldV;
Input.cPres = Input.pressedC;
Input.dHeld = Input.Down_held != 0;
if (Input.hHeld == Input.R)
{
    xScale = 1;
}
else if (Input.hHeld == Input.L)
{
    xScale = -1;
}
if (attack_phase == 4)
{
    var _INPUTS;
    if (g.mod_StabFrenzy && StabFrenzy_charge_counter > 128 && Input.Attack_held)
    {
        _INPUTS = Input.A | Input.D;
    }
    else
    {
        _INPUTS = Input.A | Input.R | Input.L | Input.D;
    }
    if (Input.held & _INPUTS)
    {
        attack_phase = 0;
        if (!ogr)
        {
            hspd = 0;
        }
    }
}
PC_update_stab_frenzy_1();
PC_update_attack_1();
PC_update_horizontal();
PC_update_vertical();
PC_update_attack_2();
PC_update_1d();
PC_update_hitboxes_1a();
PC_update_1e();
