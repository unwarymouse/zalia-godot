argument0 &= 4294967295;
if (argument0 == 0)
{
    return 0;
}
for (var _bit_num = 1; argument0 > 0; _bit_num++)
{
    if (argument0 & 1)
    {
        return _bit_num;
    }
    argument0 = argument0 >> 1;
}
return 0;
