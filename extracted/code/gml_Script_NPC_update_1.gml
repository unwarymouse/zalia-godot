if (is_talking)
{
    if (g.dialogue_source != id)
    {
        is_talking = 0;
    }
    else
    {
        facing_dir = dir_to_pc(id);
        global.pc.xScale = -facing_dir;
        update_EF11();
        return 1;
    }
}
return 0;
