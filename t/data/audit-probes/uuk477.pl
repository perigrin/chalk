my $x = "ab"; sub c { $x = "zz"; "c" } my @l = (($x =~ /(a)/)[0], c()); print join(",", map { $_ // "u" } @l), "\n";
