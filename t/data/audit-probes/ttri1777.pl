use strict; my %h; my $n = scalar(@{$h{a} || []}); print exists $h{a} ? "viv" : "no", "\n";
