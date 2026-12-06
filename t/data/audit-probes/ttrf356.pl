my $x = 1; my $g = sub { sub { $x = 9 }->(); my $v = shift; $v // "u" }; print $g->($x), "\n";
