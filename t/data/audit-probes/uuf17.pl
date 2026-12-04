use v5.38; use experimental 'class'; class P { field $v :param; method with($n) { P->new(v => $n) } method v { $v } } my $a = P->new(v => 1); my $b = $a->with(2); say $a->v, $b->v;
