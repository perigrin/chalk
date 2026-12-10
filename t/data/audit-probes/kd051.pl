my %h = (k => 4); my $q = \(++$h{k}); $$q .= 'z'; print "$h{k}\n";
