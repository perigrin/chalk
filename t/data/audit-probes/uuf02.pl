use v5.38; use experimental 'class'; class P { field $x :param; field $y; ADJUST { $y = $x * 2 } method y { $y } } say P->new(x => 4)->y;
