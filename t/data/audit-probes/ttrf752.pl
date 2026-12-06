my $x = {k => 1}; my $g = sub { $x->{k} = 9; join ",", map { $_ // "u" } @_ }; print $g->($x->{k}), "\n";
