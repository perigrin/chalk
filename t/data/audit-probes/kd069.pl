my %h = (k => 'ab'); my $q = \ my $x; $x = $h{k}; $$q .= 'z'; print "$x $h{k}\n";
