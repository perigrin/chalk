my $x = "a"; sub c { $x = 9; "c" } my $t = [lc($x) =~ s/z/b/r, c()]; print join(",", map { $_ // "u" } @$t), "\n";
