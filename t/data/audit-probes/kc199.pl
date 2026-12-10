my %h = (k => 'ab'); my $r = \$h{k}; (my $x = $h{k}) .= 'z'; $$r .= 'y'; print "$x $h{k}\n";
