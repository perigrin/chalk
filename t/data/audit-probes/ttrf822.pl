my $x = 1; my $g = sub { eval { $x = 9; die "d\n" }; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
