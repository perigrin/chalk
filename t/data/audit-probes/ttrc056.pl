my $x = "a"; sub c { $x .= "q"; "c" } my $t = [($x =~ s/z/b/r), c()]; print join(",", map { $_ // "u" } @$t), "\n";
