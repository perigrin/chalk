my $x = "a1"; my @o; push @o, ($x =~ /(\d)/), ($x = "b2"); print join(",", map { $_ // "u" } @o), "\n";
