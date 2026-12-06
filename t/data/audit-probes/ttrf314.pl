my $x = 1; my $g = sub { for my $e ($x) { $e = 9 }; my $v = shift; $v // "u" }; print $g->($x), "\n";
