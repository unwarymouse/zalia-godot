if (RandoHint_hint_num && !is_undefined(ds_map_find_value(g.dm_RandoHintsRecorder, "_Hint" + hex_str(RandoHint_hint_num) + "_Dialogue")))
{
    RandoHint_hint_num = 0;
}
