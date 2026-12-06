my $y; $y = sub { my $f = shift; sub { my $n = shift; $n < 2 ? 1 : $n * $y->($f)->($n - 1) } }; print $y->(1)->(5), "\n";
