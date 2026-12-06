use v5.38; use experimental 'class'; class P { field $a :param = 1; field $b = $a * 2; field $c = $b + $a; method s { "$a $b $c" } } say P->new->s, "|", P->new(a => 5)->s;
