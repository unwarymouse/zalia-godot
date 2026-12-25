var _a = 1;
STATE_INCM = _a++;
STATE_CMP1 = _a++;
STATE_CMP2 = _a++;
STATE_CMP3 = _a++;
sub_state = STATE_INCM;
DUR_DELAY_CMP1 = 64;
DUR_DELAY_CMP2 = 32;
locked_door = -4;
switch (ver)
{
    case 1:
        if (val(ds_map_find_value(f.dm_challenges, challenge_id + "_Complete")))
        {
            sub_state = STATE_CMP1;
        }
        else
        {
            with (GameObject_create(x, y, 198, 3))
            {
                other.locked_door = id;
            }
        }
        break;
    case 2:
        break;
    case 3:
        break;
}
