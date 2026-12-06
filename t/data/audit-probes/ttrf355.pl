my $x = 1; my $g = sub { sub { $x = 9 }->(); $_[0] // "u" }; print $g->($x), "\n";
