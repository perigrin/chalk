my %x = (k => 1); my $g = sub { $x{j} = 5; join ",", map { $_ // "u" } @_ }; print $g->($x{k}), "\n";
