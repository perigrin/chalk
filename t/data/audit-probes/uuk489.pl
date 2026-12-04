my $x = "ab"; sub c { $x = "zzz"; "c" } my @l = (length($x), c()); print join(",", map { $_ // "u" } @l), "\n";
