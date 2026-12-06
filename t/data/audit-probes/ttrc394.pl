my @x = (1, 2); sub c { push @x, 3; "c" } my %t = (v => scalar(@x), w => c()); print $t{v} // "u", "\n";
