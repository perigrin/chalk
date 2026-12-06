my $x = "a"; sub c { $x = "zzz"; "c" } my @l = (length($x), c()); print join(",", map { $_ // "u" } @l), "\n";
