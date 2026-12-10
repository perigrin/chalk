my %h = (k => 'ab'); my $r = \$h{k}; for my $e ($h{k}) { $$r .= 'z'; print "$e " } print "$h{k}\n";
