my %h = (k => 'ab'); my $x; ($x = $h{k}) .= 'z' for 1 .. 2; print "$x $h{k}\n";
