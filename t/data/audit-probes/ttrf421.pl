our $x = 1; my $g = sub { local $x; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
