my %x = (k => "a"); sub c { $x{k} = 9; "c" } my @l = ($x{k} =~ s/z/b/r, c()); print join(",", map { $_ // "u" } @l), "\n";
