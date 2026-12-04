my $x = "ab"; sub c { $x = "zz"; "c" } my @l = (split(//, $x), c()); print join(",", map { $_ // "u" } @l), "\n";
