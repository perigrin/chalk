my %h = (k => 'ab'); my $q = \($h{j} = $h{k}); $$q .= 'z'; print "$h{j} $h{k}\n";
