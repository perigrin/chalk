my $x = 5; my $s = ""; $s .= "a" if $x > 3; $s .= "b" unless $x > 3; $s .= "c" while $x-- > 3; $s .= "d" until $x++ >= 3; $s .= $_ for 1..2; print "$s$x\n";
