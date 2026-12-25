with (Spawner_FallingBlock)
{
    is_active = other.sub_state == other.SUB_STATE_SWITCH1;
}
with (BlckB)
{
    if (vspd && body_collide_body(id, other.id))
    {
        with (other.id)
        {
            damage_gob(id, max(hp, 0), 0);
            Kakusu_update_defeated();
        }
        exit;
    }
}
switch (sub_state)
{
    case SUB_STATE_SWITCH0:
        is_idle = 0;
        update_EF11();
        if (sub_state_timer)
        {
            sub_state_timer--;
            break;
        }
        GOB_update_2a();
        stun_timer = 0;
        hspd = 0;
        hp = ds_list_find_value(g.dl_HP, HP_IDX);
        if (cs & 32)
        {
            sub_state_timer = 512;
            sub_state = SUB_STATE_SWITCH1;
        }
        break;
    case SUB_STATE_SWITCH1:
        is_idle = 1;
        update_EF11();
        if (sub_state_timer)
        {
            sub_state_timer--;
            break;
        }
        sub_state_timer = 16;
        sub_state = SUB_STATE_SWITCH0;
        break;
}
