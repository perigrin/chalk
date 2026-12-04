use v5.38; my $f = sub ($x //= 5) { $x }; say $f->(undef), $f->(0), $f->();
