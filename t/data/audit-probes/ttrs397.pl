my $x = 1; my $g = sub { my @c = @_; $x = 9; "@c" }; print $g->($x), "\n";
