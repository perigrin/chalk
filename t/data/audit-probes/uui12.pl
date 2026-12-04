my $s = "aXbXc"; my @o; while ($s =~ /X/g) { push @o, pos($s) - 1 } print "@o\n"; my @i; push @i, $-[0] while $s =~ /X/g; print "@i\n";
