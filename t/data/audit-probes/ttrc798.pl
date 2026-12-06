my $x = "a"; sub c { $x =~ /a/g; "c" } my $t = [pos($x), c()]; print join(",", map { $_ // "u" } @$t), "\n";
