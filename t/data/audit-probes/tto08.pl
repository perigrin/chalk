my $x = 1; my $g = sub { undef $x; shift // "u" }; print $g->($x), "\n";
