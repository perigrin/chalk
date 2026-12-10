my %h = (a => [1, 2, 3]); my ($first, @rest) = @{ $h{a} }; $rest[0] = 'z'; print "$first @rest @{$h{a}}\n";
