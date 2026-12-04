my $j = "o"; sub f { for $j (1..3) { return $j if $j == 2 } 0 } my $r = f(); print "$j$r\n";
