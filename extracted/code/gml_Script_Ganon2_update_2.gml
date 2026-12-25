with (global.pc)
{
    if (!ogr && !(attack_phase & 3))
    {
        attack_phase = 0;
        hspd = 0;
        PC_set_behavior(behavior_IDLE);
        g.pc_lock = 16777215;
    }
}
