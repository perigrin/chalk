my %h = (k => 'ab'); my $x = 'p'; my $q = \($x .= $h{k}); $$q .= 'z'; print "$x $h{k}\n";
