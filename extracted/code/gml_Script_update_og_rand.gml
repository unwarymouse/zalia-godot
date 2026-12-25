if (!RandomOG_started)
{
    if (global.pc.state)
    {
        RandomOG_started = 1;
        ds_list_set(dl_RandomOG, 0, RandomOG_START_VAL);
    }
    exit;
}
var _num1 = ds_list_find_value(dl_RandomOG, 0) & 2;
var _num2 = ds_list_find_value(dl_RandomOG, 1) & 2;
var _carry = (_num1 ^ _num2) << 6;
for (var _i = 0; _i < dl_RandomOG_SIZE; _i++)
{
    _num1 = (ds_list_find_value(dl_RandomOG, _i) >> 1) | _carry;
    _carry = (ds_list_find_value(dl_RandomOG, _i) & 1) << 7;
    ds_list_set(dl_RandomOG, _i, _num1);
}
