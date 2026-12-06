my $x; my $u; my $g = sub { $x //= 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
