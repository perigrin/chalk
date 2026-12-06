my $x = [1, 2]; my $g = sub { undef $x; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x), "\n";
