my $x = 1; my $g = sub { $x = 9; my ($c) = @_; $c }; print $g->($x), "\n";
