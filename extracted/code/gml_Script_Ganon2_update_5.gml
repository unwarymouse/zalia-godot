var _DIFF = sign_((Crystal_y + 5) < (GROUND_Y - (Slime_H_ << 1)));
Crystal_vspd = clamp(Crystal_vspd + _DIFF, 0, Crystal_TERM_VEL);
Crystal_y += ((Crystal_vspd >> 4) & 15);
Crystal_y = min(Crystal_y, argument0);
