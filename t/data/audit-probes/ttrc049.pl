my $x = "a"; sub c { $x .= "q"; "c" } my @l = (($x =~ s/z/b/r), c()); print join(",", map { $_ // "u" } @l), "\n";
