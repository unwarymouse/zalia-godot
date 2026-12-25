var _LOCK = val(ds_map_find_value(dm_rm, argument0 + "_View" + "_Data"));
_LOCK = clamp(_LOCK, 0, 3);
return sign(_LOCK & 1);
