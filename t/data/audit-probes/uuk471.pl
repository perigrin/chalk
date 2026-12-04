my $x = "ab"; sub c { $x = "zz"; "c" } my @l = (($x =~ /(a)/), c()); print join(",", map { $_ // "u" } @l), "\n";
