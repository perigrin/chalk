my $x = 1; my $g = sub { my $h = sub { $x ||= 9; $x &&= 8 }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
