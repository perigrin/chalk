my $x = "ab"; my $g = sub { substr($x, 0, 1) = "z"; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
