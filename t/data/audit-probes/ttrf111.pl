my $x = "a\n"; my $g = sub { my $h = sub { chomp $x }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
