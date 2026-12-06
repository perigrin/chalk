my $x = "a"; sub c { $x = "zzz"; "c" } my $t = [length($x), c()]; print join(",", map { $_ // "u" } @$t), "\n";
