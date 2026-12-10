my %h = (k => 3); my $r = \$h{k}; (my $x = $h{k}) += 1; (my $w = $h{k}) x= 2; print "$x $w $h{k}\n";
