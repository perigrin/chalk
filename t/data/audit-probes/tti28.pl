my ($a, $b, $c) = (1, 0, 3); my $r = ""; $r .= "1" if $a and $b or $c; $r .= "2" if $a and ($b or $c); $r .= "3" if not $b; $r .= "4" unless $a xor $c; $r .= "5" if $a && !$b || $c; print "$r\n";
