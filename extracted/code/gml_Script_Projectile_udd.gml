GO_udp_1();
palidx_base = palidx_def;
if (!is_undefined(scr_udp))
{
    script_execute(scr_udp);
}
update_draw_xy();
if (rm_pal_qual_lit() || GO_pal_qual_lit())
{
    palidx_base += p.PI_LIT1;
}
else
{
    if (!(g.counter1 & 3) && !is_ancestor(object_index, 242))
    {
        palidx_base = global.PI_BGR2;
    }
    palidx_base += p.PI_DRK1;
}
if (isProjSprAdjFrame())
{
    palidx_base = global.PI_PC1;
    if (rm_pal_qual_lit() || is_ancestor_(object_index, 236, 237, 238, 239))
    {
        xScale = facing_dir;
        yScale = 1;
    }
}
else if (reflected && !(g.counter1 & 2))
{
    palidx_base = global.PI_PC1;
}
palidx = palidx_base;
