released = 0;
releasedV = 0;
releasedH = 0;
releasedHV = 0;
releasedS = 0;
releasedC = 0;
releasedSC = 0;
if (Right_released)
{
    released |= R;
    releasedH |= R;
    releasedHV |= R;
}
if (Left_released)
{
    released |= L;
    releasedH |= L;
    releasedHV |= L;
}
if (Down_released)
{
    released |= D;
    releasedV |= D;
    releasedHV |= D;
}
if (Up_released)
{
    released |= U;
    releasedV |= U;
    releasedHV |= U;
}
if (Pause_released)
{
    released |= S;
    releasedS |= S;
    releasedSC |= S;
}
if (Magic_released)
{
    released |= E;
    releasedS |= E;
    releasedSC |= E;
}
if (Attack_released)
{
    released |= B;
    releasedC |= B;
    releasedSC |= B;
}
if (Jump_released)
{
    released |= A;
    releasedC |= A;
    releasedSC |= A;
}
