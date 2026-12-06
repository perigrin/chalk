our $x = 1; my $g = sub { local $x; my $v = shift; $v // "u" }; print $g->($x), "\n";
