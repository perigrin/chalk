my $a = [1]; my $b = [1]; my @l = ($a, $b, $a); my %c; $c{$_ == $a ? "a" : "b"}++ for @l; my @uniq = do { my %s; grep { !$s{$_}++ } @l }; print "$c{a}$c{b}", scalar(@uniq), "\n";
