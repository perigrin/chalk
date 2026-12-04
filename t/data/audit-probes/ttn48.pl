my @x = (1, 2); my $g = sub { undef $x[0]; defined $_[0] ? "d" : "u" }; print $g->($x[0]), scalar(@x), "\n";
