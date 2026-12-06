my $x = [1, 2]; my $g = sub { undef $x; my $v = shift; $v // "u" }; print $g->($x), "\n";
