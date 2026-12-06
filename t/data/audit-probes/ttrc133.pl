my $x = "a"; my $w = "z"; sub c { $x = 9; "c" } my @l = ($x =~ s/$w/b/r, c()); print join(",", map { $_ // "u" } @l), "\n";
