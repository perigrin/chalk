my $x = 1; my $g = sub { my @c = @_; "@c" }; print $g->($x), "\n";
