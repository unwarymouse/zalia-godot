if (!g.view_lock_boss)
{
    Boss_update_start();
}
if (g.view_lock_boss && !pending_death)
{
    return 1;
}
if (pending_death)
{
    Boss_update_end();
}
return 0;
