if (ver == 2)
{
    if (!val(ds_map_find_value(f.dm_quests, "_Zelda_Dialogue_State_Quest02")) && !is_undefined(Item_ITEM_ID) && item_acquired(Item_ITEM_ID))
    {
        ds_map_set(f.dm_quests, "_Zelda_Dialogue_State_Quest02", 1);
    }
    if (!val(ds_map_find_value(f.dm_quests, "_Zelda_Dialogue_State_Quest02")))
    {
        set_xy(global.pc, g.rm_w_ - abs(x - g.rm_w_), y);
    }
    if (val(ds_map_find_value(f.dm_quests, "_Zelda_Dialogue_State_Quest02")))
    {
        dialogue_ver = "01";
    }
    else
    {
        dialogue_ver = "02";
    }
    NPC_update_3(global.pc.x, global.pc.y);
    if (NPC_update_1())
    {
        Zelda_update_talk_sound();
        exit;
    }
    update_EF11();
    if (!(g.counter1 & 63))
    {
        facing_dir = dir_to_pc_(id);
    }
    counter = 0;
    NPC_update_2();
}
else
{
    update_EF11();
}
switch (sub_state)
{
    case SUB_STATE_IDLE:
        break;
    case SUB_STATE_SLEP:
        update_body_hb_1a();
        if (state == state_NORMAL && global.pc.SwordHB_collidable && global.pc.attack_bits & 4 && collide_pc_sword(BodyHB_xl, BodyHB_yt, BodyHB_w, BodyHB_h) && !(cs & 32))
        {
            cs |= 32;
            PC_set_bounce();
        }
        else
        {
            cs &= -33;
        }
        break;
    case SUB_STATE_WAKE:
        break;
    case SUB_STATE_TALK1:
        break;
    case SUB_STATE_TALK2:
        break;
    case SUB_STATE_KISS:
        break;
}
