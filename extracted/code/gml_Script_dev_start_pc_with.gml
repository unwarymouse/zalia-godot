switch (0)
{
    case 0:
        exit;
    case 1:
        f.quest_num = 2;
        f.items = 0;
        f.items |= 1;
        f.items |= 2;
        f.items |= 4;
        f.items |= 8;
        f.items |= 16;
        f.items |= 32;
        f.items |= 64;
        f.items |= 128;
        f.items |= 256;
        f.items |= 512;
        f.items |= 1024;
        f.items |= 2048;
        f.items |= 4096;
        f.items |= 8192;
        f.items |= 16384;
        f.items |= 32768;
        f.items |= 262144;
        f.items |= 65536;
        f.items |= 131072;
        f.items |= 524288;
        f.items |= 1048576;
        f.items |= 4194304;
        f.items |= 8388608;
        f.items |= 16777216;
        f.spells |= 1;
        f.spells |= 2;
        f.spells |= 4;
        f.spells |= 8;
        f.spells |= 16;
        f.spells |= 32;
        f.spells |= 64;
        f.spells |= 128;
        f.skills |= 1;
        f.skills |= 2;
        var _cont_cnt = 6;
        var _i = cont_piece_cnt_hp() + 1;
        while (_i <= (_cont_cnt * f.CONT_PIECE_PER_HP))
        {
            var _str = hex_str(_i div f.CONT_PIECE_PER_HP);
            _str += hex_str((_i % f.CONT_PIECE_PER_HP) + 1);
            f.cont_pieces_hp += _str;
            _i++;
        }
        f.hp = get_stat_max("_Heart");
        _cont_cnt = 9;
        _i = cont_piece_cnt_mp() + 1;
        while (_i <= (_cont_cnt * f.CONT_PIECE_PER_MP))
        {
            var _str = hex_str(_i div f.CONT_PIECE_PER_MP);
            _str += hex_str((_i % f.CONT_PIECE_PER_MP) + 1);
            f.cont_pieces_mp += _str;
            _i++;
        }
        f.mp = get_stat_max("_Magic");
        for (_i = 0; _i < global.DungeonCrystals_COUNT; _i++)
        {
            f.crystals |= (1 << _i);
        }
        f.level_atk = 5;
        f.level_mag = 9;
        f.level_lif = 6;
        var _count = 3 + (f.quest_num == 1);
        for (_i = 1; _i <= _count; _i++)
        {
            _item_id = ds_map_find_value(f.dm_1up_doll, hex_str(_i) + "_Item" + "_ID");
            if (!is_undefined(_item_id))
            {
                ds_map_set(f.dm_1up_doll, _item_id + "_Acquired", 1);
            }
        }
        break;
    case 2:
        f.items |= 1;
        f.items |= 4194304;
        f.level_atk = 8;
        f.level_mag = 8;
        f.level_lif = 8;
        var _cont_cnt = 8;
        var _i = cont_piece_cnt_hp() + 1;
        while (_i <= (_cont_cnt * f.CONT_PIECE_PER_HP))
        {
            var _str = hex_str(_i div f.CONT_PIECE_PER_HP);
            _str += hex_str((_i % f.CONT_PIECE_PER_HP) + 1);
            f.cont_pieces_hp += _str;
            _i++;
        }
        _cont_cnt = 8;
        _i = cont_piece_cnt_mp() + 1;
        while (_i <= (_cont_cnt * f.CONT_PIECE_PER_MP))
        {
            var _str = hex_str(_i div f.CONT_PIECE_PER_MP);
            _str += hex_str((_i % f.CONT_PIECE_PER_MP) + 1);
            f.cont_pieces_mp += _str;
            _i++;
        }
        f.mp = get_stat_max("_Magic");
        f.spells |= 1;
        f.spells |= 2;
        f.spells |= 4;
        f.spells |= 8;
        f.spells |= 16;
        f.spells |= 32;
        f.spells |= 64;
        f.spells |= 128;
        f.skills |= 1;
        f.skills |= 2;
        break;
    case 3:
        f.items |= 1;
        f.items |= 524288;
        var _cont_cnt = 6;
        var _i = cont_piece_cnt_mp() + 1;
        while (_i <= (_cont_cnt * f.CONT_PIECE_PER_MP))
        {
            var _str = hex_str(_i div f.CONT_PIECE_PER_MP);
            _str += hex_str((_i % f.CONT_PIECE_PER_MP) + 1);
            f.cont_pieces_mp += _str;
            _i++;
        }
        f.level_mag = 6;
        f.mp = get_stat_max("_Magic");
        break;
    case 4:
        f.items |= 1;
        f.level_mag = 5;
        f.spells |= 32;
        var _cont_cnt = 8;
        var _i = cont_piece_cnt_mp() + 1;
        while (_i <= (_cont_cnt * f.CONT_PIECE_PER_MP))
        {
            var _str = hex_str(_i div f.CONT_PIECE_PER_MP);
            _str += hex_str((_i % f.CONT_PIECE_PER_MP) + 1);
            f.cont_pieces_mp += _str;
            _i++;
        }
        break;
    case 5:
        f.items |= 1;
        f.items |= 2;
        f.items |= 4;
        f.items |= 8;
        f.items |= 16;
        f.items |= 32;
        f.items |= 64;
        f.items |= 4194304;
        f.spells |= 1;
        f.spells |= 32;
        f.spells |= 64;
        f.skills |= 1;
        f.skills |= 2;
        var _cont_cnt = 8;
        var _i = cont_piece_cnt_mp() + 1;
        while (_i <= (_cont_cnt * f.CONT_PIECE_PER_MP))
        {
            var _str = hex_str(_i div f.CONT_PIECE_PER_MP);
            _str += hex_str((_i % f.CONT_PIECE_PER_MP) + 1);
            f.cont_pieces_mp += _str;
            _i++;
        }
        f.level_mag = 8;
        break;
    case 6:
        f.quest_num = 1;
        f.items = 0;
        f.items |= 1;
        f.items |= 2;
        f.items |= 4;
        f.items |= 8;
        f.items |= 16;
        f.items |= 32;
        f.items |= 64;
        f.items |= 128;
        f.items |= 256;
        f.items |= 4194304;
        f.items |= 1024;
        f.items |= 2048;
        f.items |= 4096;
        f.items |= 8192;
        f.items |= 16384;
        f.items |= 32768;
        f.items |= 262144;
        f.items |= 65536;
        f.items |= 131072;
        f.items |= 524288;
        f.items |= 1048576;
        f.items |= 8388608;
        f.items |= 16777216;
        f.spells |= 1;
        f.spells |= 2;
        f.spells |= 4;
        f.spells |= 8;
        f.spells |= 16;
        f.spells |= 32;
        f.spells |= 64;
        f.spells |= 128;
        f.skills |= 1;
        f.skills |= 2;
        var _cont_cnt = 6;
        var _i = cont_piece_cnt_hp() + 1;
        while (_i <= (_cont_cnt * f.CONT_PIECE_PER_HP))
        {
            var _str = hex_str(_i div f.CONT_PIECE_PER_HP);
            _str += hex_str((_i % f.CONT_PIECE_PER_HP) + 1);
            f.cont_pieces_hp += _str;
            _i++;
        }
        f.hp = get_stat_max("_Heart");
        _cont_cnt = 9;
        _i = cont_piece_cnt_mp() + 1;
        while (_i <= (_cont_cnt * f.CONT_PIECE_PER_MP))
        {
            var _str = hex_str(_i div f.CONT_PIECE_PER_MP);
            _str += hex_str((_i % f.CONT_PIECE_PER_MP) + 1);
            f.cont_pieces_mp += _str;
            _i++;
        }
        f.mp = get_stat_max("_Magic");
        for (_i = 0; _i < global.DungeonCrystals_COUNT; _i++)
        {
            f.crystals |= (1 << _i);
        }
        f.level_atk = 5;
        f.level_mag = 9;
        f.level_lif = 6;
        var _count = 3 + (f.quest_num == 1);
        for (_i = 1; _i <= _count; _i++)
        {
            _item_id = ds_map_find_value(f.dm_1up_doll, hex_str(_i) + "_Item" + "_ID");
            if (!is_undefined(_item_id))
            {
                ds_map_set(f.dm_1up_doll, _item_id + "_Acquired", 1);
            }
        }
        break;
    case 7:
        f.crystals |= 1;
        f.crystals |= 4;
        f.crystals |= 8;
        f.crystals |= 32;
        break;
    case 8:
        f.quest_num = 2;
        f.items |= 2097152;
        f.spells |= 256;
        ds_map_set(f.dm_quests, "_Bottle01_State", 1);
        break;
    case 9:
        f.items |= 134217728;
        break;
    case 10:
        f.quest_num = 1;
        f.items |= 1;
        f.items |= 4;
        f.items |= 8;
        f.items |= 16;
        f.items |= 32;
        f.items |= 64;
        f.items |= 128;
        f.items |= 4194304;
        if (f.quest_num >= 2)
        {
            f.items |= 512;
            f.items |= 2097152;
            ds_map_set(f.dm_quests, "_Bottle01_State", 1);
        }
        f.spells |= 2;
        f.spells |= 8;
        f.spells |= 16;
        f.spells |= 32;
        f.spells |= 64;
        f.spells |= 128;
        if (f.quest_num >= 2)
        {
            f.spells |= 256;
        }
        f.skills |= 1;
        f.skills |= 2;
        f.level_atk = max(f.level_atk, 5);
        f.level_mag = max(f.level_mag, 8);
        f.level_lif = max(f.level_lif, 5);
        var _count = 6 * f.CONT_PIECE_PER_HP;
        var _i = cont_piece_cnt_hp() + 1;
        while (_i <= _count)
        {
            var _str = hex_str(_i div f.CONT_PIECE_PER_HP);
            _str += hex_str((_i % f.CONT_PIECE_PER_HP) + 1);
            f.cont_pieces_hp += _str;
            _i++;
        }
        f.hp = get_stat_max("_Heart");
        _count = 8 * f.CONT_PIECE_PER_MP;
        _i = cont_piece_cnt_mp() + 1;
        while (_i <= _count)
        {
            var _str = hex_str(_i div f.CONT_PIECE_PER_MP);
            _str += hex_str((_i % f.CONT_PIECE_PER_MP) + 1);
            f.cont_pieces_mp += _str;
            _i++;
        }
        f.mp = get_stat_max("_Magic");
        break;
    case 11:
        f.items |= 1;
        f.items |= 2;
        f.items |= 4;
        f.items |= 8;
        f.items |= 64;
        f.items |= 256;
        f.items |= 1024;
        f.items |= 2048;
        f.items |= 262144;
        f.items |= 65536;
        f.items |= 131072;
        f.items |= 524288;
        f.items |= 1048576;
        f.items |= 8388608;
        f.skills |= 1;
        f.crystals |= 4369;
        break;
    case 12:
        f.quest_num = 2;
        f.spells |= 1;
        f.spells |= 2;
        f.spells |= 4;
        f.spells |= 8;
        f.spells |= 16;
        f.spells |= 32;
        f.spells |= 64;
        f.spells |= 128;
        f.spells |= 256;
        f.level_atk = 9;
        f.level_mag = 9;
        f.level_lif = 8;
        break;
    case 13:
        f.quest_num = 2;
        f.spells |= 2;
        f.spells |= 8;
        f.spells |= 16;
        f.spells |= 32;
        f.spells |= 64;
        f.spells |= 128;
        f.items |= 1;
        f.items |= 2;
        f.items |= 4;
        f.items |= 8;
        f.items |= 16;
        f.items |= 32;
        f.items |= 64;
        f.items |= 128;
        f.items |= 1024;
        f.items |= 2048;
        if (f.quest_num >= 2)
        {
            f.spells |= 256;
            f.items |= 512;
            f.items |= 2097152;
            ds_map_set(f.dm_quests, "_Bottle01_State", 1);
        }
        f.skills |= 1;
        f.skills |= 2;
        f.level_atk = 5;
        f.level_mag = 8;
        f.level_lif = 4;
        var _count = 5 * f.CONT_PIECE_PER_HP;
        var _i = cont_piece_cnt_hp() + 1;
        while (_i <= _count)
        {
            var _str = hex_str(_i div f.CONT_PIECE_PER_HP);
            _str += hex_str((_i % f.CONT_PIECE_PER_HP) + 1);
            f.cont_pieces_hp += _str;
            _i++;
        }
        f.hp = get_stat_max("_Heart");
        _count = 8 * f.CONT_PIECE_PER_MP;
        _i = cont_piece_cnt_mp() + 1;
        while (_i <= _count)
        {
            var _str = hex_str(_i div f.CONT_PIECE_PER_MP);
            _str += hex_str((_i % f.CONT_PIECE_PER_MP) + 1);
            f.cont_pieces_mp += _str;
            _i++;
        }
        f.mp = get_stat_max("_Magic");
        break;
}
