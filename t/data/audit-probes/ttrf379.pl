my $x = 1; sub st { undef $x } my $g = sub { st(); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
