my $x = 1; my $g = sub { $x **= 2; $x <<= 1; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
