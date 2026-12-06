my $x = "a"; sub c { $x = "z"; "c" } my $t = [sprintf("%s", $x), c()]; print join(",", map { $_ // "u" } @$t), "\n";
