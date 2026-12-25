extends "base.gd"
## C024. hex_str gives two digits; each waypoint is row then column (rm_data_init_MazIs_A_2.gml:467-476 with
## row0 = 32: rows 32, 32, 38 / 32, 32, 48, 48, 46, columns 10, 27, 27 / 27, 44, 44, 52, 52).
func run() -> void:
	var m := boot_main()
	for row in [["_MazIs_8F", "200A201B261B_201B202C302C30342E34_"],
			["_MazIs_9E", "02480D480D54_"],          # _A_2.gml:891-902: rows 2, 13, 13, columns 72, 72, 84
			["_MazIs_ED", "0D730D70_"]]:             # _A.gml:476-486: row 13, columns 115, 112
		var got := ""
		for s in rows_of(m, row[0]):
			if s.obj == "Eyenocc":
				got = str(s.get("sequence", ""))
		eq("C024", "way of the eye block in %s" % row[0], got, row[1])
