my $x = "a"; sub c { $x = "z"; "c" } my @l = (sprintf("%s", $x), c()); print join(",", map { $_ // "u" } @l), "\n";
