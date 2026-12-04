my $s = "abc"; my @o; for (1..2) { $s =~ /./g; push @o, [pos($s), $&] } print join(";", map { "@$_" } @o), "\n";
