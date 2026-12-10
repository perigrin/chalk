my %h = (k => 'ab'); my $x = lc(my $y = $h{k}) . uc $h{k}; $y .= 'z'; print "$x $y $h{k}\n";
