my $x = 1; sub c { $x = 9; 2 } my @l = ($x .. c()); print scalar(@l), "\n";
