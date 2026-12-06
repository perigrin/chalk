my $x = "a"; sub c { $x = "zz"; "c" } my $t = [substr($x, 0), c()]; print join(",", map { $_ // "u" } @$t), "\n";
