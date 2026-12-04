my $x = 1; my $g = sub { $x = undef; defined $_[0] ? "d" : "u" }; print $g->($x), "\n";
