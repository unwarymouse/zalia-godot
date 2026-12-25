if (!(argument0 & 255))
{
    return 0;
}
if (argument0 & 128)
{
    return -1;
}
return 1;
