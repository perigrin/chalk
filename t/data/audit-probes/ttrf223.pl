my $x; my $u; my $g = sub { my $h = sub { $x //= 9 }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
