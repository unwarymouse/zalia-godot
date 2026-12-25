Cutscene_init();
scr_step = 1251;
DIR = -1;
if (DIR)
{
    CLM = 0;
}
else
{
    CLM = global.dg_solid_w - 1;
}
ROW = global.dg_solid_h - 2;
CLM = find_clm_solid(0, CLM, ROW, DIR, 0, CLM);
ROW = find_row_solid(0, CLM + -DIR, ROW, -1, 0, ROW - 2);
ROW++;
var _clm = find_clm_solid(3, CLM, ROW, DIR, 0, CLM + (8 * DIR));
CLMS = abs(_clm - CLM);
CLM_L = min(_clm, CLM) + !DIR;
CLM_R = CLM_L + (CLMS - 1);
CLM_C = CLM_L + (CLMS >> 1);
DIR = sign_(global.pc.x < (CLM_C << 3));
if (DIR)
{
    CLM = CLM_L;
}
else
{
    CLM = CLM_R;
}
if (CLMS > 16)
{
    DIR = 0;
    CLM = CLM_L;
}
SPEED = 3;
BUILD_QUAL_DK = f.BuildBridge_QUAL_DK + g.rm_name;
