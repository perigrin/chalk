my %h = (k => 'ab'); my $x = 'p'; ($x .= $h{k}) .= 'z'; print "$x $h{k}\n";
