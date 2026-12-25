timer_b--;
if (timer_b < 0)
{
    timer_b = timer_b_DURATION1;
    if (timer_b1)
    {
        timer_b1--;
    }
    if (global.pc.iframes_timer)
    {
        global.pc.iframes_timer--;
    }
    if (global.OVERWORLD.enc_spawn_timer)
    {
        global.OVERWORLD.enc_spawn_timer--;
    }
    if (room_type == "C")
    {
        var _i = ds_grid_width(global.OVERWORLD.dg_enc_inst) - 1;
        while (_i >= 0)
        {
            if (ds_grid_get(global.OVERWORLD.dg_enc_inst, _i, global.OVERWORLD.ENC_INST_TMR_IDX))
            {
                ds_grid_set_post(global.OVERWORLD.dg_enc_inst, _i, global.OVERWORLD.ENC_INST_TMR_IDX, ds_grid_get(global.OVERWORLD.dg_enc_inst, _i, global.OVERWORLD.ENC_INST_TMR_IDX) - 1);
            }
            _i--;
        }
    }
}
if (boss_stun_timer)
{
    boss_stun_timer--;
}
if (global.pc.stun_timer)
{
    global.pc.stun_timer--;
}
if (global.pc.attack_timer)
{
    global.pc.attack_timer--;
}
if (EnterRoom_control_timer)
{
    EnterRoom_control_timer--;
}
if (control1_timer)
{
    control1_timer--;
}
if (WalkAnim_timer)
{
    WalkAnim_timer--;
}
counter1 = (counter1 + 1) & 255;
timer_a1 = (timer_a1 + 1) & 4294967295;
timer_a2 += !(counter1 & 255);
timer_a3 += !(counter1 & 63);
