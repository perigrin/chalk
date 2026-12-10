my %h = (k => 'ab'); my $x = 'q'; ($x &&= $h{k}) .= 'z'; print "$x $h{k}\n";
