my $x = "a"; sub c { $x = "z"; "c" } my @l = (($x =~ /(a)/)[0], c()); print join(",", map { $_ // "u" } @l), "\n";
