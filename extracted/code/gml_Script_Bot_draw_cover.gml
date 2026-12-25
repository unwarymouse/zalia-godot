if (ver != 3)
{
    exit;
}
if (!Cover_state)
{
    exit;
}
if (Cover_SPR == 0 || !sprite_exists(Cover_SPR))
{
    switch (Cover_NUM)
    {
        case 1:
            var _TSIDX = max(0, ds_list_find_index(g.dl_tileset, g.ts_Natural1_HMS));
            _TSIDX = hex_str(_TSIDX);
            var _TSRC_BASE = 112;
            var _TSIDX_DATA = _TSIDX;
            var _TSRC_DATA = hex_str(_TSRC_BASE);
            var _RCOFF_DATA = "00";
            _TSIDX_DATA += _TSIDX;
            _TSRC_DATA += hex_str(_TSRC_BASE + 1);
            _RCOFF_DATA += "01";
            _TSIDX_DATA += _TSIDX;
            _TSRC_DATA += hex_str(_TSRC_BASE + 2);
            _RCOFF_DATA += "02";
            _TSIDX_DATA += _TSIDX;
            _TSRC_DATA += hex_str(_TSRC_BASE + 16);
            _RCOFF_DATA += "10";
            _TSIDX_DATA += _TSIDX;
            _TSRC_DATA += hex_str(_TSRC_BASE + 16 + 1);
            _RCOFF_DATA += "11";
            _TSIDX_DATA += _TSIDX;
            _TSRC_DATA += hex_str(_TSRC_BASE + 16 + 2);
            _RCOFF_DATA += "12";
            Cover_SPR = sprite_create_with_tiles(_TSIDX_DATA, _TSRC_DATA, _RCOFF_DATA);
            Cover_H = sprite_get_height(Cover_SPR);
            break;
    }
}
if (depth == Hide_DEPTH && !ogr)
{
    if (Cover_tmr)
    {
        Cover_tmr--;
    }
    else
    {
        switch (Cover_state)
        {
            case 1:
                Cover_state = 2;
                Cover_tmr = 16 + irandom(Cover_DUR1);
                Cover_xoff = sign_(irandom(1));
                Cover_xoff = 1;
                break;
            case 2:
                Cover_state = 1;
                Cover_tmr = Cover_DUR1 + irandom(Cover_DUR2);
                Cover_xoff = 0;
                break;
        }
    }
}
else
{
    Cover_tmr = 0;
    Cover_state = !!Cover_state;
}
if (Cover_state == 2 && !(g.counter1 & 3))
{
    Cover_xoff = !Cover_xoff;
}
var _x = Cover_X + Cover_xoff;
var _y = (Cover_YB - (Cover_H >> 1)) + Cover_yoff;
draw_sprite_(Cover_SPR, 0, _x, _y, Cover_PI);
