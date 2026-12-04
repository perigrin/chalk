use v5.38; use experimental 'class'; class P { field $x :param //= 5; field $y :param ||= 6; method s { "$x$y" } } say P->new(x => undef, y => 0)->s;
