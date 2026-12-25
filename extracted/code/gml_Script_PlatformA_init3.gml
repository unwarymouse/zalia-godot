switch (ver)
{
    case 1:
        csTop1_xoff = 4;
        csTop1_yoff = -1;
        csTop2_xoff = ww - csTop1_xoff - 1;
        csTop2_yoff = csTop1_yoff;
        csBtm1_xoff = csTop1_xoff;
        csBtm1_yoff = hh - csTop1_yoff - 1;
        csBtm2_xoff = csTop2_xoff;
        csBtm2_yoff = csBtm1_yoff;
        csLft1_xoff = -1;
        csLft1_yoff = 2;
        csLft2_xoff = csLft1_xoff;
        csLft2_yoff = csRgt2_yoff;
        csRgt1_xoff = ww - csLft1_xoff - 1;
        csRgt1_yoff = csLft1_yoff;
        csRgt2_xoff = csRgt1_xoff;
        csRgt2_yoff = hh - csRgt1_yoff - 1;
        break;
    case 2:
        break;
}
