my %x = (k => 1); my $g = sub { my $h = sub { $_++ for values %x }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->($x{k}), "\n";
