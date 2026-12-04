my $x = "a1"; sub c { $x = "b2"; "c" } my @l = grep { defined } ($x =~ /(\d)/), c(); print join(",", map { $_ // "u" } @l), "\n";
