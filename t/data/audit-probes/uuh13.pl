use v5.38; sub f($x //= 5) { $x * 2 } my @r = map { f($_) } (1, undef, 3); say "@r";
