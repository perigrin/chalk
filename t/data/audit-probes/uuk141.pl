my $x = 1; my $o = {k => \$x}; sub c { $x = 9; "c" } my @l = (${$o->{k}}, c()); print join(",", map { $_ // "u" } @l), "\n";
