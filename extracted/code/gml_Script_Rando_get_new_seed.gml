var _seed = 0;
randomize();
switch (1)
{
    case 1:
        _seed = random_get_seed();
        break;
    case 2:
        for (var _i = 0; _i < 8; _i++)
        {
            _seed |= (irandom(15) << (_i << 2));
        }
        break;
}
return _seed;
