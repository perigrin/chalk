my %h = (k => 'AAA'); vec($h{k}, 1, 8) = 66; my $r = \$h{k}; vec($$r, 2, 8) = 67; print "$h{k}\n";
