if (g.rm_w < viewW() || g.view_lock_rm & 3)
{
    return g.rm_w_ - viewW_();
}
return 0;
