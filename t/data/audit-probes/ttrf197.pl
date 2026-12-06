my $x = 1; my $g = sub { $x ||= 9; $x &&= 8; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
