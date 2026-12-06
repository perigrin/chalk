my $x = 1; my $g = sub { for my $e ($x) { $e = 9 }; $_[0] // "u" }; print $g->($x), "\n";
