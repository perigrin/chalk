my %h = (k => 'o'); my $r = \$h{k}; sub g { local $h{k} = 'L'; $$r .= 'z'; print "$h{k} $$r " } g(); print "$h{k}\n";
