my $x = 1; my $g = sub { undef $x; $x = 5; $_[0] }; print $g->($x), "\n";
