my %h = (k => 'ab'); (my $x = $h{k}) .= $h{k}; print "$x $h{k}\n";
