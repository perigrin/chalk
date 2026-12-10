my %h = (k => 2); my $r = \$h{k}; (my $x = $h{k}) -= 1; (my $w = $h{k}) **= 3; (my $u = $h{k}) <<= 1; print "$x $w $u $h{k}\n";
