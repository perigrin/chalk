use v5.38; use experimental 'class'; class W { field $w :param = 2; field $area = $w * $w; method area { $area } } say W->new->area, " ", W->new(w => 5)->area;
