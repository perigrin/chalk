my $x = 1; my $g = sub { $x ||= 9; $x &&= 8; my $v = shift; $v // "u" }; print $g->($x), "\n";
