my %h; for (qw(x y)) { my $e = exists $h{$_}{k}; } print join(',', sort keys %h), "\n";
