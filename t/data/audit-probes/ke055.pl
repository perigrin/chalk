my %h = (k => 'ab'); for my $e ($h{k}) { for my $f ($e) { $f .= 'z'; print "$h{k} $e " } } print "$h{k}\n";
