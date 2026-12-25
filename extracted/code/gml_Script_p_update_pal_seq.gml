if (0 && g.dungeon_num)
{
    if (g.counter1 & 64 && !(g.counter1 & 15))
    {
        pal_seq_idx2 = (g.counter1 >> 4) & 3;
        if (g.counter1 & 128)
        {
            pal_seq_idx2 ^= 3;
        }
        var _PAL = ds_grid_get(dg_pal_seq, 1, pal_seq_idx2);
        var _POS = PAL_POS_BGR1;
        change_pal(strReplaceAt(p.pal_rm_new, _POS, string_length(_PAL), _PAL));
    }
}
