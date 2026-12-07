use v5.36; my $f = sub ($x, $y = 3) { $x * $y }; say $f->(2), " ", $f->(2, 5);
