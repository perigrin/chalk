my $x = 1; my $y = 2; my $g = sub { $y = 9; my @c = @_; "@c" }; print $g->($x), "\n";
