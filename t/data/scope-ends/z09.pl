use v5.42; no warnings;
sub nf { scalar grep { -e "/proc/self/fd/$_" } 0..80 } my $P = "/tmp/t2-scope-z09"; { open(my $o, ">", $P); print $o "a\nb\nc\n" } my $b = nf(); sub first ($p) { open(my $i, "<", $p); my $l = <$i>; chomp $l; return $l } print first($P), nf() - $b; my @l = do { open(my $i, "<", $P); <$i> }; print scalar(@l), nf() - $b, "\n";
