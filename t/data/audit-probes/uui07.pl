my $s = "aab"; $s =~ /a/g; my @l = (pos($s), 5); print "@l\n"; my %h = (p => pos($s)); print "$h{p}\n";
