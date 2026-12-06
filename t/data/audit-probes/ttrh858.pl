my %x = (k => 1); local $x{k}; my $n = $x{k}++ + 10; print "$n\n";
