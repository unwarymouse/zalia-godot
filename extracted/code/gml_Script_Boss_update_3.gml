var _HORSE = is_ancestor(object_index, 26);
var _HELMET = is_ancestor(object_index, 27);
var _DIR_TO_PC = dir_to_pc(id);
if (!(g.counter1 & 31))
{
    if (_HELMET || (_HORSE && !attack_state))
    {
        facing_dir = _DIR_TO_PC;
    }
}
hspd = 0;
if (counter & 127 && facing_dir != _DIR_TO_PC)
{
    exit;
}
Boss_update_3b(_DIR_TO_PC);
if (Boss_update_3a(DISTANCE1) && _HORSE && facing_dir == _DIR_TO_PC)
{
    attack_state = attack_state_DRAWBACK;
    timer = DURATION1;
}
