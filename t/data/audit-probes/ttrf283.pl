my $x = 1; my $rx = \$x; my $g = sub { undef $$rx; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
