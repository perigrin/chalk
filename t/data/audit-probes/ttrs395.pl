my $x = 1; my $g = sub { $x = 9; my @c = @_; scalar(@c) }; print $g->($x), "\n";
