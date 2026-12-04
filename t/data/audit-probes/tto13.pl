my @x = (1); my $g = sub { undef @x if 0; $x[0] = undef; $_[0] // "u" }; print $g->($x[0]), "\n";
