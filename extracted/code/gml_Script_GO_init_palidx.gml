palidx_def = argument[0];
if (argument_count > 1)
{
    palidx_permut = argument[1];
}
switch (palidx_permut)
{
    case 1:
        palidx_def = add_pi_permut(palidx_def, "WBRGYKMC", object_get_name(id) + " permut " + "WBRGYKMC");
        break;
    case 2:
        palidx_def = add_pi_permut(palidx_def, "RWBGMYKC", object_get_name(id) + " permut " + "RWBGMYKC");
        break;
    case 3:
        palidx_def = add_pi_permut(palidx_def, "RBWGMKYC", object_get_name(id) + " permut " + "RBWGMKYC");
        break;
    case 4:
        palidx_def = add_pi_permut(palidx_def, "BWRGKYMC", object_get_name(id) + " permut " + "BWRGKYMC");
        break;
    case 5:
        palidx_def = add_pi_permut(palidx_def, "BRWGKMYC", object_get_name(id) + " permut " + "BRWGKMYC");
        break;
}
palidx_base = palidx_def;
palidx = palidx_base;
