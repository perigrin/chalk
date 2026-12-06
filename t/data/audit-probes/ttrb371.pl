my $x = 1; my $y = 5; my @a = (1, 2); my %h = (k => 1); sub f { join(",", map { $_ // "u" } @_) } my @m = map { $_ . "m" } (@a[0, 1] = (7, 8)); print "@m|$x $y @a\n";
