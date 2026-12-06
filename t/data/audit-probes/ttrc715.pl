my $x = "a"; sub c { $x = "z"; "c" } my $t = [join("", $x), c()]; print join(",", map { $_ // "u" } @$t), "\n";
