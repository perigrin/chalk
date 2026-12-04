my $x = 5; my $s = ""; $s .= "a" if $x > 3 and $x < 10; $s .= "b" unless $x == 5 or $x == 6; $x > 3 and $s .= "c"; $x < 3 or $s .= "d"; $x == 5 && ($s .= "e"); $x == 6 || ($s .= "f"); print "$s\n";
