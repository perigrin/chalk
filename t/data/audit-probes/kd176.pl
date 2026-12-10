my %h; push @{ $h{$_ % 2} }, $_ for 1 .. 5; print "@{$h{0}}|@{$h{1}}\n";
