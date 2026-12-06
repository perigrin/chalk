my %x = (k => 1); my $g = sub { $_++ for values %x; join ",", map { $_ // "u" } @_ }; print $g->($x{k}), "\n";
