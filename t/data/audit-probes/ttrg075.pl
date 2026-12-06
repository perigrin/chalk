my $r = [1]; my %h = ($r => 1); print exists $h{$r} ? "has" : "no", exists $h{[1]} ? "has" : "no", "\n";
