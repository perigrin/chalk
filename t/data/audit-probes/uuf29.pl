use v5.38; sub f($x) { $x++; $x } my $v = 1; say f($v), $v; sub g($a) { $_[0] // "u" } { no warnings; say g(5) }
