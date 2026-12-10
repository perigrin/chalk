my %h = (k => [1, 2]); my $r = $h{k}; $h{k} = [3]; push @$r, 9; print "@$r|@{$h{k}}\n";
