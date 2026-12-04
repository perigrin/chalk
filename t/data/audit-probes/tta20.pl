use v5.38; my $d = 3; my $f = sub ($x //= $d) { $x }; $d = 4; say $f->(undef), $f->(0), $f->();
