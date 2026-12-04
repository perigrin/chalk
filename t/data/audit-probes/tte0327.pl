my %h = (a => 1); my @o; push @o, %h, ($h{a} = 9); print join(",", map { $_ // "u" } @o), "\n";
