my $x = "a"; sub c { $x = 9; "c" } my $t = [$x =~ s/z/b/r =~ s/y/c/r, c()]; print join(",", map { $_ // "u" } @$t), "\n";
