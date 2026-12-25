var _cutscene = g.cutscene;
cutscene_build_bridge_1(DIR, SPEED, CLM << 3, ROW << 3, CLMS, -240);
if (g.cutscene)
{
    g.pc_lock = 16777215;
}
if (_cutscene && !g.cutscene)
{
    instance_destroy();
}
