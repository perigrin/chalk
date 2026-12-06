my %x = (k => 1); my $g = sub { my $h = sub { $x{k} = 9 }; $h->(); join ",", map { $_ // "u" } @_ }; print $g->(values %x), "\n";
