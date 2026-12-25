with (f)
{
    ds_map_set(dm_quests, "_Quest_Started", 0);
    ds_map_set(dm_quests, "_Quest_Puzzles_Set", 0);
    ds_map_set(dm_quests, "_Boulder_Circle_Complete", 0);
    ds_map_set(dm_quests, "_ErrorFriend", 0);
    ds_map_set(dm_quests, "_MidoChurch_Open", 0);
    ds_map_set(dm_quests, "_Scroblin_Open_Path", 0);
    ds_map_set(dm_quests, "_Zelda_Dialogue_State_Quest02", 0);
    ds_map_set(dm_quests, "_Talo_State", 0);
    ds_map_set(dm_quests, "_Malo_State", 0);
    ds_map_set(dm_challenges, object_get_name(Challenge_BlockConfiguration) + "01" + "_Complete", 0);
    ds_map_set(dm_challenges, object_get_name(Challenge_SwitchA) + "01" + "_Complete", 0);
    ds_map_set(dm_challenges, object_get_name(Challenge_SwitchB) + "01" + "_Complete", 0);
    if (!is_undefined(ds_map_find_value(g.dm_rm, "TriforceBarrier1_SceneName")))
    {
        ds_map_set(dm_quests, ds_map_find_value(g.dm_rm, "TriforceBarrier1_SceneName") + "_Barrier" + "_State", 0);
    }
    if (!is_undefined(ds_map_find_value(g.dm_rm, "CrystalBarrier1_SceneName")))
    {
        ds_map_set(dm_quests, ds_map_find_value(g.dm_rm, "CrystalBarrier1_SceneName") + "_Barrier" + "_State", 0);
    }
    var _i = val(ds_map_find_value(g.dm_spawn, "_Merchant_Count"));
    while (_i >= 1)
    {
        var _datakey = "_Merchant" + hex_str(_i);
        ds_map_set(dm_quests, _datakey + "01" + "_Paid", 0);
        ds_map_set(dm_quests, _datakey + "02" + "_Paid", 0);
        ds_map_set(dm_quests, _datakey + "03" + "_Paid", 0);
        _i--;
    }
}
