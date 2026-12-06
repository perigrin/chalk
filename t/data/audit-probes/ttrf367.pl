my $x = 1; sub st { $x = 9 } my $g = sub { st(); my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
