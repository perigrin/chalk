my $x = "a"; sub c { $x =~ /a/g; "c" } my @l = (pos($x), c()); print join(",", map { $_ // "u" } @l), "\n";
