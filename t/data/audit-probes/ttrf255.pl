my $x = "ab"; my $g = sub { pos($x) = 1; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
