my $x = "a"; sub c { undef $x; "c" } my $t = [defined($x), c()]; print join(",", map { $_ // "u" } @$t), "\n";
