use v5.38; sub f($x //= 5) { my $y = $x; sub { $y } } say f(undef)->(), f(2)->();
