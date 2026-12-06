my $x = 1; my $g = sub { $x = undef; my $v = shift; $v // "u" }; print $g->($x), "\n";
