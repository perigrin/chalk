my $x = 5; sub c { $x = 0; "c" } my @l = ($x * 2, $x ** 2, $x % 3, $x . "", c()); print "@l\n";
