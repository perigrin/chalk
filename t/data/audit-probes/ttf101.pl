my $s = "aab"; pos($s) = 1; my @m = $s =~ /\G(.)/gc; print "@m", pos($s) // "u", "\n";
