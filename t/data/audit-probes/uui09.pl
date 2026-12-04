my $s = "aab"; $s =~ /a/g; my $p = pos($s); my $q = pos $s; my ($r) = pos($s); print "$p$q$r\n";
