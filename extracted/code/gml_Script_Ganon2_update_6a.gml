if (!irandom(7))
{
    off_ground_reason = 1;
    hspd = argument0 + (irandom(4) * sign_(irandom(1)));
    hspd = max(hspd, global.pc.HSPD_MAX1 + 8);
    hspd = byte(hspd * sign_(argument1));
    hspd_dir = sign_(hspd < 128);
    vspd = 232 + (irandom(4) * sign_(irandom(1)));
    vspd_dir = sign_(vspd < 128);
    return 1;
}
return 0;
