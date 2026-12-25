line_curr = undefined;
line_prev = undefined;
line_num = 0;
var _STR_1A = "data_go_prop1(";
var _FILE_NAME = "other/automate_code01.txt";
var _FILE = file_text_open_read(_FILE_NAME);
while (!file_text_eof(_FILE))
{
    if (!is_undefined(line_curr))
    {
        line_prev = line_curr;
    }
    line_curr = file_text_read_string(_FILE);
    file_text_readln(_FILE);
    line_num++;
    var _line_len = string_length(line_curr);
    var _line_new = "";
    if (!_line_len || _line_len == string_count(" ", line_curr))
    {
        _line_new = "";
    }
    else
    {
        var _pos = string_pos(_STR_1A, line_curr);
        if (_pos)
        {
            _line_new = string_copy(line_curr, 1, (_pos + string_length(_STR_1A)) - 1);
            var _count = 0;
            var _i = _pos + string_length(_STR_1A);
            while (_i <= _line_len)
            {
                var _char = string_char_at(line_curr, _i);
                if (_char == ",")
                {
                    _count++;
                }
                if (_count != 1)
                {
                    _line_new += _char;
                }
                _i++;
            }
        }
        else
        {
            _line_new = line_curr;
        }
    }
    sdm(_line_new);
}
file_text_close(_FILE);
