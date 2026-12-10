my %h = (k => 'ab'); my $r = \$h{k}; my $x; ($x = $h{k}) .= 'z'; print "$x $h{k}\n";
