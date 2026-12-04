my %h = (a=>1,b=>2); for my ($k, $v) (map { $_, $h{$_} } sort keys %h) { print "$k=$v;" } print "\n";
