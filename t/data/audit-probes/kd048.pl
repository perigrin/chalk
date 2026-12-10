our $G; my %h = (k => 'ab'); my $q = \($G = $h{k}); $$q .= 'z'; print "$G $h{k}\n";
