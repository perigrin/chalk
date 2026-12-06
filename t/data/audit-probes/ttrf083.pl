my $x = 1; my $g = sub { my $h = sub { $x .= "a" }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
