my $x = [1, 2]; my $g = sub { $x->[0] = 9; my $v = shift; $v // "u" }; print $g->($x->[0]), "\n";
