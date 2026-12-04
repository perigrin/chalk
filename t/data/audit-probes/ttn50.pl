our $x = 1; my $g = sub { undef $x; defined $_[0] ? "d" : "u" }; print $g->($x), "\n";
