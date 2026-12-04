use v5.38; sub f($x //= "a" . "b") { $x } my @r = map { f($_) } (undef, 0, "z"); say "@r";
