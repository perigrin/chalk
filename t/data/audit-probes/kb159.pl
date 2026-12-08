my %h = (k => "v\n"); my $v = $h{k}; chomp $v; print length($h{k}), length($v), "\n";
