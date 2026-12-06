my $x = 1; my $g = sub { undef $x for 1; my $v = shift; $v // "u" }; print $g->($x), "\n";
