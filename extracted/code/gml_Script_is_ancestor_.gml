for (var _i = 1; _i < argument_count; _i++)
{
    if (argument[0] == argument[_i] || object_is_ancestor(argument[0], argument[_i]))
    {
        return 1;
    }
}
return 0;
