g.dialogue_source = id;
g.gui_state = g.gui_state_DIALOGUE1;
g.pc_lock = 16777215;
g.dialogue_started_this_frame = 1;
with (global.pc)
{
    attack_phase = 0;
    PC_set_behavior(behavior_IDLE);
    solid_clip_correction(0);
}
is_talking = 1;
talked_to_count++;
if (g.mod_HEAL_NPC_DELAY1 && object_index == NPC_4)
{
    timer_a1 = 6;
}
