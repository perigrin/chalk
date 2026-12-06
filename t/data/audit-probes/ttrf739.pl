my $x = [1, 2]; my $g = sub { undef $x; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
