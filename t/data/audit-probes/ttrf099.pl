my $x = "a\n"; my $g = sub { chomp $x; join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
