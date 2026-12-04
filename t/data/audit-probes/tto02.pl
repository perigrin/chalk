my $x = 1; my $g = sub { undef $x; "@_" eq "" ? "empty" : "full" }; print $g->($x), "\n";
