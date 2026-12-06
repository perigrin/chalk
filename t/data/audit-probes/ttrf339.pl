my $x = 1; my $g = sub { my $q = \$x; $$q = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
