switch (g.mod_RM_BRIGHTNESS_SYS)
{
    case 0:
        return p.pal_rm_dark_idx == -1 || f.items & 1;
        break;
    case 1:
        return g.rm_brightness >= g.RM_BRIGHTNESS_MAX;
        break;
    case 2:
        return g.rm_brightness >= g.RM_BRIGHTNESS_MAX;
        break;
}
return 0;
