if (SlimeSpawn_tokens)
{
    if (SlimeSpawn_timer)
    {
        SlimeSpawn_timer--;
        if (!(SlimeSpawn_timer & 15))
        {
            SlimeSpawn_tokens--;
            var _X = x - 8;
            _X += (irandom(2) * sign_(irandom(1)));
            with (GameObject_create(_X, yt + 4, 52, 4))
            {
                GO_init_palidx(choose(global.PI_MOB_ORG, global.PI_MOB_RED, global.PI_MOB_BLU, global.PI_MOB_PUR));
                GO_depth_init(other.depth + 1);
                hspd = byte((32 + irandom(16)) * sign_(irandom(1)));
                vspd = byte(-(24 + irandom(16)));
                ogr = 1;
            }
        }
    }
}
else
{
    SlimeSpawn_timer = 0;
}
if (g.spell_cast_this_frame == 64)
{
    SlimeSpawn_tokens = 6 + irandom(4);
    SlimeSpawn_timer = SlimeSpawn_DURATION1;
}
