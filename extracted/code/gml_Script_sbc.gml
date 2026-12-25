argument[0] &= 255;
argument[1] &= 255;
argument[1] ^= 255;
if (argument_count > 2)
{
    return (argument[0] + argument[1] + (argument[2] > 0)) & 255;
}
return (argument[0] + argument[1]) & 255;
