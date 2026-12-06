my $x = [1, 2]; my $g = sub { $x->[0] = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x->[0]), "\n";
