my $x = 1; my $y = 2; my $g = sub { ($x, $y) = ($y, $x); my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
