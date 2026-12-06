my $x = 1; my $g = sub { { local $_ = 5; $x = $_ }; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
