can_draw_self = 1;
palidx_base = palidx_def;
palidx_base += p.PI_LIT1;
palidx = palidx_base;
if (disintegrate_counter & 8)
{
    GO_set_sprite(id, 362);
}
else
{
    GO_set_sprite(id, 361);
}
