my $x = "a"; sub c { $x = "z"; "c" } my $t = [$x =~ /(a)/, c()]; print join(",", map { $_ // "u" } @$t), "\n";
