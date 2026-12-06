my $x = 1; my $g = sub { undef $x if @_ > 0; my $v = shift; $v // "u" }; print $g->($x), "\n";
