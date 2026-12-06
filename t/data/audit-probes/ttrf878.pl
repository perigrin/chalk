my $x = 1; my $g = sub { $x = $x + 1 for 1 .. 3; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
