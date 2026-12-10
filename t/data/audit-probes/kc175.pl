my %h = (k => 'ab'); my $r = \$h{k}; our $X; ($X = $h{k}) .= 'z'; print "$X $h{k}\n";
