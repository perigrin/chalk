my $x = "ab"; sub c { $x =~ s/a/Q/; "c" } my @l = grep { defined } $x, c(); print join(",", map { $_ // "u" } @l), "\n";
