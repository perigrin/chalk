my %h = (a => 1, b => 2); my @o; push @o, delete $h{a}, ($h{a} = 9); print join(",", map { $_ // "u" } @o), "\n";
