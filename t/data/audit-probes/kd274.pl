my %h = (k => 'ab'); my $x = \$h{k}; my $y = $$x; $y .= 'z'; $$x .= 'y'; print "$y $h{k}\n";
