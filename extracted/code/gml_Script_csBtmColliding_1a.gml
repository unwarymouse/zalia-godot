var _VAL = 0;
update_cs_btm_inst();
if (!is_undefined(cs_btm_inst) && instance_exists(cs_btm_inst) && cs_btm_inst.solid_type)
{
    _VAL = cs_btm_inst.solid_type;
    if (_VAL & 1)
    {
        return _VAL;
    }
    if (_VAL & 2 && csBtm_qual_oneway(id, (csBtm1Y - (cs_btm_inst.yt & 7)) & 7))
    {
        return _VAL;
    }
}
if (_VAL == 0)
{
    _VAL = csBtmColliding();
}
if (_VAL == 0)
{
    return 0;
}
if (_VAL & 1)
{
    return _VAL;
}
if (_VAL & 2 && csBtm_qual_oneway(id, csBtm1Y & 7))
{
    return _VAL;
}
return 0;
