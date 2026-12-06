my $x = 1; my $g = sub { $_ = 9 for $x; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
