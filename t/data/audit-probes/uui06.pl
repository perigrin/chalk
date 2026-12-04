my $s = "aab"; $s =~ /a/g; my @l = (pos($s)); print "@l\n"; my $r = [pos($s)]; print "@$r\n"; print "@{[pos($s)]}\n";
