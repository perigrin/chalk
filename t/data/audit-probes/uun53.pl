my $s = "aab"; $s =~ /a/g; my $r = [pos($s), 2]; print "@$r\n";
