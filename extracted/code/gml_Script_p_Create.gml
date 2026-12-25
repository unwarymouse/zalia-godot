var _START_TIME = current_time;
repeat (1)
{
    show_debug_message("");
}
show_debug_message("p_Create() START");
if (global.use_pal_swap)
{
    pal_swap_init_system(0);
}
p_init();
show_debug_message("p_Create() END. " + string(current_time - _START_TIME));
repeat (1)
{
    show_debug_message("");
}
