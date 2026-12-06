my $x = 1; sub st { $_[0] = 9 } my $g = sub { st($x); join ",", map { $_ // "u" } @_ }; print $g->($x), "\n";
