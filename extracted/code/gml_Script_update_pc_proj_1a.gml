var _qual = 0;
var _MAX = get_stat_max("_Heart");
var _MIN = _MAX;
if (g.mod_PCBeamHP && f.items & 32768 && f.level_atk >= 4)
{
    _MIN = _MAX - 32;
}
if (f.hp >= _MIN && f.hp <= _MAX)
{
    _qual = !(g.spells_active & 16);
    if (!_qual && pc_is_cucco())
    {
        var _BEAM = f.CuccoSkill_PROJ1 * g.CUCCO_CAN_BEAM;
        var _FIRE = f.CuccoSkill_PROJ2 * g.CUCCO_CAN_FIRE;
        _qual = (f.Cucco_skills & (_BEAM | _FIRE)) == f.CuccoSkill_PROJ1;
    }
}
if (_qual)
{
    spawn_pc_proj_2a();
}
