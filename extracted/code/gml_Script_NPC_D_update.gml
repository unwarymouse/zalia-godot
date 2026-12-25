hspd = 0;
NPC_update_1();
if (!is_talking)
{
    Merchant_update_1();
    if (sub_state == SUB_STATE_IDLE1 || sub_state == SUB_STATE_IDLE2)
    {
        NPC_update_2();
    }
}
switch (sub_state)
{
    case SUB_STATE_IDLE1:
        if (timer)
        {
            break;
        }
        if (is_talking && g.dialogue_source == id)
        {
            var _DECLINED_COUNT = val(ds_map_find_value(f.dm_quests, OfferDeclined_DATAKEY + "_Count"));
            if (Bargaining_ENABLED && _DECLINED_COUNT >= 8)
            {
                dialogue_ver = "E";
                Product1_cost = Product1_COST2;
            }
            else if (Bargaining_ENABLED && _DECLINED_COUNT >= 16)
            {
                dialogue_ver = "F";
                Product1_cost = Product1_COST3;
            }
            else if (val(ds_map_find_value(global.dm_save_file_settings, "_Randomize_Item_Locations")))
            {
                dialogue_ver = "D";
                Product1_cost = Product1_COST;
            }
            else
            {
                dialogue_ver = "A";
                Product1_cost = Product1_COST;
            }
            if (!val(ds_map_find_value(f.dm_quests, Paid_DATAKEY)))
            {
                var _dk = dialogue_datakey + dialogue_ver;
                var _dialogue = ds_map_find_value(g.DIALOGUE_WINDOW.dm_dialogue, _dk + dialogue_ver);
                if (!is_undefined(_dialogue))
                {
                    ds_map_set(g.DIALOGUE_WINDOW.dm_dialogue, _dk, _dialogue);
                }
                _dialogue = ds_map_find_value(g.DIALOGUE_WINDOW.dm_dialogue, _dk);
                if (!is_undefined(_dialogue))
                {
                    var _POS = string_pos("-P", _dialogue);
                    if (_POS)
                    {
                        _dialogue = string_insert(string(Product1_cost), _dialogue, _POS);
                        ds_map_set(g.DIALOGUE_WINDOW.dm_dialogue, _dk, _dialogue);
                    }
                }
                g.gui_state = g.gui_state_DIALOGUE3;
                timer = 0;
                sub_state = SUB_STATE_OFFER;
            }
            else
            {
                timer = 0;
                sub_state = SUB_STATE_IDLE2;
            }
        }
        break;
    case SUB_STATE_OFFER:
        if (timer)
        {
            break;
        }
        if (g.gui_state != g.gui_state_NONE)
        {
            break;
        }
        if (g.DIALOGUE_WINDOW.cursor_option == Input.L)
        {
            if (f.xp >= Product1_cost)
            {
                f.xpDrain += Product1_cost;
                g.pc_lock = 16777215;
                ds_map_set(f.dm_quests, Paid_DATAKEY, 1);
                with (LoDoA)
                {
                    counter = -1;
                }
                timer = 0;
                sub_state = SUB_STATE_UNLOCK;
            }
            else
            {
                NPC_activate_dialogue();
                dialogue_ver = "B";
                timer = 0;
                sub_state = SUB_STATE_LOWP;
            }
        }
        else
        {
            ds_map_set(f.dm_quests, OfferDeclined_DATAKEY + "_Count", val(ds_map_find_value(f.dm_quests, OfferDeclined_DATAKEY + "_Count")) + 1);
            g.pc_lock = 0;
            timer = 0;
            sub_state = SUB_STATE_IDLE1;
        }
        break;
    case SUB_STATE_LOWP:
        if (timer)
        {
            break;
        }
        dialogue_ver = "B";
        if (g.gui_state != g.gui_state_NONE)
        {
            break;
        }
        g.pc_lock = 0;
        timer = 0;
        sub_state = SUB_STATE_IDLE1;
        break;
    case SUB_STATE_UNLOCK:
        if (timer)
        {
            break;
        }
        if (instance_exists(LoDoA))
        {
            break;
        }
        g.pc_lock = 0;
        timer = 0;
        sub_state = SUB_STATE_IDLE2;
        break;
    case SUB_STATE_IDLE2:
        if (timer)
        {
            break;
        }
        dialogue_ver = "C";
        break;
}
