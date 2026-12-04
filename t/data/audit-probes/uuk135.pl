my $x = 1; my %r = (k => \$x); sub c { $x = 9; "c" } my @l = (${$r{k}}, c()); print join(",", map { $_ // "u" } @l), "\n";
