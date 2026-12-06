my $x = "a"; sub c { $x = "z"; "c" } my @l = ($x =~ /(a)/, c()); print join(",", map { $_ // "u" } @l), "\n";
