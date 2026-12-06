my $x = "ab"; my $g = sub { my $h = sub { $x =~ tr/a/z/ }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
