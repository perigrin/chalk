my %h = (k => 'Az'); my $r = \$h{k}; (my $x = $h{k})++; print "$h{k} $x\n";
