my %h = (k => 'ab'); my $r = \$h{k}; $h{k} =~ s/a/A/; $$r .= 'z'; print "$h{k}\n";
