my @x = (1, 2); my $g = sub { $x[1] = 9; my $v = shift; $v // "u" }; print $g->($x[-1]), "\n";
