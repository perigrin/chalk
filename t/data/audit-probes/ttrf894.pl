my $x = 1; my $g = sub { undef $x if @_ > 0; $_[0] // "u" }; print $g->($x), "\n";
