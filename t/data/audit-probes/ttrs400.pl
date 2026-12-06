my $x = 1; my $g = sub { $x = 9; my @c = (@_); join ",", @c }; print $g->($x, 2), "\n";
