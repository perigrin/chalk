use v5.38; use experimental 'class'; class I { field $v :param; method v { $v } } my @s = sort { $a->v <=> $b->v } map { I->new(v => $_) } (3, 1, 2); say join ",", map { $_->v } @s;
