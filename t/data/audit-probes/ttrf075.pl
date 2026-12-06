my $x = 1; my $g = sub { $x .= "a"; $_[0] // "u" }; print $g->($x), "\n";
