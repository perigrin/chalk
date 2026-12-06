my $x; my $u; my $g = sub { $x //= 9; my $v = shift; $v // "u" }; print $g->($x), "\n";
