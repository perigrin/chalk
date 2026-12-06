my @x = (1, 2); sub c { push @x, 3; "c" } my $t = [scalar(@x), c()]; print join(",", map { $_ // "u" } @$t), "\n";
