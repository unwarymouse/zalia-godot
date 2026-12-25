if (argument0 & 128)
{
    return 256 - (argument0 & 255);
}
return argument0 & 255;
