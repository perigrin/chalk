my $x = 1; my $rx = \$x; my $g = sub { $$rx = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
