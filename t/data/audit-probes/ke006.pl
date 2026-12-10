my %h = (k => 'ab'); for my $e ($h{k}) { $h{k} .= 'y'; print "$e " } print "$h{k}\n";
