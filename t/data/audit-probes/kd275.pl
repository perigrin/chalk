my %h = (k => 'ab'); my $x = $h{k}; my $r = \$x; $$r .= 'z'; print "$x $h{k}\n";
