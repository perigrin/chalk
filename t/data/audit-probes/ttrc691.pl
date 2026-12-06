my $x = "a"; sub c { $x = "z"; "c" } my $t = [uc $x, c()]; print join(",", map { $_ // "u" } @$t), "\n";
