my $x = {k => [1]}; my $g = sub { $x->{k}[0] = 9; my @c = @_; join ",", map { $_ // "u" } @c }; print $g->($x->{k}[0]), "\n";
