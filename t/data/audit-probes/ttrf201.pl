my $x = 1; my $g = sub { $x ||= 9; $x &&= 8; $_[0] // "u" }; print $g->($x), "\n";
