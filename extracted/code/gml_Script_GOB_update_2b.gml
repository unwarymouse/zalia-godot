if (is_ancestor(object_index, 23) && (is_undefined(dk_spawn) || !string_pos("_PRIO", dk_spawn)) && in_despawn_dist(id))
{
    GOB_despawn(id);
}
