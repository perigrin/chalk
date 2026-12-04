my $x = "a"; sub c { my $q = 1; "c" } my @l = (($x =~ s/a/b/r), c()); print join(",", map { $_ // "u" } @l), "\n";
