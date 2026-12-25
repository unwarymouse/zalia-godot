var _arg = 0;
var _FILE_NUM = argument[_arg++];
var _SEED1 = argument[_arg++];
var _DATAKEY1 = get_file_seed_dk(_FILE_NUM, 1);
var _DATAKEY2 = get_file_seed_dk(_FILE_NUM, 2);
var _CASE = 1;
switch (_CASE)
{
    default:
        ds_map_set(dm_RandoSeeds, _DATAKEY1, _SEED1);
        ds_map_set(dm_RandoSeeds, _DATAKEY2, _SEED1 ^ 4294967295);
        break;
    case 2:
        ds_map_set(dm_RandoSeeds, _DATAKEY1, _SEED1);
        random_set_seed(_SEED1);
        var _SEED2 = 0;
        for (var _i = 0; _i < 8; _i++)
        {
            _SEED2 |= (irandom(15) << (_i << 2));
        }
        ds_map_set(dm_RandoSeeds, _DATAKEY2, _SEED2);
        break;
}
set_saved_value(_FILE_NUM, _DATAKEY1, ds_map_find_value(dm_RandoSeeds, _DATAKEY1));
set_saved_value(_FILE_NUM, _DATAKEY2, ds_map_find_value(dm_RandoSeeds, _DATAKEY2));
