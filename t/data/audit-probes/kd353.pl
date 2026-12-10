my %h = (k => 'ab'); for my $e (my $x = $h{k}) { my $r = \$e; $$r .= 'z'; print "$x " } print "$h{k}\n";
