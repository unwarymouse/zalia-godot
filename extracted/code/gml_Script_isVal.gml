if (argument_count < 2)
{
    return 0;
}
for (var _i = 1; _i < argument_count; _i++)
{
    if (argument[0] == argument[_i])
    {
        return 1;
    }
}
return 0;
