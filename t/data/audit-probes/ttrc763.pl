my $x = "a"; sub c { $x = "z"; "c" } my $t = [($x =~ /(a)/)[0], c()]; print join(",", map { $_ // "u" } @$t), "\n";
