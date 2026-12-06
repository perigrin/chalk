my $x = 1; my $g = sub { $x .= "a"; my $v = shift; $v // "u" }; print $g->($x), "\n";
