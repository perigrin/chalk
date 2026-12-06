my $x = 1; my $g = sub { $x = 9; my @c = map { $_ } @_; "@c" }; print $g->($x), "\n";
