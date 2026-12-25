csTop1_xoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 0);
csTop1_yoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 1);
csTop2_xoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 2);
csTop2_yoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 3);
csBtm1_xoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 4);
csBtm1_yoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 5);
csBtm2_xoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 6);
csBtm2_yoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 7);
csRgt1_xoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 8);
csRgt1_yoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 9);
csRgt2_xoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 10);
csRgt2_yoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 11);
csLft1_xoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 12);
csLft1_yoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 13);
csLft2_xoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 14);
csLft2_yoff = ds_grid_get(g.dg_CS_OFF, cs_off_idx, 15);
if (id == global.pc)
{
    cp1_xoff = 7;
    if (pc_is_cucco())
    {
        cp1_yoff = hh;
    }
    else if (pc_is_fairy())
    {
        cp1_yoff = 23;
    }
    else
    {
        cp1_yoff = hh;
    }
    cp2_xoff = cp1_xoff;
    cp2_yoff = 0;
}
