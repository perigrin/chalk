my @x = (1, 2); my $g = sub { push @x, 3; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->(@x), "\n";
