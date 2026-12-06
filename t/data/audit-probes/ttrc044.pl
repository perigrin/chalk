my $x = "a"; sub c { $x = 9; "c" } my $t = [$x =~ s/z/b/gr, c()]; print join(",", map { $_ // "u" } @$t), "\n";
