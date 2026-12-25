switch (argument[0])
{
    default:
        exit;
        break;
    case State_MAIN:
        var _DIR = sign_(argument[1]);
        for (var _i = 0; _i < MainOption_COUNT; _i++)
        {
            Main_cursor += _DIR;
            Main_cursor += MainOption_COUNT;
            Main_cursor %= MainOption_COUNT;
            if (Main_cursor < 3)
            {
                if (get_saved_value(Main_cursor + 1, f.SDNAME_saveCreated, 0))
                {
                    break;
                }
            }
            else if (Main_cursor == MainOption_REGISTER)
            {
                var _j;
                for (_j = 0; _j < 3; _j++)
                {
                    if (!get_saved_value(_j + 1, f.SDNAME_saveCreated, 0))
                    {
                        _j = -1;
                        break;
                    }
                }
                if (_j == -1)
                {
                    break;
                }
            }
            else if (Main_cursor == MainOption_ELIMINATE)
            {
                var _j;
                for (_j = 0; _j < 3; _j++)
                {
                    if (get_saved_value(_j + 1, f.SDNAME_saveCreated, 0))
                    {
                        _j = -1;
                        break;
                    }
                }
                if (_j == -1)
                {
                    break;
                }
            }
        }
        break;
    case State_REGISTER:
        var _DIR = sign_(argument[1]);
        for (var _i = 0; _i < RegisterOption_COUNT; _i++)
        {
            Register_cursor += _DIR;
            Register_cursor += RegisterOption_COUNT;
            Register_cursor %= RegisterOption_COUNT;
            if (Register_cursor >= 3 || (Register_cursor + 1) == Register_file_num)
            {
                break;
            }
        }
        break;
    case State_ELIMINATE:
        var _DIR = sign_(argument[1]);
        for (var _i = 0; _i < EliminateOption_COUNT; _i++)
        {
            Eliminate_cursor += _DIR;
            Eliminate_cursor += EliminateOption_COUNT;
            Eliminate_cursor %= EliminateOption_COUNT;
            if (Eliminate_cursor >= 3 || get_saved_value(Eliminate_cursor + 1, f.SDNAME_saveCreated, 0))
            {
                break;
            }
        }
        break;
}
