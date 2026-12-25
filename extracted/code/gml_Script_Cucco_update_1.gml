if (timer)
{
    return 0;
}
sub_state = choose(SUB_STATE_IDLE, SUB_STATE_WALK1);
switch (sub_state)
{
    case SUB_STATE_IDLE:
        timer = ((irandom(2) + 1) << 6) + irandom(31);
        break;
    case SUB_STATE_WALK1:
        timer = ((irandom(2) + 1) << 6) + irandom(31);
        break;
    case SUB_STATE_HOP1:
        timer = ((irandom(1) + 1) << 4) + irandom(31);
        break;
    case SUB_STATE_PECK1:
        timer = ((irandom(1) + 1) << 6) + irandom(31);
        break;
}
return 1;
