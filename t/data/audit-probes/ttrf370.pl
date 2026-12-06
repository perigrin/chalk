my $x = 1; sub st { $x = 9 } my $g = sub { st(); my $v = shift; $v // "u" }; print $g->($x), "\n";
