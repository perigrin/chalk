my $x = "a b"; sub c { $x = "z"; "c" } my $t = [split(/ /, $x), c()]; print join(",", map { $_ // "u" } @$t), "\n";
