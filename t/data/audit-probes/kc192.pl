my %h = (k => 'ab'); my $n = length((my $x = $h{k}) .= 'zz'); print "$n $x $h{k}\n";
