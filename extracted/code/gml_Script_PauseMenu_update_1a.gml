if ((state & 3) == state_SPELL && f.spells)
{
    if (!(f.spells & g.spell_selected))
    {
        for (var _i = 0; _i < g.SPELL_COUNT; _i++)
        {
            g.spell_selected = 1 << _i;
            if (g.spell_selected & f.spells)
            {
                break;
            }
        }
    }
    if (f.spells & g.spell_selected)
    {
        g.spell_ready = g.spell_selected;
    }
    else
    {
        g.spell_ready = 0;
    }
}
if ((state & 3) == state_MAP && g.dungeon_num)
{
    dungeon_clms_visited = (dungeon_vis_rgt - dungeon_vis_lft) + 1;
    dungeon_rows_visited = (dungeon_vis_btm - dungeon_vis_top) + 1;
    map_clm_off = MapPaper_CLMS >> 1;
    map_clm_off -= (dungeon_clms >> 1);
    if (dungeon_clms > MapDungeon_CLMS)
    {
        var _PC_CLM_OFF = (dungeon_clms >> 1) - ((dngn_map_pc_rc >> 0) & 255);
        map_clm_off += _PC_CLM_OFF;
        var _low = MapDungeon_CLMS - (dungeon_clms + MapDungeon_PAD1);
        var _high = MapDungeon_PAD1;
        map_clm_off = clamp(map_clm_off, _low, _high);
        if (dungeon_clms_visited <= MapDungeon_CLMS)
        {
            _low = -dungeon_vis_lft + MapDungeon_PAD1;
            _high = MapDungeon_CLMS - (dungeon_vis_rgt + MapDungeon_PAD1 + 1);
            map_clm_off = clamp(map_clm_off, _low, _high);
        }
    }
    map_row_off = MapPaper_ROWS >> 1;
    map_row_off -= (dungeon_rows >> 1);
    if (dungeon_rows > MapDungeon_ROWS)
    {
        var _PC_ROW_OFF = (dungeon_rows >> 1) - ((dngn_map_pc_rc >> 8) & 255);
        map_row_off += _PC_ROW_OFF;
        var _low = MapDungeon_ROWS - (dungeon_rows + MapDungeon_PAD1);
        var _high = MapDungeon_PAD1;
        map_row_off = clamp(map_row_off, _low, _high);
        if (dungeon_rows_visited <= MapDungeon_ROWS)
        {
            _low = -dungeon_vis_top + MapDungeon_PAD1;
            _high = MapDungeon_ROWS - (dungeon_vis_btm + MapDungeon_PAD1 + 1);
            map_row_off = clamp(map_row_off, _low, _high);
        }
    }
}
