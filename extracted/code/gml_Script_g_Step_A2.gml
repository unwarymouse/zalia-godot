set_go_can_draw_self(0);
if (PC_update_death())
{
    exit;
}
update_cast_spell();
update_spell_effects();
update_stat_restore();
update_xp();
with (p)
{
    update_Pallete_1a();
}
update_Platforms();
update_low_hp_sound();
with (global.pc)
{
    PC_update_1();
    if (!is_undefined(colliding_elevator) && instance_exists(colliding_elevator))
    {
        g.pc_lock &= ~colliding_elevator.pc_lock_bits;
    }
    colliding_elevator = -4;
    colliding_locked_door = 0;
}
global.pc.x_change1 = global.pc.x_change;
global.pc.y_change1 = global.pc.y_change;
update_view_1();
with (global.pc)
{
    PC_update_hitboxes_1a();
}
update_pc_proj_2a();
if (global.pc.state)
{
    with (go_mgr)
    {
        update_GameObjectMgr();
    }
}
global.pc.x_change2 = global.pc.x_change;
global.pc.y_change2 = global.pc.y_change;
if (global.pc.x_change != 0 || global.pc.y_change != 0)
{
    update_view_1();
}
update_NIAO();
update_pc_proj_1a();
update_pc_proj();
with (BurnableMgr)
{
    BurnableMgr_update();
}
update_tile_anims();
with (global.pc)
{
    PC_update_2();
}
