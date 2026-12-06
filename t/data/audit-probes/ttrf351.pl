my $x = 1; my $g = sub { sub { $x = 9 }->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
