my $x = 1; my $g = sub { undef $x; scalar(@_) . (defined $_[0] ? "d" : "u") }; print $g->($x), "\n";
