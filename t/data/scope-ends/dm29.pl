use v5.42; no warnings;
my $r; undef @$r; print ref($r), "\n"; my %h = (a => [1,2]); undef @{$h{a}}; print scalar(@{$h{a}}), "\n"; my $q = $h{a}; push @$q, 5; print "@{$h{a}}\n";
