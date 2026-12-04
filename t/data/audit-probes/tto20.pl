my $x = 1; my $g = sub { $x = undef; undef $x; $x = 3; $_[0] }; print $g->($x), "\n";
