use v5.38; use experimental 'class'; class P { field $a :param; field $b = $a + 1; field $c = $b * 2; method all { "$a$b$c" } } say P->new(a => 1)->all;
