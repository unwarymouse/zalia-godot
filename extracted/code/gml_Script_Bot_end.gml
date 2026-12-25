if (is_ver(id, 52, 3) && variable_instance_exists(id, "Cover_SPR") && Cover_SPR && sprite_exists(Cover_SPR))
{
    sprite_delete(Cover_SPR);
}
