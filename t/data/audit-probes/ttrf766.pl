my $x = {k => 1}; my $g = sub { undef $x->{k}; join ",", map { $_ // "u" } @_ }; print $g->($x->{k}), "\n";
