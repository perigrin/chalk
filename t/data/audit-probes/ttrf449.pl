our $x = 1; my $g = sub { $main::x = 9; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
