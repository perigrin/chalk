my %h = (k => 'az'); $h{k}++; my @a = ('zz'); $a[0]++; my $r = \(my $s = 'Zz'); $$r++; print "$h{k} $a[0] $s\n";
