my %h = (k => "ab\n"); my $r = \$h{k}; chomp(my $x = $h{k}); chop(my $w = $h{k}); print length($h{k}), length($x), length($w), "\n";
