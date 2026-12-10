my %h = (k => 'ab'); for my $v (values %h) { } (my $x = $h{k}) .= 'z'; print "$x $h{k}\n";
