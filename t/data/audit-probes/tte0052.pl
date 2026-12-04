my $x = "ab"; sub c { $x =~ s/a/Q/; "c" } my @l = [$x, c()]->@*; print join(",", map { $_ // "u" } @l), "\n";
