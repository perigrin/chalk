my @x = (1, 2); my $g = sub { unshift @x, 0; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->(@x), "\n";
