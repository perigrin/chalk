my $x = 1; my $g = sub { $_ = 9 for $x; my $v = shift; $v // "u" }; print $g->($x), "\n";
