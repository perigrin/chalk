use strict; my %h; my $n = eval { scalar(@{$h{a}}) }; print exists $h{a} ? "viv" : "no", defined $n ? $n : "u", "\n";
