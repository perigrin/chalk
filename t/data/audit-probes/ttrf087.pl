my $x = "ab"; my $g = sub { chop $x; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
