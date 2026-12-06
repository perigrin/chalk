my $x = 1; my $g = sub { $x .= "a"; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
