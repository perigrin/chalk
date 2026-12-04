use v5.38; my $m = sub ($s, $x //= 9) { $x }; say $m->(1, undef), $m->(1, 2);
