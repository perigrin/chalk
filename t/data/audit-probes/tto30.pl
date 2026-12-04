my $x = 1; my $y = 5; my %h = (k => $y, (($x, $y) = ("j", $x))); print join(",", map { "$_=$h{$_}" } sort keys %h), "\n";
