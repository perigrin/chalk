my $x = "a"; sub c { $x = "z"; "c" } my $t = [reverse($x), c()]; print join(",", map { $_ // "u" } @$t), "\n";
